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

# Simpan lokasi log sebelum pindah ke direktori sementara
LOG_FILE="$(pwd)/sandbox.log"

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

# ===== 2. Batas memori =====
read -p "Batas memori (MB): " MEMORI
# Di bawah 16 MB, bash dan timeout sendiri tidak bisa jalan.
if ! [[ "$MEMORI" =~ ^[1-9][0-9]*$ ]] || [ "$MEMORI" -lt 16 ]; then
    echo "Batas memori harus angka bulat, minimal 16 MB"
    exit 1
fi

# ===== 2b. Batas ukuran berkas =====
read -p "Batas ukuran file (MB, Enter = 10): " UKURAN_FILE
UKURAN_FILE=${UKURAN_FILE:-10}
if ! [[ "$UKURAN_FILE" =~ ^[1-9][0-9]*$ ]]; then
    echo "Batas ukuran file harus angka bulat lebih dari 0"
    exit 1
fi

# ===== 3. Batas jumlah proses =====
read -p "Jatah proses (Enter = 30): " JATAH
JATAH=${JATAH:-30}
if ! [[ "$JATAH" =~ ^[1-9][0-9]*$ ]]; then
    echo "Jatah proses harus angka bulat lebih dari 0"
    exit 1
fi

# ===== 3b. Persiapan Direktori Sementara & Cleanup =====
WORK_DIR=$(mktemp -d /tmp/sandbox.XXXXXX) || { echo "Gagal membuat direktori sementara"; exit 1; }
PID_FILE=$(mktemp) || { echo "Gagal membuat berkas sementara"; exit 1; }

cleanup() {
    # Matikan seluruh grup proses target, termasuk anak yang sudah yatim.
    if [ -n "$PGID" ]; then
        kill -9 -- "-$PGID" 2>/dev/null
    fi
    rm -rf "$WORK_DIR" "$PID_FILE"
}
trap cleanup EXIT INT TERM

# Resolusi path absolut argumen jika berupa file lokal
ARGS=()
for arg in "$@"; do
    if [ -e "$arg" ]; then
        ARGS+=("$(realpath "$arg")")
    else
        ARGS+=("$arg")
    fi
done

# ===== 4. Jalankan program di dalam subshell terisolasi =====
# Batas dipasang di dalam subshell agar tidak mengenai skrip utama.
jalankan_target() {
    cd "$WORK_DIR" || exit 1
    # PID ini dipakai timeout, yang menjadi pemimpin grup proses target.
    echo "$BASHPID" > "$PID_FILE"

    # Soft = SIGXCPU di batas, hard +1 detik = SIGKILL kalau SIGXCPU diabaikan.
    ulimit -S -t "$BATAS_CPU" && ulimit -H -t $((BATAS_CPU + 1)) || { echo "Gagal menerapkan batas waktu CPU" >&2; exit 1; }
    ulimit -v $((MEMORI * 1024)) || { echo "Gagal menerapkan batas memori" >&2; exit 1; }
    ulimit -f $((UKURAN_FILE * 1024)) || { echo "Gagal menerapkan batas ukuran file" >&2; exit 1; }

    THREAD_SEKARANG=$(ps -L -u "$(id -un)" --no-headers | wc -l)
    ulimit -u $((THREAD_SEKARANG + JATAH)) || { echo "Gagal menerapkan batas jumlah proses" >&2; exit 1; }

    # Setelah batas waktu: SIGTERM, lalu SIGKILL 1 detik kemudian jika masih berjalan.
    exec timeout -k 1s "$BATAS" "${ARGS[@]}"
}
( jalankan_target )
KODE=$?

# Hitung proses target yang masih hidup setelah program utama selesai.
PGID=$(cat "$PID_FILE" 2>/dev/null)
SISA=0
if [ -n "$PGID" ]; then
    PIDS=$(pgrep -d, -g "$PGID")
    # Proses zombie (Z) sudah mati, jadi tidak dihitung.
    [ -n "$PIDS" ] && SISA=$(ps -o stat= -p "$PIDS" | grep -vc '^Z')
fi

# ===== 5. Tampilkan hasil =====
case $KODE in
    0)       HASIL="selesai";    PESAN="Selesai normal (kode 0)" ;;
    124)     HASIL="timeout";    PESAN="DIHENTIKAN: lewat batas waktu (SIGTERM)" ;;
    152)     HASIL="cpu_limit";  PESAN="DIHENTIKAN: lewat batas waktu CPU (SIGXCPU)" ;;
    153)     HASIL="file_limit"; PESAN="DIHENTIKAN: lewat batas ukuran berkas (SIGXFSZ)" ;;
    137)     HASIL="dibunuh";    PESAN="DIHENTIKAN PAKSA: tidak merespons sinyal (SIGKILL)" ;;
    126|127) HASIL="gagal";      PESAN="ERROR: program tidak ditemukan atau tidak bisa dijalankan (kode $KODE)" ;;
    *)       HASIL="error";      PESAN="Selesai dengan kode $KODE" ;;
esac
echo "$PESAN"
if [ "$SISA" -gt 0 ]; then
    echo "PERINGATAN: $SISA proses sisa milik target masih berjalan, dihentikan paksa"
fi

# ===== 6. Catat ke log =====
echo "$(date '+%F %T') | program=$* | waktu=${BATAS}s | cpu=${BATAS_CPU}s | memori=${MEMORI}MB | file=${UKURAN_FILE}MB | jatah=$JATAH | hasil=$HASIL | kode=$KODE | sisa=$SISA" >> "$LOG_FILE"
exit "$KODE"