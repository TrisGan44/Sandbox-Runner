print("Memulai simulasi alokasi memori berlebih...")
data = []
try:
    while True:
        data.append("A" * 1024 * 1024)  # 1 MB per iterasi
except MemoryError:
    jumlah = len(data)
    data.clear()  # lepas memori agar pesan bisa ditampilkan
    print(f"MemoryError: alokasi ditolak setelah sekitar {jumlah} MB")
    exit(1)