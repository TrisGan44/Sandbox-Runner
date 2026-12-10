# Sandbox Runner `v0.8`

![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux%20(VM)-FCC624?logo=linux&logoColor=black)
![Status](https://img.shields.io/badge/Version-v0.8-blue)
![Mata Kuliah](https://img.shields.io/badge/TIK103-Sistem%20Operasi-informational)

*Wrapper script* berbasis Bash untuk menjalankan program yang tidak tepercaya (*untrusted*) dengan pembatasan sumber daya pada tingkat Sistem Operasi, sehingga skrip yang bermasalah tidak membuat sistem mengalami *hang*.

> **Proyek Kelompok Mata Kuliah Sistem Operasi (TIK103)**  
> Program Studi D4 Rekayasa Keamanan Siber – Politeknik Negeri Jakarta

---

## Latar Belakang

Menjalankan skrip dari sumber yang belum terverifikasi secara langsung menggunakan akun utama memiliki risiko tinggi. Program yang mengandung *bug* maupun kode berbahaya dapat memicu konsumsi sumber daya ekstrem (*infinite loop*, *fork bomb*, kebocoran memori) hingga mengakses berkas pribadi pengguna.

**Sandbox Runner** hadir sebagai lapisan pembatas (*resource limiter*) ringan berbasis Bash yang mengontrol alokasi waktu eksekusi, memori virtual, ukuran berkas, dan jumlah proses anak sebelum program dijalankan.

---

## Status Fitur

### Sudah Berjalan (`v0.8`)
- [x] **Batas Waktu Eksekusi (`timeout`)** — Durasi maksimal (dalam detik) ditentukan secara interaktif oleh pengguna. Proses yang melewati batas akan dihentikan dengan `SIGTERM`, lalu dipaksa berhenti menggunakan `SIGKILL` 1 detik kemudian jika tidak merespons.
- [x] **Batas Memori Virtual (`ulimit -v`)** — Alokasi memori maksimal (dalam MB) ditentukan oleh pengguna dengan batas minimum **16 MB**.
- [x] **Batas Jumlah Proses (`ulimit -u`)** — Jatah proses ditentukan oleh pengguna (nilai bawaan: **30**), dikalkulasikan dengan menambahkan kuota tersebut ke jumlah *thread* yang sedang aktif.
- [x] **Pencatatan Riwayat (*Logging*)** — Setiap aktivitas dan hasil eksekusi dicatat secara otomatis ke dalam berkas `sandbox.log`.
- [x] **Proteksi Eksekusi Root** — Menolak menjalankan skrip apabila dipanggil sebagai user `root`.
- [x] **Batas Waktu CPU (`ulimit -t`)** — Pembatasan waktu pemrosesan CPU murni dalam satuan detik.
- [x] **Batas Ukuran Berkas (`ulimit -f`)** — Mencegah program membuat atau menulis berkas berukuran masif yang memenuhi disk (nilai bawaan: **10 MB**, memicu sinyal `SIGXFSZ`).
- [x] **Pembersihan Otomatis (*Cleanup*)** — Menjalankan target di direktori kerja sementara (`/tmp/sandbox.XXXXXX`) dan otomatis menghapus direktori serta sisa proses anak setelah eksekusi selesai.

### Rencana Pengembangan Selanjutnya
- [ ] **Isolasi Pengguna & Direktori (`sandboxuser`)** — Menjalankan target menggunakan akun khusus berhak akses rendah.

---

## Struktur Repositori

```text
Sandbox-Runner/
├── src/
│   └── sandbox.sh       # Skrip wrapper utama
├── tests/               # Kumpulan skrip uji beban & skenario ekstrem
├── docs/
│   └── PROPOSAL.md      # Dokumen proposal proyek
├── Changelog.md         # Catatan perubahan tiap versi
├── .gitignore           # Mengecualikan berkas log (sandbox.log) dari Git
└── readme.md            # Dokumentasi proyek