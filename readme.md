# Sandbox Runner `v0.9.1`

![Shell](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Linux%20(VM)-FCC624?logo=linux&logoColor=black)
![Status](https://img.shields.io/badge/Version-v0.9.1-blue)
![Mata Kuliah](https://img.shields.io/badge/TIK103-Sistem%20Operasi-informational)

*Wrapper script* berbasis Bash untuk menjalankan program yang tidak tepercaya (*untrusted*) dengan pembatasan sumber daya pada tingkat Sistem Operasi, sehingga skrip yang bermasalah tidak membuat sistem mengalami *hang*.

> **Proyek Kelompok Mata Kuliah Sistem Operasi (TIK103)**  
> Program Studi D4 Rekayasa Keamanan Siber – Politeknik Negeri Jakarta

---

## Latar Belakang

Menjalankan skrip dari sumber yang belum terverifikasi secara langsung menggunakan akun utama memiliki risiko tinggi. Program yang mengandung *bug* maupun kode berbahaya dapat memicu konsumsi sumber daya ekstrem (*infinite loop*, *fork bomb*, kebocoran memori) hingga mengakses berkas pribadi pengguna.

**Sandbox Runner** hadir sebagai lapisan pembatas (*resource limiter*) ringan berbasis Bash yang mengontrol waktu eksekusi, waktu CPU, memori virtual, ukuran berkas, dan jumlah proses sebelum program dijalankan.

---

## Status Fitur

### Sudah Berjalan (`v0.9.1`)

- [x] **Proteksi Eksekusi Root** — Menolak menjalankan skrip apabila dipanggil sebagai `root` atau melalui `sudo`.
- [x] **Batas Waktu Eksekusi (`timeout`)** — Durasi maksimal (detik) ditentukan pengguna. Proses yang melewati batas dihentikan dengan `SIGTERM`, lalu `SIGKILL` 1 detik kemudian jika tidak merespons.
- [x] **Batas Waktu CPU (`ulimit -t`)** — Batas lunak memicu `SIGXCPU`; batas keras (1 detik di atasnya) memicu `SIGKILL` jika `SIGXCPU` diabaikan.
- [x] **Batas Memori Virtual (`ulimit -v`)** — Ditentukan pengguna dalam MB, minimal **16 MB**.
- [x] **Batas Ukuran Berkas (`ulimit -f`)** — Ditentukan pengguna dalam MB (bawaan **10 MB**); penulisan yang melewati batas memicu `SIGXFSZ`.
- [x] **Batas Jumlah Proses (`ulimit -u`)** — Jatah ditentukan pengguna (bawaan **30**), ditambahkan ke jumlah *thread* yang sedang aktif.
- [x] **Direktori Kerja Sementara** — Program dijalankan di `/tmp/sandbox.XXXXXX` dan direktori dihapus otomatis setelah selesai.
- [x] **Pembersihan Proses Sisa** — Seluruh grup proses target, termasuk anak yang ditinggalkan (misalnya sisa *fork bomb*), dihentikan setelah eksekusi dan jumlahnya dilaporkan.
- [x] **Pencatatan Riwayat (*Logging*)** — Setiap eksekusi dicatat ke `sandbox.log`.
- [x] **Kode Keluar** — Kode keluar `sandbox.sh` mengikuti kode keluar program target.

### Rencana Pengembangan Selanjutnya

- [ ] **Isolasi Pengguna (`sandboxuser`)** — Menjalankan target menggunakan akun khusus berhak akses rendah.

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
- **Opsional:** Python 3 (diperlukan untuk skenario uji alokasi memori).

---

## Cara Menjalankan

### 1. Kloning Repositori & Atur Izin Eksekusi

```bash
git clone https://github.com/TrisGan44/Sandbox-Runner.git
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
Batas ukuran file (MB, Enter = 10):
Jatah proses (Enter = 30):
DIHENTIKAN: lewat batas waktu (SIGTERM)
```

### 3. Periksa Riwayat Eksekusi

```bash
cat sandbox.log
```

### 4. Jalankan Skenario Pengujian

Urutan masukan: waktu, CPU, memori, ukuran berkas, jatah proses.

```bash
printf '5\n5\n100\n\n\n'   | ./src/sandbox.sh bash tests/test_normal.sh
printf '10\n2\n100\n\n\n'  | ./src/sandbox.sh bash tests/test_infinite_loop.sh
printf '10\n10\n100\n\n\n' | ./src/sandbox.sh python3 tests/test_memory.py
printf '5\n5\n100\n10\n\n' | ./src/sandbox.sh bash tests/test_file_besar.sh
printf '2\n50\n100\n\n\n'  | ./src/sandbox.sh bash tests/test_bandel.sh
```

| Skenario | Hasil yang diharapkan | Kode keluar |
| :--- | :--- | :--- |
| Program normal | Selesai normal | 0 |
| Lewat batas waktu (`sleep 100`) | `SIGTERM` | 124 |
| Lewat batas CPU | `SIGXCPU` | 152 |
| Lewat batas memori | `MemoryError` | 1 |
| Lewat batas ukuran berkas | `SIGXFSZ` | 153 |
| Program mengabaikan `SIGTERM` | `SIGKILL` | 137 |
| Program tidak ditemukan | Error | 127 |

> **Catatan:** Uji `test_fork_bomb.sh` hanya dijalankan di VM yang sudah di-*snapshot*. Uji `test_permission.sh` baru bermakna setelah fitur `sandboxuser` selesai.

---

## Batasan Sistem & Peringatan Keamanan

- **Bukan Isolasi Penuh:** Sandbox Runner adalah pembatas sumber daya (*resource limiter*) tingkat proses, **bukan** isolasi penuh seperti Virtual Machine atau container Docker. Program tetap dapat membaca berkas *world-readable* (seperti `/etc/passwd`) dan membuka koneksi jaringan.
- **Batas Pembersihan Proses:** Pembersihan bekerja per grup proses. Program yang sengaja membuat grup atau sesi baru (misalnya dengan `setsid`) dapat lolos sampai fitur `sandboxuser` diterapkan.
- **Ctrl+C:** Menekan Ctrl+C tidak langsung menghentikan program target; program tetap berhenti saat batas waktu habis.
- **Satuan Batas:** Batas memori adalah memori virtual per proses, batas CPU adalah waktu CPU per proses, dan batas ukuran berkas berlaku per berkas.
- **Peringatan Pengujian:** Berkas di `tests/` sengaja menyimulasikan beban ekstrem. **Jalankan hanya di dalam Mesin Virtual (VM)** dan buat *snapshot* sebelum pengujian.
- **Jangan gunakan `sudo`:** Skrip menolak dijalankan sebagai `root`, karena `root` tidak terkena batas jumlah proses dan memiliki akses penuh ke sistem.

---

## Tim Pengembang

| Nama Mahasiswa | Peran | Tanggung Jawab Utama |
| :--- | :--- | :--- |
| **Tristan Birendra Rozi** | Ketua Kelompok & Arsitek Sistem | Inisialisasi repositori Git, manajemen jadwal, penyusunan `README.md`, & integrasi sistem |
| **Cello Gemayel Aswan** | Pengembang Inti (*Resource & Isolation*) | Implementasi pembatasan sumber daya (`ulimit`: CPU, RAM, NPROC) & isolasi direktori sementara |
| **Muhammad Farrelivo Kafka Herdian** | Pengembang Inti (*Process & Execution*) | Implementasi eksekusi *child process* (`subshell` & `timeout`), penanganan sinyal, & tangkapan output |
| **Rosa Salsabillah Putri Wardoyo** | Penguji (QA) & Dokumentator | Penyusunan skrip uji berbahaya (`tests/`), dokumen proposal (`docs/PROPOSAL.md`), & `Changelog.md` |
