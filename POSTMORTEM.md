# Blameless Postmortem - Insiden Kegagalan Deployment Manual

## Ringkasan Insiden

Terjadi kegagalan saat melakukan deployment aplikasi secara manual dari lingkungan development ke lingkungan operasi.

Proses deployment membutuhkan beberapa langkah manual dan terdapat perbedaan kondisi antara lingkungan development dan operasi. Akibatnya, aplikasi tidak dapat langsung dijalankan pada percobaan awal.

Insiden ini menunjukkan bahwa proses deployment masih terlalu bergantung pada langkah manual dan belum memiliki otomatisasi yang cukup.

## Kronologi

1. Aplikasi selesai dibuat pada lingkungan development.
2. Paket aplikasi diserahkan ke lingkungan operasi.
3. Lingkungan operasi mencoba menjalankan aplikasi secara manual.
4. Ditemukan masalah pada dependency dan proses persiapan environment.
5. Dilakukan pemeriksaan dan perbaikan secara manual.
6. Aplikasi dicoba dijalankan kembali.
7. Setelah environment dan dependency disiapkan, aplikasi berhasil dijalankan.
8. Proses deployment kemudian dievaluasi untuk mencari cara agar kejadian serupa tidak terulang.

## Dampak

Dampak yang terjadi selama insiden:

- Waktu deployment menjadi lebih lama karena terdapat beberapa langkah manual.
- Terjadi kegagalan pada percobaan deployment awal.
- Waktu tambahan diperlukan untuk memeriksa environment dan dependency.
- Proses serah-terima antara development dan operasi menjadi lebih lambat.

## Akar Masalah pada SISTEM

Akar masalah berasal dari proses dan sistem deployment, bukan dari individu.

Beberapa faktor sistem yang menyebabkan masalah:

1. Dependency belum disiapkan secara otomatis

   Environment operasi tidak langsung mendapatkan seluruh dependency yang dibutuhkan aplikasi.

2. Proses deployment masih dilakukan secara manual

   Terdapat beberapa langkah yang harus dilakukan secara manual sehingga meningkatkan kemungkinan terjadinya kesalahan dan perbedaan konfigurasi environment.

3. Belum tersedia validasi otomatis setelah deployment

   Tidak terdapat mekanisme health check otomatis yang langsung memastikan bahwa aplikasi berhasil berjalan setelah proses deployment.

## Tindakan Perbaikan

| Tindakan                                                                        | Penanggung Jawab |
|      ---                                                                        |               ---|
| Membuat `requirements.txt` untuk mencatat dependency aplikasi                   | Developer |
| Membuat `setup.sh` untuk mengotomatisasi proses setup                           | Developer |
| Menambahkan health check setelah aplikasi dijalankan                            | Developer / Ops |
| Menggunakan `.gitignore` untuk mencegah file lokal dan rahasia masuk repository | Developer |
| Mendokumentasikan proses deployment agar dapat dilakukan secara konsisten       | Developer / Ops |

## Pelajaran yang Diambil

Beberapa pelajaran yang diperoleh dari insiden ini:

- Deployment manual memiliki lebih banyak langkah yang dapat menyebabkan kegagalan.
- Dependency harus didefinisikan dengan jelas agar environment dapat disiapkan secara konsisten.
- Otomatisasi deployment dapat mengurangi pekerjaan manual dan perbedaan antar-environment.
- Health check penting untuk memastikan aplikasi benar-benar berjalan setelah deployment.
- Dokumentasi dan version control membantu proses serah-terima antara development dan operasi.
- Fokus perbaikan harus diarahkan pada sistem dan proses, bukan menyalahkan individu.
