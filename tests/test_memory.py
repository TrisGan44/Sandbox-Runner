print("Memulai simulasi alokasi memori berlebih...")
data = []
try:
    while True:
        data.append("A" * 1024 * 1024)  # 1 MB per iterasi
except MemoryError:
