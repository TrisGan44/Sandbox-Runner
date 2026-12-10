#!/bin/bash

# Proteksi Eksekusi Root: tolak jika dijalankan sebagai root atau via sudo
if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    echo "ERROR: Sandbox Runner tidak boleh dijalankan sebagai root atau menggunakan sudo!" >&2
    exit 1
fi

# ===== 0. Cek program =====
if [[ $# -lt 1 ]]; then
    echo "Penggunaan: $0 <program> [argumen...]"
    exit 1
fi

# ===== 1. Batas waktu =====
read -p "Batas waktu (detik): " BATAS
if ! [[ "$BATAS" =~ ^[1-9][0-9]*$ ]]; then
    echo "Batas waktu harus angka bulat lebih dari 0"
    exit 1
fi

# ===== 1b. Batas waktu CPU =====
read -p "Batas waktu CPU (detik): " BATAS_CPU
if ! [[ "$BATAS_CPU" =~ ^[1-9][0-9]*$ ]]; then
    echo "Batas waktu CPU harus angka bulat lebih dari 0"
    exit 1
fi
ulimit -t "$BATAS_CPU" || { echo "Gagal menerapkan batas waktu CPU"; exit 1; }

# ===== 2. Batas memori =====
read -p "Batas memori (MB): " MEMORI
# Di bawah 16 MB, bash dan timeout sendiri tidak bisa jalan.
if ! [[ "$MEMORI" =~ ^[1-9][0-9]*$ ]] || [ "$MEMORI" -lt 16 ]; then
    echo "Batas memori harus angka bulat, minimal 16 MB"
    exit 1
fi
ulimit -v $((MEMORI * 1024)) || { echo "Gagal menerapkan batas memori"; exit 1; }

# ===== 3. Batas jumlah proses =====
read -p "Jatah proses (Enter = 30): " JATAH
JATAH=${JATAH:-30}
if ! [[ "$JATAH" =~ ^[1-9][0-9]*$ ]]; then
    echo "Jatah proses harus angka bulat lebih dari 0"
    exit 1
fi
# ulimit -u menghitung semua thread milik user, jadi jatah ditambahkan ke yang sudah berjalan.
THREAD_SEKARANG=$(ps -L -u "$(id -un)" --no-headers | wc -l)
ulimit -u $((THREAD_SEKARANG + JATAH)) || { echo "Gagal menerapkan batas jumlah proses"; exit 1; }

# ===== 4. Jalankan program =====
# Setelah batas waktu: SIGTERM, lalu SIGKILL 1 detik kemudian jika masih berjalan.
timeout -k 1s "$BATAS" "$@"
KODE=$?

# ===== 5. Tampilkan hasil =====
case $KODE in
    0)       HASIL="selesai";   PESAN="Selesai normal (kode 0)" ;;
    124)     HASIL="timeout";   PESAN="DIHENTIKAN: lewat batas waktu (SIGTERM)" ;;
    152)     HASIL="cpu_limit"; PESAN="DIHENTIKAN: lewat batas waktu CPU (SIGXCPU)" ;;
    137)     HASIL="dibunuh";   PESAN="DIHENTIKAN PAKSA: tidak berhenti setelah SIGTERM (SIGKILL)" ;;
    126|127) HASIL="gagal";     PESAN="ERROR: program tidak ditemukan atau tidak bisa dijalankan (kode $KODE)" ;;
    *)       HASIL="error";     PESAN="Selesai dengan kode $KODE" ;;
esac
echo "$PESAN"

# ===== 6. Catat ke log =====
echo "$(date '+%F %T') | program=$* | waktu=${BATAS}s | cpu=${BATAS_CPU}s | memori=${MEMORI}MB | jatah=$JATAH | hasil=$HASIL | kode=$KODE" >> sandbox.log