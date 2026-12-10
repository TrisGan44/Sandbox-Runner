# Changelog

## v0.1 (2026-11-19)

- Menjalankan program dengan batas waktu 3 detik menggunakan `timeout`
- Menampilkan hasil: dihentikan karena batas waktu, atau selesai dengan kode keluar

## v0.2 (2026-11-25)

- Batas waktu sekarang ditanyakan ke pengguna saat skrip dijalankan

## v0.3 (2026-11-26)

- Menambahkan input batas memori dalam MB saat skrip dijalankan
- Menerapkan batas memori virtual menggunakan `ulimit -v`, dengan konversi MB ke KB
- Memvalidasi input agar berupa bilangan bulat lebih dari 0

## v0.4 (2026-11-26)

- Memvalidasi input batas waktu agar berupa bilangan bulat lebih dari 0
- Input tidak valid (huruf, 0, angka negatif, angka berawalan 0) ditolak sebelum program dijalankan

## v0.5 (2026-11-26)

- Menolak eksekusi jika tidak ada program yang diberikan
- Menambahkan SIGKILL cadangan 1 detik setelah SIGTERM (`timeout -k 1s`)
- Menampilkan pesan hasil berbeda untuk tiap kode keluar (0, 124, 137, 126/127)
- Menambahkan skrip uji: memori, fork bomb, dan akses berkas sensitif

## v0.6 (2026-11-26)

- Menambahkan batas jumlah proses menggunakan `ulimit -u`
- Batas dihitung dari jumlah thread milik user yang sedang berjalan ditambah 30 jatah untuk sandbox
- Batas memori sekarang minimal 16 MB, karena di bawah itu program dasar seperti `bash` dan timeout sendiri tidak bisa berjalan

## v0.7 (2026-12-03)

- Mencatat setiap eksekusi ke `sandbox.log` (waktu, program, batas, hasil, kode keluar)
- Jatah proses ditanyakan ke pengguna, dengan nilai bawaan 30 jika langsung Enter
- Menambahkan `.gitignore` agar berkas log tidak ikut ter-commit

## v0.8 (2026-12-10)

- Menolak eksekusi skrip apabila dijalankan sebagai user `root` atau menggunakan `sudo`
- Menambahkan input batas waktu CPU dalam satuan detik dan menerapkannya menggunakan `ulimit -t`
- Menangani sinyal `SIGXCPU` (kode keluar 152) saat program melewati batas waktu CPU serta mencatat parameter batas CPU ke `sandbox.log`
- Memperbarui tampilan dokumentasi dan daftar status fitur pada `readme.md`

## v0.9 (2026-12-10)

- Menambahkan input batas ukuran berkas dalam MB (nilai bawaan 10 MB) dan menerapkannya menggunakan `ulimit -f` di dalam subshell terisolasi
- Menangani sinyal `SIGXFSZ` (kode keluar 153) saat program melebihi batas ukuran berkas serta mencatat parameter batas file ke `sandbox.log`
- Mengisolasi eksekusi program ke direktori kerja sementara (`/tmp/sandbox.XXXXXX`) dengan resolusi path absolut (`realpath`) pada argumen berkas
- Menambahkan mekanisme pembersihan otomatis (*cleanup*) menggunakan `trap` (`EXIT INT TERM`) untuk menghapus direktori sementara dan menghentikan sisa proses anak setelah eksekusi selesai

## v0.9.1 (2026-12-10)

- Memperbaiki batas waktu CPU: batas lunak dan keras dipisah agar `SIGXCPU` (kode 152) terdeteksi
- Pembersihan kini menghentikan seluruh grup proses target, termasuk proses yatim dan sisa *fork bomb*
- Menampilkan dan mencatat jumlah proses sisa (`sisa=`) di `sandbox.log`
- Kode keluar `sandbox.sh` kini mengikuti kode keluar program target
- Melengkapi `tests/test_memory.py` dengan penanganan `MemoryError`
- Memulihkan bagian README yang terpotong dan memperbaiki perintah `git clone`
- Menambahkan `.gitignore`
