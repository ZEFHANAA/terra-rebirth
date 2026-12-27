class_name PabrikPuzzles
extends RefCounted
## Bank 40 soal visual interaktif ramah pemula untuk Map 3 (Pabrik Limbah - Sistem Operasi).
## Mekanik 100% berbeda dari Map 2 (Hutan):
##   pabrik-1 (Panel Proses)  -> "os_state"    : Pindahkan Robot Tugas ke 1 dari 4 Ruang Keadaan Proses
##   pabrik-2 (Ruang Kendali) -> "os_memory"   : Pasang Kartrid Program ke Slot Memori RAM yang tepat
##   pabrik-3 (Mesin Utama)   -> "os_deadlock" : Putus lingkaran macet (Deadlock) pada robot berprogres terkecil
##   pabrik-4 (Jadwal Lini)   -> "os_conveyor" : Masukkan 3 Peti Tugas ke Ban Berjalan CPU sesuai aturan

const BANK := {
	# =========================================================================
	# 1. PANEL PROSES (10 soal) — Pindahkan Kapsul Robot ke Ruang Keadaan Proses
	# =========================================================================
	"pabrik-1": [
		{
			"id": "ps-01",
			"title": "Ruang Proses · Selesai Baca Sensor",
			"task_name": "Robot Sensor Air",
			"from_state": "WAITING",
			"story": "Robot Sensor baru selesai membaca alat I/O, tetapi CPU sedang dipakai tugas lain. Ke ruang mana ia harus mengantre?",
			"answer": "READY",
			"explain": "Setelah selesai menunggu alat I/O, proses masuk ke Ruang Antre (READY) untuk menunggu giliran CPU."
		},
		{
			"id": "ps-02",
			"title": "Ruang Proses · Menunggu Kiriman Data",
			"task_name": "Robot Pompa",
			"from_state": "RUNNING",
			"story": "Robot Pompa sedang bekerja di CPU, lalu harus berhenti sebentar untuk menunggu data dari sensor pipa. Pindahkan ke mana?",
			"answer": "WAITING",
			"explain": "Proses yang berhenti sementara karena menunggu alat luar (I/O) berpindah ke Ruang Tunggu Alat (WAITING)."
		},
		{
			"id": "ps-03",
			"title": "Ruang Proses · Giliran CPU Tiba",
			"task_name": "Robot Penyaring",
			"from_state": "READY",
			"story": "CPU sekarang sudah kosong! Penjadwal memanggil Robot Penyaring dari antrean untuk mulai dikerjakan sekarang.",
			"answer": "RUNNING",
			"explain": "Saat dipilih oleh penjadwal, proses dari antrean READY masuk ke Inti Mesin CPU (RUNNING)."
		},
		{
			"id": "ps-04",
			"title": "Ruang Proses · Pekerjaan Tuntas",
			"task_name": "Robot Cetak Laporan",
			"from_state": "RUNNING",
			"story": "Robot Cetak Laporan sudah menyelesaikan 100% tugasnya di CPU dan tidak butuh apa-apa lagi. Pindahkan ke ruang mana?",
			"answer": "TERMINATED",
			"explain": "Proses yang sudah menuntaskan seluruh pekerjaannya masuk ke keadaan Selesai (TERMINATED)."
		},
		{
			"id": "ps-05",
			"title": "Ruang Proses · Menunggu Printer Pabrik",
			"task_name": "Robot Arsip Log",
			"from_state": "RUNNING",
			"story": "Saat sedang berjalan, Robot Arsip meminta printer mencetak kertas dan harus menunggu printer selesai bergerak.",
			"answer": "WAITING",
			"explain": "Menunggu perangkat lambat seperti printer membuat proses berpindah dari RUNNING ke WAITING."
		},
		{
			"id": "ps-06",
			"title": "Ruang Proses · Tugas Baru Siap Jalan",
			"task_name": "Robot Pendingin",
			"from_state": "NEW",
			"story": "Operator baru menyalakan Robot Pendingin. Semua datanya sudah siap, tinggal menunggu giliran masuk CPU.",
			"answer": "READY",
			"explain": "Proses baru yang sudah siap dieksekusi diletakkan di Ruang Antre Siap (READY) terlebih dahulu."
		},
		{
			"id": "ps-07",
			"title": "Ruang Proses · Jatah Waktu Habis",
			"task_name": "Robot Hitung Limbah",
			"from_state": "RUNNING",
			"story": "Jatah waktu Robot Hitung di CPU habis (time-out) padahal tugasnya belum selesai, sehingga harus antre lagi.",
			"answer": "READY",
			"explain": "Jika jatah waktu CPU habis, proses kembali ke Ruang Antre (READY) agar tugas lain kebagian giliran."
		},
		{
			"id": "ps-08",
			"title": "Ruang Proses · Baca Harddisk Selesai",
			"task_name": "Robot Peta Pipa",
			"from_state": "WAITING",
			"story": "File peta pipa sudah selesai dibaca dari harddisk! Kini Robot Peta siap mengantre giliran CPU lagi.",
			"answer": "READY",
			"explain": "Begitu operasi disk (I/O) tuntas, proses kembali ke READY dan tidak langsung menyerobot CPU."
		},
		{
			"id": "ps-09",
			"title": "Ruang Proses · Mesin Langsung Kosong",
			"task_name": "Robot Alarm",
			"from_state": "READY",
			"story": "Robot Alarm berada paling depan di antrean siap, dan detik ini juga CPU memanggilnya untuk dijalankan!",
			"answer": "RUNNING",
			"explain": "Proses terdepan yang dipanggil CPU langsung masuk ke Ruang Mesin (RUNNING)."
		},
		{
			"id": "ps-10",
			"title": "Ruang Proses · Tutup Program",
			"task_name": "Robot Pembersih Uap",
			"from_state": "RUNNING",
			"story": "Seluruh uap beracun sudah bersih! Robot Pembersih menutup programnya dan melepas semua memori.",
			"answer": "TERMINATED",
			"explain": "Program yang ditutup setelah selesai bekerja berpindah ke keadaan Selesai (TERMINATED)."
		},
	],

	# =========================================================================
	# 2. RUANG KENDALI (10 soal) — Pasang Kartrid Program ke Slot Memori RAM
	# =========================================================================
	"pabrik-2": [
		{
			"id": "pm-01",
			"title": "Slot RAM · Paling Hemat Ruang (Best-Fit)",
			"prog_name": "Program Filter Air",
			"prog_mb": 45,
			"rule": "Klik slot RAM KOSONG yang CUKUP MUAT (≥ 45 MB) dan menyisakan ruang paling SEDIKIT!",
			"slots": [
				{"label": "Slot A", "mb": 30, "used": false},
				{"label": "Slot B", "mb": 50, "used": false},
				{"label": "Slot C", "mb": 100, "used": false},
				{"label": "Slot D", "mb": 60, "used": true},
			],
			"answer": 1,
			"explain": "Best-Fit memilih Slot B (50 MB) karena muat untuk 45 MB dan hanya menyisakan 5 MB."
		},
		{
			"id": "pm-02",
			"title": "Slot RAM · Slot Pertama yang Muat (First-Fit)",
			"prog_name": "Program Radar Pipa",
			"prog_mb": 40,
			"rule": "Klik slot RAM KOSONG PALING KIRI (pertama) yang ukurannya cukup untuk 40 MB!",
			"slots": [
				{"label": "Slot A", "mb": 25, "used": false},
				{"label": "Slot B", "mb": 70, "used": false},
				{"label": "Slot C", "mb": 45, "used": false},
				{"label": "Slot D", "mb": 80, "used": true},
			],
			"answer": 1,
			"explain": "First-Fit memeriksa dari kiri: Slot A (25 MB) tidak muat, jadi langsung memilih Slot B (70 MB)."
		},
		{
			"id": "pm-03",
			"title": "Slot RAM · Paling Pas di Memori (Best-Fit)",
			"prog_name": "Program Sensor Suhu",
			"prog_mb": 25,
			"rule": "Klik slot RAM KOSONG yang cukup untuk 25 MB dengan sisa memori PALING KECIL!",
			"slots": [
				{"label": "Slot A", "mb": 80, "used": false},
				{"label": "Slot B", "mb": 30, "used": true},
				{"label": "Slot C", "mb": 30, "used": false},
				{"label": "Slot D", "mb": 20, "used": false},
			],
			"answer": 2,
			"explain": "Slot B sedang terpakai dan Slot D kekecilan. Slot C (30 MB) kosong dan paling pas untuk 25 MB."
		},
		{
			"id": "pm-04",
			"title": "Slot RAM · Cari Slot yang Cukup Besar",
			"prog_name": "Program Peta Limbah",
			"prog_mb": 75,
			"rule": "Hanya ada 1 slot RAM KOSONG yang muat untuk program 75 MB ini. Klik slotnya!",
			"slots": [
				{"label": "Slot A", "mb": 40, "used": false},
				{"label": "Slot B", "mb": 90, "used": true},
				{"label": "Slot C", "mb": 60, "used": false},
				{"label": "Slot D", "mb": 85, "used": false},
			],
			"answer": 3,
			"explain": "Slot B (90 MB) sedang dipakai sistem, sehingga satu-satunya slot kosong yang muat adalah Slot D (85 MB)."
		},
		{
			"id": "pm-05",
			"title": "Slot RAM · Paling Hemat Ruang (Best-Fit)",
			"prog_name": "Program Katup Uap",
			"prog_mb": 55,
			"rule": "Klik slot RAM KOSONG yang cukup untuk 55 MB dan paling HEMAT sisa ruangnya!",
			"slots": [
				{"label": "Slot A", "mb": 110, "used": false},
				{"label": "Slot B", "mb": 50, "used": false},
				{"label": "Slot C", "mb": 60, "used": false},
				{"label": "Slot D", "mb": 60, "used": true},
			],
			"answer": 2,
			"explain": "Slot B (50 MB) kurang 5 MB dan Slot D terpakai. Slot C (60 MB) muat dan paling hemat (sisa 5 MB)."
		},
		{
			"id": "pm-06",
			"title": "Slot RAM · Pertama dari Kiri (First-Fit)",
			"prog_name": "Program Alarm Racun",
			"prog_mb": 35,
			"rule": "Klik slot RAM KOSONG PERTAMA dari kiri yang cukup untuk 35 MB!",
			"slots": [
				{"label": "Slot A", "mb": 50, "used": true},
				{"label": "Slot B", "mb": 60, "used": false},
				{"label": "Slot C", "mb": 40, "used": false},
				{"label": "Slot D", "mb": 90, "used": false},
			],
			"answer": 1,
			"explain": "Slot A sedang terpakai sistem, sehingga slot kosong pertama dari kiri yang muat adalah Slot B (60 MB)."
		},
		{
			"id": "pm-07",
			"title": "Slot RAM · Ukuran Tepat Pas (Best-Fit)",
			"prog_name": "Program Turbin Air",
			"prog_mb": 50,
			"rule": "Klik slot RAM KOSONG yang paling PAS (tanpa membuang ruang) untuk 50 MB!",
			"slots": [
				{"label": "Slot A", "mb": 90, "used": false},
				{"label": "Slot B", "mb": 40, "used": false},
				{"label": "Slot C", "mb": 70, "used": false},
				{"label": "Slot D", "mb": 50, "used": false},
			],
			"answer": 3,
			"explain": "Slot D berukuran tepat 50 MB sehingga sisa memori yang terbuang adalah 0 MB!"
		},
		{
			"id": "pm-08",
			"title": "Slot RAM · Ruang Terbesar (Worst-Fit)",
			"prog_name": "Program Log Harian",
			"prog_mb": 30,
			"rule": "Klik slot RAM KOSONG yang paling LUAS supaya sisa ruangnya masih besar untuk program lain!",
			"slots": [
				{"label": "Slot A", "mb": 35, "used": false},
				{"label": "Slot B", "mb": 120, "used": true},
				{"label": "Slot C", "mb": 95, "used": false},
				{"label": "Slot D", "mb": 50, "used": false},
			],
			"answer": 2,
			"explain": "Slot B (120 MB) sedang dipakai, jadi slot kosong paling luas adalah Slot C (95 MB)."
		},
		{
			"id": "pm-09",
			"title": "Slot RAM · Pertama dari Kiri (First-Fit)",
			"prog_name": "Program Kamera Pipa",
			"prog_mb": 65,
			"rule": "Klik slot RAM KOSONG PALING KIRI yang muat untuk 65 MB!",
			"slots": [
				{"label": "Slot A", "mb": 40, "used": false},
				{"label": "Slot B", "mb": 60, "used": false},
				{"label": "Slot C", "mb": 80, "used": false},
				{"label": "Slot D", "mb": 70, "used": false},
			],
			"answer": 2,
			"explain": "Slot A (40 MB) dan Slot B (60 MB) terlalu kecil, sehingga slot pertama yang muat adalah Slot C (80 MB)."
		},
		{
			"id": "pm-10",
			"title": "Slot RAM · Paling Hemat Ruang (Best-Fit)",
			"prog_name": "Program Pengolah Gas",
			"prog_mb": 60,
			"rule": "Klik slot RAM KOSONG yang cukup untuk 60 MB dengan sisa ruang PALING SEDIKIT!",
			"slots": [
				{"label": "Slot A", "mb": 65, "used": false},
				{"label": "Slot B", "mb": 55, "used": false},
				{"label": "Slot C", "mb": 100, "used": false},
				{"label": "Slot D", "mb": 65, "used": true},
			],
			"answer": 0,
			"explain": "Slot A (65 MB) kosong dan hanya menyisakan 5 MB untuk program 60 MB."
		},
	],

	# =========================================================================
	# 3. MESIN UTAMA (10 soal) — Pemutus Macet / Deadlock Breaker
	# =========================================================================
	"pabrik-3": [
		{
			"id": "pd-01",
			"title": "Pemutus Deadlock · Kunci Pipa & Las",
			"prompt": "Dua robot saling tunggu alat (MACET)! Klik 1 Robot yang MACET dan progresnya PALING KECIL untuk mengalah!",
			"robots": [
				{"name": "Robot Alfa", "hold": "Kunci Pipa", "want": "Mesin Las", "prog": 85, "jammed": true},
				{"name": "Robot Beta", "hold": "Mesin Las", "want": "Kunci Pipa", "prog": 10, "jammed": true},
				{"name": "Robot Gama", "hold": "Senter", "want": "(Tidak ada)", "prog": 40, "jammed": false},
			],
			"answer": 1,
			"explain": "Robot Beta ikut macet tetapi baru berjalan 10%, sehingga paling ringan untuk ditunda agar Robot Alfa (85%) selesai dulu."
		},
		{
			"id": "pd-02",
			"title": "Pemutus Deadlock · Printer & File Log",
			"prompt": "Klik 1 Robot yang sedang MACET dengan progres PALING KECIL untuk melepas alatnya dulu!",
			"robots": [
				{"name": "Robot Satu", "hold": "Printer", "want": "File Log", "prog": 15, "jammed": true},
				{"name": "Robot Dua", "hold": "Sensor", "want": "(Tidak ada)", "prog": 5, "jammed": false},
				{"name": "Robot Tiga", "hold": "File Log", "want": "Printer", "prog": 90, "jammed": true},
			],
			"answer": 0,
			"explain": "Robot Dua tidak ikut macet! Di antara yang macet, Robot Satu baru 15% sehingga dipilih untuk mengalah."
		},
		{
			"id": "pd-03",
			"title": "Pemutus Deadlock · Pompa & Tangki",
			"prompt": "Lepaskan macet dengan mengeklik Robot MACET yang progres kerjanya PALING KECIL!",
			"robots": [
				{"name": "Robot Hijau", "hold": "Kabel", "want": "(Tidak ada)", "prog": 20, "jammed": false},
				{"name": "Robot Biru", "hold": "Pompa", "want": "Tangki", "prog": 95, "jammed": true},
				{"name": "Robot Merah", "hold": "Tangki", "want": "Pompa", "prog": 12, "jammed": true},
			],
			"answer": 2,
			"explain": "Robot Merah dan Biru saling kunci; menunda Robot Merah (12%) jauh lebih hemat daripada mengulang Robot Biru (95%)."
		},
		{
			"id": "pd-04",
			"title": "Pemutus Deadlock · Katup & Pemanas",
			"prompt": "Klik 1 Robot MACET berprogres PALING KECIL supaya lingkaran saling tunggu terbuka!",
			"robots": [
				{"name": "Robot Uap", "hold": "Katup", "want": "Pemanas", "prog": 80, "jammed": true},
				{"name": "Robot Api", "hold": "Pemanas", "want": "Katup", "prog": 8, "jammed": true},
				{"name": "Robot Angin", "hold": "Kipas", "want": "(Tidak ada)", "prog": 50, "jammed": false},
			],
			"answer": 1,
			"explain": "Robot Api baru 8% sehingga paling efisien diminta melepas Pemanas agar Robot Uap segera tuntas."
		},
		{
			"id": "pd-05",
			"title": "Pemutus Deadlock · Kamera & Lampu Sorot",
			"prompt": "Pilih 1 Robot yang terlibat MACET dengan progres PALING KECIL untuk mengalah!",
			"robots": [
				{"name": "Robot Lensa", "hold": "Kamera", "want": "Lampu", "prog": 14, "jammed": true},
				{"name": "Robot Cahaya", "hold": "Lampu", "want": "Kamera", "prog": 88, "jammed": true},
				{"name": "Robot Suara", "hold": "Speaker", "want": "(Tidak ada)", "prog": 5, "jammed": false},
			],
			"answer": 0,
			"explain": "Robot Suara aman (tidak macet). Robot Lensa (14%) melepas Kamera supaya Robot Cahaya (88%) bisa selesai."
		},
		{
			"id": "pd-06",
			"title": "Pemutus Deadlock · Bor & Pendingin Oli",
			"prompt": "Klik 1 Robot yang MACET dan baru bekerja PALING SEDIKIT (%) untuk melepas kuncinya!",
			"robots": [
				{"name": "Robot Baut", "hold": "Obeng", "want": "(Tidak ada)", "prog": 10, "jammed": false},
				{"name": "Robot Bor", "hold": "Mesin Bor", "want": "Oli", "prog": 18, "jammed": true},
				{"name": "Robot Oli", "hold": "Oli", "want": "Mesin Bor", "prog": 92, "jammed": true},
			],
			"answer": 1,
			"explain": "Robot Bor (18%) mengalah melepas Mesin Bor sehingga siklus deadlock dengan Robot Oli (92%) terputus."
		},
		{
			"id": "pd-07",
			"title": "Pemutus Deadlock · Jaringan & Penyimpanan",
			"prompt": "Putus deadlock dengan memilih Robot MACET yang progresnya PALING RENDAH!",
			"robots": [
				{"name": "Robot Kirim", "hold": "Modem WiFi", "want": "Harddisk", "prog": 90, "jammed": true},
				{"name": "Robot Layar", "hold": "Monitor", "want": "(Tidak ada)", "prog": 30, "jammed": false},
				{"name": "Robot Simpan", "hold": "Harddisk", "want": "Modem WiFi", "prog": 10, "jammed": true},
			],
			"answer": 2,
			"explain": "Menunda Robot Simpan (10%) membebaskan Harddisk untuk Robot Kirim yang sudah 90% selesai."
		},
		{
			"id": "pd-08",
			"title": "Pemutus Deadlock · Derek & Gerobak Besi",
			"prompt": "Klik 1 Robot MACET dengan progres PALING KECIL untuk membuka kemacetan lini!",
			"robots": [
				{"name": "Robot Angkut", "hold": "Derek", "want": "Gerobak", "prog": 11, "jammed": true},
				{"name": "Robot Muat", "hold": "Gerobak", "want": "Derek", "prog": 86, "jammed": true},
				{"name": "Robot Sapu", "hold": "Sapu Mesin", "want": "(Tidak ada)", "prog": 60, "jammed": false},
			],
			"answer": 0,
			"explain": "Robot Angkut baru 11% sehingga dipilih melepas Derek agar Robot Muat dapat menyelesaikan pekerjaannya."
		},
		{
			"id": "pd-09",
			"title": "Pemutus Deadlock · Tabung Kimia & Timbangan",
			"prompt": "Pilih Robot MACET yang progresnya PALING KECIL agar alat laboratorium tidak terkunci selamanya!",
			"robots": [
				{"name": "Robot Uji", "hold": "Mikroskop", "want": "(Tidak ada)", "prog": 8, "jammed": false},
				{"name": "Robot Takar", "hold": "Timbangan", "want": "Tabung", "prog": 94, "jammed": true},
				{"name": "Robot Tuang", "hold": "Tabung", "want": "Timbangan", "prog": 16, "jammed": true},
			],
			"answer": 2,
			"explain": "Robot Uji tidak macet. Di antara yang macet, Robot Tuang (16%) dipilih untuk mengalah."
		},
		{
			"id": "pd-10",
			"title": "Pemutus Deadlock · Scanner & Sabuk Konveyor",
			"prompt": "Klik 1 Robot yang sedang MACET dengan angka progres PALING KECIL!",
			"robots": [
				{"name": "Robot Pindai", "hold": "Scanner", "want": "Konveyor", "prog": 89, "jammed": true},
				{"name": "Robot Geser", "hold": "Konveyor", "want": "Scanner", "prog": 9, "jammed": true},
				{"name": "Robot Kemas", "hold": "Kotak", "want": "(Tidak ada)", "prog": 45, "jammed": false},
			],
			"answer": 1,
			"explain": "Robot Geser (9%) melepas Konveyor terlebih dahulu supaya Robot Pindai (89%) tuntas tanpa macet."
		},
	],

	# =========================================================================
	# 4. JADWAL LINI (10 soal) — Ban Berjalan CPU (3 Peti Tugas Visual)
	# =========================================================================
	"pabrik-4": [
		{
			"id": "pc-01",
			"title": "Ban Berjalan CPU · Tugas Tercepat Dulu (SJF)",
			"prompt": "Klik ke-3 peti tugas untuk masuk ke CPU mulai dari yang PALING CEPAT (detik terkecil) ke paling lama!",
			"crates": [
				{"id": "P1", "name": "Cek Sensor", "sec": 2, "tag": "2 detik", "color": "6fbf4a"},
				{"id": "P2", "name": "Kuras Pipa", "sec": 8, "tag": "8 detik", "color": "e0644c"},
				{"id": "P3", "name": "Saring Air", "sec": 4, "tag": "4 detik", "color": "4fb8d6"},
			],
			"order": ["P1", "P3", "P2"],
			"explain": "Shortest Job First (SJF) mendahulukan tugas terpendek (2 dtk → 4 dtk → 8 dtk) agar antrean cepat lengang."
		},
		{
			"id": "pc-02",
			"title": "Ban Berjalan CPU · Tugas Tercepat Dulu (SJF)",
			"prompt": "Masukkan ke-3 peti ke Ban Berjalan CPU dari durasi PALING PENDEK ke paling panjang!",
			"crates": [
				{"id": "A", "name": "Cuci Tangki", "sec": 9, "tag": "9 detik", "color": "e0644c"},
				{"id": "B", "name": "Tutup Katup", "sec": 3, "tag": "3 detik", "color": "6fbf4a"},
				{"id": "C", "name": "Ukur Suhu", "sec": 5, "tag": "5 detik", "color": "e8a33a"},
			],
			"order": ["B", "C", "A"],
			"explain": "Urutan SJF yang paling hemat waktu tunggu adalah 3 detik → 5 detik → 9 detik."
		},
		{
			"id": "pc-03",
			"title": "Ban Berjalan CPU · Prioritas Darurat!",
			"prompt": "Masukkan peti tugas ke CPU mulai dari BINTANG DARURAT TERBANYAK (★★★ → ★★ → ★)!",
			"crates": [
				{"id": "T1", "name": "Lampu Taman", "sec": 4, "tag": "★ Biasa", "color": "4fb8d6"},
				{"id": "T2", "name": "Alarm Bocor", "sec": 4, "tag": "★★★ Darurat!", "color": "e0644c"},
				{"id": "T3", "name": "Pompa Cadangan", "sec": 4, "tag": "★★ Penting", "color": "e8a33a"},
			],
			"order": ["T2", "T3", "T1"],
			"explain": "Penjadwalan Prioritas selalu mendahulukan tugas paling darurat (★★★) agar pabrik aman dari kecelakaan."
		},
		{
			"id": "pc-04",
			"title": "Ban Berjalan CPU · Tugas Tercepat Dulu (SJF)",
			"prompt": "Susun peti ke Ban Berjalan CPU mulai dari yang PALING SEBENTAR (detik terkecil)!",
			"crates": [
				{"id": "K1", "name": "Cetak Log", "sec": 6, "tag": "6 detik", "color": "e8a33a"},
				{"id": "K2", "name": "Bunyikan Bel", "sec": 1, "tag": "1 detik", "color": "6fbf4a"},
				{"id": "K3", "name": "Kirim Laporan", "sec": 4, "tag": "4 detik", "color": "4fb8d6"},
			],
			"order": ["K2", "K3", "K1"],
			"explain": "Mendahulukan tugas 1 detik lalu 4 detik dan 6 detik membuat rata-rata waktu tunggu paling kecil."
		},
		{
			"id": "pc-05",
			"title": "Ban Berjalan CPU · Datang Lebih Awal (FCFS)",
			"prompt": "Layani peti sesuai URUTAN KEDATANGAN dari yang datang paling awal (Datang ke-1 → ke-2 → ke-3)!",
			"crates": [
				{"id": "M1", "name": "Paket Hilir", "sec": 5, "tag": "Datang ke-3", "color": "9b7be0"},
				{"id": "M2", "name": "Paket Hulu", "sec": 5, "tag": "Datang ke-1", "color": "6fbf4a"},
				{"id": "M3", "name": "Paket Rawa", "sec": 5, "tag": "Datang ke-2", "color": "4fb8d6"},
			],
			"order": ["M2", "M3", "M1"],
			"explain": "First-Come First-Served (FCFS) melayani proses persis sesuai urutan kedatangannya seperti antrean loket."
		},
		{
			"id": "pc-06",
			"title": "Ban Berjalan CPU · Tugas Tercepat Dulu (SJF)",
			"prompt": "Klik peti tugas dari waktu kerja PALING SINGKAT ke paling lama!",
			"crates": [
				{"id": "J1", "name": "Bakar Residu", "sec": 10, "tag": "10 detik", "color": "e0644c"},
				{"id": "J2", "name": "Uji pH", "sec": 2, "tag": "2 detik", "color": "6fbf4a"},
				{"id": "J3", "name": "Aduk Kimia", "sec": 6, "tag": "6 detik", "color": "e8a33a"},
			],
			"order": ["J2", "J3", "J1"],
			"explain": "Urutan SJF (2 dtk → 6 dtk → 10 dtk) mencegah tugas kecil tertahan lama di belakang tugas 10 detik."
		},
		{
			"id": "pc-07",
			"title": "Ban Berjalan CPU · Prioritas Keselamatan!",
			"prompt": "Jalankan tugas dari PRIORITAS TERTINGGI (★★★ → ★★ → ★) supaya ledakan uap dicegah!",
			"crates": [
				{"id": "S1", "name": "Sapu Lantai", "sec": 4, "tag": "★ Rendah", "color": "6fbf4a"},
				{"id": "S2", "name": "Isi Oli", "sec": 4, "tag": "★★ Sedang", "color": "e8a33a"},
				{"id": "S3", "name": "Rem Uap Panas", "sec": 4, "tag": "★★★ Darurat!", "color": "e0644c"},
			],
			"order": ["S3", "S2", "S1"],
			"explain": "Rem Uap Panas (★★★) wajib langsung dieksekusi CPU sebelum tugas pemeliharaan biasa."
		},
		{
			"id": "pc-08",
			"title": "Ban Berjalan CPU · Tugas Tercepat Dulu (SJF)",
			"prompt": "Masukkan ke-3 peti mulai dari waktu proses PALING KECIL ke paling besar!",
			"crates": [
				{"id": "X1", "name": "Kalibrasi", "sec": 5, "tag": "5 detik", "color": "4fb8d6"},
				{"id": "X2", "name": "Reset Lampu", "sec": 2, "tag": "2 detik", "color": "6fbf4a"},
				{"id": "X3", "name": "Kuras Lumpur", "sec": 7, "tag": "7 detik", "color": "e0644c"},
			],
			"order": ["X2", "X1", "X3"],
			"explain": "SJF menjalankan Reset Lampu (2 dtk), lalu Kalibrasi (5 dtk), baru Kuras Lumpur (7 dtk)."
		},
		{
			"id": "pc-09",
			"title": "Ban Berjalan CPU · Datang Lebih Awal (FCFS)",
			"prompt": "Urutkan peti berdasarkan siapa yang TIBA LEBIH DULU di pintu antrean (Ke-1 → Ke-2 → Ke-3)!",
			"crates": [
				{"id": "F1", "name": "Data Pagi", "sec": 4, "tag": "Datang ke-1", "color": "6fbf4a"},
				{"id": "F2", "name": "Data Malam", "sec": 4, "tag": "Datang ke-3", "color": "9b7be0"},
				{"id": "F3", "name": "Data Siang", "sec": 4, "tag": "Datang ke-2", "color": "e8a33a"},
			],
			"order": ["F1", "F3", "F2"],
			"explain": "Dengan aturan FCFS, tugas Pagi (ke-1) dikerjakan dulu, disusul Siang (ke-2), lalu Malam (ke-3)."
		},
		{
			"id": "pc-10",
			"title": "Ban Berjalan CPU · Tugas Tercepat Dulu (SJF)",
			"prompt": "Susun peti di Ban Berjalan CPU dari detik PALING KECIL ke paling besar!",
			"crates": [
				{"id": "Z1", "name": "Simpan Cadangan", "sec": 8, "tag": "8 detik", "color": "e0644c"},
				{"id": "Z2", "name": "Cek Tekanan", "sec": 3, "tag": "3 detik", "color": "6fbf4a"},
				{"id": "Z3", "name": "Putar Turbin", "sec": 5, "tag": "5 detik", "color": "4fb8d6"},
			],
			"order": ["Z2", "Z3", "Z1"],
			"explain": "Urutan SJF 3 detik → 5 detik → 8 detik menyelesaikan tugas ringan dengan cepat."
		},
	],
}


static func pool_of(challenge_id: String) -> Array:
	return BANK.get(challenge_id, [])
