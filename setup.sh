#!/bin/bash

set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$PROJECT_DIR/.venv"
PID_FILE="$PROJECT_DIR/.app.pid"
LOG_FILE="$PROJECT_DIR/app.log"

BASE_PORT=5000
MAX_PORT=5100

find_free_port() {
    local port="$BASE_PORT"

    while [ "$port" -le "$MAX_PORT" ]; do
        if python3 - "$port" <<'PY'
import socket
import sys

port = int(sys.argv[1])

with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    try:
        sock.bind(("127.0.0.1", port))
    except OSError:
        sys.exit(1)

sys.exit(0)
PY
        then
            echo "$port"
            return 0
        fi

        port=$((port + 1))
    done

    return 1
}

check_prerequisites() {
    local port

    echo "=== Memeriksa prasyarat ==="

    if ! command -v python3 >/dev/null 2>&1; then
        echo "ERROR: Python 3 tidak ditemukan."
        return 1
    fi

    echo "Python: $(python3 --version)"

    if ! python3 -m pip --version >/dev/null 2>&1; then
        echo "ERROR: pip tidak ditemukan."
        return 1
    fi

    echo "pip: $(python3 -m pip --version)"

    port="$(find_free_port)" || {
        echo "ERROR: Tidak ditemukan port yang tersedia."
        return 1
    }

    echo "Port tersedia: $port"
    echo "=== Semua prasyarat siap ==="

    return 0
}

if [ "${1:-}" = "--check" ]; then
    check_prerequisites
    exit $?
fi

if [ "$#" -gt 0 ]; then
    echo "Penggunaan: $0 [--check]"
    exit 1
fi

echo "=== Memulai Zero-Touch Verification ==="

check_prerequisites

PORT="$(find_free_port)"

if [ "$PORT" -ne "$BASE_PORT" ]; then
    echo "Port $BASE_PORT sedang digunakan."
    echo "Menggunakan port berikutnya yang tersedia: $PORT"
else
    echo "Menggunakan port: $PORT"
fi

echo "=== Menyiapkan virtual environment ==="

python3 -m venv "$VENV_DIR"

# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

echo "=== Menginstall dependency ==="

python -m pip install --upgrade pip
python -m pip install -r "$PROJECT_DIR/requirements.txt"

echo "=== Menjalankan aplikasi ==="

nohup python -m flask \
    --app src.app \
    run \
    --host 127.0.0.1 \
    --port "$PORT" \
    >"$LOG_FILE" 2>&1 &

APP_PID=$!

printf '%s\n' "$APP_PID" > "$PID_FILE"
printf '%s\n' "$PORT" > "$PROJECT_DIR/.app.port"

echo "PID aplikasi: $APP_PID"
echo "Port aplikasi: $PORT"

echo "=== Menunggu aplikasi siap ==="

for attempt in 1 2 3 4 5; do
    echo "Health check percobaan $attempt/5..."

    if curl --fail --silent --show-error \
        "http://127.0.0.1:$PORT/health" >/dev/null; then

        echo "=== Health check berhasil ==="
        echo "Aplikasi berjalan pada port $PORT"
        exit 0
    fi

    if [ "$attempt" -lt 5 ]; then
        echo "Aplikasi belum siap. Menunggu 2 detik..."
        sleep 2
    fi
done

echo "ERROR: Health check gagal setelah 5 percobaan."

if kill -0 "$APP_PID" 2>/dev/null; then
    kill "$APP_PID"
fi

exit 1
