#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$PROJECT_DIR/.venv"
PID_FILE="$PROJECT_DIR/.app.pid"
PORT_FILE="$PROJECT_DIR/.app.port"


case "$PROJECT_DIR" in
    "$HOME"/praktikum-devops/minggu-01/app-sentra)
        ;;
    *)
        echo "ERROR: lokasi project tidak sesuai."
        exit 1
        ;;
esac


if [ ! -d "$PROJECT_DIR" ]; then
    echo "ERROR: direktori project tidak ditemukan."
    exit 1
fi


if [ "$VENV_DIR" != "$PROJECT_DIR/.venv" ] || [ "$VENV_DIR" = "/" ] || [ -z "$VENV_DIR" ]; then
    echo "ERROR: path virtual environment tidak aman."
    exit 1
fi


if [ -f "$PID_FILE" ]; then
    PID="$(cat "$PID_FILE")"

    case "$PID" in
        ''|*[!0-9]*)
            echo "ERROR: PID tidak valid."
            exit 1
            ;;
    esac

    if kill -0 "$PID" 2>/dev/null; then
        echo "Menghentikan aplikasi dengan PID $PID..."
        kill "$PID"
    else
        echo "Proses dengan PID $PID sudah tidak berjalan."
    fi

    rm -f -- "$PID_FILE"
fi


if [ -f "$PORT_FILE" ]; then
    rm -f -- "$PORT_FILE"
fi


if [ -d "$VENV_DIR" ]; then
    echo "Menghapus virtual environment..."
    rm -r -- "$VENV_DIR"
else
    echo "Virtual environment tidak ditemukan."
fi

echo "Teardown selesai."
