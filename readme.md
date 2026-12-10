# Sandbox Runner `v0.7`

![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux%20(VM)-FCC624?logo=linux&logoColor=black)
![Status](https://img.shields.io/badge/Version-v0.7-blue)
![Mata Kuliah](https://img.shields.io/badge/TIK103-Sistem%20Operasi-informational)

*Wrapper script* berbasis Bash untuk menjalankan program yang tidak tepercaya (*untrusted*) dengan pembatasan sumber daya pada tingkat Sistem Operasi, sehingga skrip yang bermasalah tidak membuat sistem mengalami *hang*.

> **Proyek Kelompok Mata Kuliah Sistem Operasi (TIK103)**  
> Program Studi D4 Rekayasa Keamanan Siber – Politeknik Negeri Jakarta

---

## Latar Belakang

Menjalankan skrip dari sumber yang belum terverifikasi secara langsung menggunakan akun utama memiliki risiko tinggi. Program yang mengandung *bug* maupun kode berbahaya dapat memicu konsumsi sumber daya ekstrem (*infinite loop*, *fork bomb*, kebocoran memori) hingga mengakses berkas pribadi pengguna.

**Sandbox Runner** hadir sebagai lapisan pembatas (*resource limiter*) ringan berbasis Bash yang mengontrol alokasi waktu eksekusi, memori virtual, dan jumlah proses anak sebelum program dijalankan.

---

## Status Fitur

### Sudah Berjalan (`v0.7`)
- [x] **Batas Waktu Eksekusi (`timeout`)** — Durasi maksimal (dalam detik) ditentukan secara interaktif oleh pengguna. Proses yang melewati batas akan dihentikan dengan `SIGTERM`, lalu dipaksa berhenti menggunakan `SIGKILL` 1 detik kemudian jika tidak merespons.
- [x] **Batas Memori Virtual (`ulimit -v`)** — Alokasi memori maksimal (dalam MB) ditentukan oleh pengguna dengan batas minimum **16 MB**.
- [x] **Batas Jumlah Proses (`ulimit -u`)** — Jatah proses ditentukan oleh pengguna (nilai bawaan: **30**), dikalkulasikan dengan menambahkan kuota tersebut ke jumlah *thread* yang sedang aktif.
- [x] **Pencatatan Riwayat (*Logging*)** — Setiap aktivitas dan hasil eksekusi dicatat secara otomatis ke dalam berkas `sandbox.log`.
- [x] **Proteksi Eksekusi Root** — Menolak menjalankan skrip apabila dipanggil sebagai user `root`.
- [x] **Batas Waktu CPU (`ulimit -t`)** — Pembatasan waktu pemrosesan CPU murni dalam satuan detik.

### Rencana Pengembangan Selanjutnya
- [ ] **Batas Ukuran Berkas (`ulimit -f`)** — Mencegah program membuat atau menulis berkas berukuran masif yang memenuhi disk.
- [ ] **Isolasi Pengguna & Direktori (`sandboxuser`)** — Menjalankan target di dalam direktori kerja sementara menggunakan akun khusus berhak akses rendah.
- [ ] **Pembersihan Otomatis (*Cleanup*)** — Menghapus direktori kerja sementara dan membersihkan proses sisa setelah eksekusi selesai.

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
```

---

## Kebutuhan Sistem

- **Sistem Operasi:** Linux (sangat disarankan berjalan di dalam Mesin Virtual).
- **Shell:** GNU Bash (`/bin/bash`).
- **Opsional:** Python 3 (diperlukan untuk menjalankan skenario uji alokasi memori).

---

## Cara Menjalankan

### 1. Kloning Repositori & Atur Izin Eksekusi
```bash
git clone [https://github.com/TrisGan44/Sandbox-Runner.git](https://github.com/TrisGan44/Sandbox-Runner.git)
cd Sandbox-Runner
chmod 700 src/sandbox.sh
```

### 2. Jalankan Program di Dalam Sandbox
```bash
./src/sandbox.sh sleep 100
```

**Contoh interaksi pada terminal:**
```text
Batas waktu (detik): 2
Batas waktu CPU (detik): 5
Batas memori (MB): 100
Jatah proses (Enter = 30):
DIHENTIKAN: lewat batas waktu (SIGTERM)
```

### 3. Periksa Riwayat Eksekusi
```bash
cat sandbox.log
```

### 4. Jalankan Skenario Pengujian
```bash
./src/sandbox.sh bash tests/test_normal.sh
./src/sandbox.sh bash tests/test_infinite_loop.sh
```

> **Catatan Penggunaan `sudo`:** Jangan menjalankan `./src/sandbox.sh` menggunakan `sudo`. Sebelum fitur isolasi `sandboxuser` diimplementasikan, menjalankan *wrapper* dengan `sudo` akan membuat program di dalamnya ikut berjalan dengan hak akses `root`.

---

## Batasan Sistem & Peringatan Keamanan

- **Bukan Isolasi Penuh:** Sandbox Runner berfungsi sebagai pembatas sumber daya (*resource limiter*) pada tingkat proses, **bukan** lingkungan isolasi penuh seperti Virtual Machine atau container Docker. Program yang dijalankan tetap dapat membaca berkas sistem yang bersifat *world-readable* (seperti `/etc/passwd`) maupun membuka koneksi jaringan.
- **Peringatan Pengujian:** Berkas di dalam direktori `tests/` sengaja dirancang untuk menyimulasikan beban ekstrem (*stress test*). **Jalankan hanya di dalam Mesin Virtual (VM)** dan pastikan Anda sudah membuat *snapshot* sistem sebelum melakukan pengujian.

---

## Tim Pengembang

| Nama Mahasiswa | Peran | Tanggung Jawab Utama |
| :--- | :--- | :--- |
| **Tristan Birendra Rozi** | Ketua Kelompok & Arsitek Sistem | Inisialisasi repositori Git, manajemen jadwal, penyusunan `README.md`, & integrasi sistem |
| **Cello Gemayel Aswan** | Pengembang Inti (*Resource & Isolation*) | Implementasi pembatasan sumber daya (`ulimit`: CPU, RAM, NPROC) & isolasi direktori sementara |
| **Muhammad Farrelivo Kafka Herdian** | Pengembang Inti (*Process & Execution*) | Implementasi eksekusi *child process* (`subshell` & `timeout`), penanganan sinyal, & tangkapan output |
| **Rosa Salsabillah Putri Wardoyo** | Penguji (QA) & Dokumentator | Penyusunan skrip uji berbahaya (`tests/`), dokumen proposal (`docs/PROPOSAL.md`), & `Changelog.md` |