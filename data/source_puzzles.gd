class_name SourcePuzzles
extends RefCounted
## Bank 40 soal visual interaktif untuk Map 6 (The Source — Integrasi 4 Bidang):
##   - source-1 (10 soal): Pilar Basis Data — Konsol Agregasi, JOIN & Penyaring SQL
##   - source-2 (10 soal): Inti Sistem Operasi — Konsol Proses, Memori & Deadlock Kernel
##   - source-3 (10 soal): Altar Kriptografi — Dekoder Kunci & Sabuk Protokol Keamanan
##   - source-4 (10 soal): Gerbang Sintesis — Diagnostik Pipa 4-Bidang End-to-End

const POOLS := {
	# =========================================================================
	# 1. PILAR BASIS DATA (10 soal) — Konsol SQL 3-Blok Visual
	# =========================================================================
	"source-1": [
		{
			"id": "src1-01",
			"title": "Pilar Basis Data · Menyaring Rata-Rata pH per Wilayah",
			"goal": "Susun query untuk menghitung rata-rata pH tiap wilayah, khusus wilayah yang rata-ratanya < 6.5!",
			"table_name": "sumber_air",
			"headers": ["wilayah", "titik", "ph"],
			"rows": [
				["Hutan", "S-01", "5.8"],
				["Hutan", "S-02", "6.2"],
				["Danau", "S-03", "7.1"],
				["Danau", "S-04", "7.3"]
			],
			"s1_label": "1. PILIH & AGREGASI",
			"s1_opts": ["SELECT wilayah, AVG(ph)", "SELECT wilayah, SUM(ph)", "SELECT wilayah, COUNT(ph)"],
			"s2_label": "2. PENGELOMPOKAN",
			"s2_opts": ["FROM sumber_air GROUP BY wilayah", "FROM sumber_air ORDER BY ph", "FROM sumber_air WHERE ph > 0"],
			"s3_label": "3. SARING KELOMPOK",
			"s3_opts": ["HAVING AVG(ph) < 6.5", "WHERE AVG(ph) < 6.5", "ORDER BY AVG(ph) < 6.5"],
			"ans_1": 0, "ans_2": 0, "ans_3": 0,
			"explain": "Fungsi agregat AVG(ph) per wilayah dikelompokkan dengan GROUP BY, lalu hasil agregatnya wajib disaring memakai HAVING (bukan WHERE)."
		},
		{
			"id": "src1-02",
			"title": "Pilar Basis Data · Menghitung Wilayah dengan > 5 Titik Air",
			"goal": "Hitung jumlah baris sensor tiap id_lokasi, lalu tampilkan hanya lokasi yang punya lebih dari 5 titik!",
			"table_name": "sensor_air",
			"headers": ["id_sensor", "id_lokasi", "status"],
			"rows": [
				["SN-1", "L-01", "Aktif"],
				["SN-2", "L-01", "Aktif"],
				["SN-3", "L-02", "Mati"],
				["SN-4", "L-01", "Aktif"]
			],
			"s1_label": "1. HITUNG BARIS",
			"s1_opts": ["SELECT id_lokasi, AVG(*)", "SELECT id_lokasi, COUNT(*)", "SELECT id_lokasi, MAX(*)"],
			"s2_label": "2. KELOMPOKKAN",
			"s2_opts": ["FROM sensor_air ORDER BY id_lokasi", "FROM sensor_air GROUP BY id_lokasi", "FROM sensor_air DISTINCT id_lokasi"],
			"s3_label": "3. SYARAT AGREGAT",
			"s3_opts": ["WHERE COUNT(*) > 5", "GROUP BY COUNT(*) > 5", "HAVING COUNT(*) > 5"],
			"ans_1": 1, "ans_2": 1, "ans_3": 2,
			"explain": "COUNT(*) menghitung total baris pada tiap kelompok id_lokasi, dan HAVING COUNT(*) > 5 menyaring kelompok hasil hitungan tersebut."
		},
		{
			"id": "src1-03",
			"title": "Pilar Basis Data · Menggabungkan Dua Tabel yang Berpasangan",
			"goal": "Ambil nama sumber air beserta nama lokasinya, HANYA untuk baris yang punya pasangan cocok di kedua tabel!",
			"table_name": "sumber_air JOIN lokasi",
			"headers": ["nama", "id_lokasi", "nama_lokasi"],
			"rows": [
				["Sumur Tua", "L-01", "Hulu Hutan"],
				["Pos Pipa", "L-02", "Pabrik Timur"],
				["Mata Air", "NULL", "(tidak ada)"],
				["Dermaga", "L-04", "Danau Citra"]
			],
			"s1_label": "1. KOLOM DIAMBIL",
			"s1_opts": ["SELECT s.nama, l.nama_lokasi", "DELETE s.nama, l.nama_lokasi", "UPDATE s.nama, l.nama_lokasi"],
			"s2_label": "2. JENIS GABUNGAN",
			"s2_opts": ["FROM sumber_air s CROSS JOIN lokasi l", "FROM sumber_air s INNER JOIN lokasi l", "FROM sumber_air s FULL JOIN lokasi l"],
			"s3_label": "3. KUNCI PENGHUBUNG",
			"s3_opts": ["ON s.id_lokasi = l.id_lokasi", "WHERE s.nama = l.nama_lokasi", "GROUP BY s.id_lokasi"],
			"ans_1": 0, "ans_2": 1, "ans_3": 0,
			"explain": "INNER JOIN menggabungkan baris yang memiliki kecocokan kunci tamu s.id_lokasi dengan kunci utama l.id_lokasi pada kedua tabel."
		},
		{
			"id": "src1-04",
			"title": "Pilar Basis Data · Menampilkan Semua Lokasi Termasuk yang Kosong",
			"goal": "Tampilkan SEMUA lokasi di tabel kiri (lokasi), termasuk yang belum memiliki data sensor di tabel kanan!",
			"table_name": "lokasi LEFT JOIN sensor",
			"headers": ["id_lokasi", "nama_lokasi", "id_sensor"],
			"rows": [
				["L-01", "Hutan", "SN-01"],
				["L-02", "Pabrik", "SN-04"],
				["L-03", "Candi", "NULL"],
				["L-04", "Danau", "SN-09"]
			],
			"s1_label": "1. TABEL UTAMA KIRI",
			"s1_opts": ["SELECT l.nama_lokasi, s.id_sensor FROM lokasi l", "SELECT * INTO lokasi l", "DROP TABLE lokasi l"],
			"s2_label": "2. PERTAHANKAN KIRI",
			"s2_opts": ["INNER JOIN sensor s", "RIGHT JOIN sensor s", "LEFT JOIN sensor s"],
			"s3_label": "3. RELASI KOLOM",
			"s3_opts": ["ON l.id_lokasi = s.id_lokasi", "ON l.id_lokasi = NULL", "HAVING l.id_lokasi"],
			"ans_1": 0, "ans_2": 2, "ans_3": 0,
			"explain": "LEFT JOIN mempertahankan seluruh baris dari tabel di sebelah kiri (lokasi) dan mengisi NULL bila belum memiliki pasangan di sensor."
		},
		{
			"id": "src1-05",
			"title": "Pilar Basis Data · Mencari Rekaman Sensor Tanpa Lokasi (NULL)",
			"goal": "Temukan seluruh rekaman pada tabel catatan_air yang kolom id_lokasi-nya masih kosong (NULL), urut pH terendah!",
			"table_name": "catatan_air",
			"headers": ["id_log", "id_lokasi", "ph"],
			"rows": [
				["LG-1", "L-02", "6.8"],
				["LG-2", "NULL", "4.9"],
				["LG-3", "NULL", "5.3"],
				["LG-4", "L-04", "7.1"]
			],
			"s1_label": "1. AMBIL DATA",
			"s1_opts": ["SELECT id_log, ph FROM catatan_air", "INSERT id_log, ph INTO catatan_air", "COUNT id_log FROM catatan_air"],
			"s2_label": "2. CEK NILAI KOSONG",
			"s2_opts": ["WHERE id_lokasi = NULL", "WHERE id_lokasi IS NULL", "WHERE id_lokasi == 'NULL'"],
			"s3_label": "3. URUTKAN KECIL->BESAR",
			"s3_opts": ["ORDER BY ph DESC", "GROUP BY ph ASC", "ORDER BY ph ASC"],
			"ans_1": 0, "ans_2": 1, "ans_3": 2,
			"explain": "Nilai tak diketahui (NULL) wajib diuji dengan IS NULL (bukan tanda '='), lalu diurutkan naik dari terkecil dengan ORDER BY ph ASC."
		},
		{
			"id": "src1-06",
			"title": "Pilar Basis Data · Total Volume Limbah per Sektor",
			"goal": "Jumlahkan total volume_liter per sektor, khusus sektor yang total volumenya melampaui 1000 liter!",
			"table_name": "tangki_limbah",
			"headers": ["sektor", "kode_pipa", "volume_liter"],
			"rows": [
				["Barat", "P-1", "650"],
				["Barat", "P-2", "500"],
				["Timur", "P-3", "300"],
				["Timur", "P-4", "420"]
			],
			"s1_label": "1. JUMLAHKAN NILAI",
			"s1_opts": ["SELECT sektor, COUNT(volume_liter)", "SELECT sektor, SUM(volume_liter)", "SELECT sektor, MIN(volume_liter)"],
			"s2_label": "2. KELOMPOK SEKTOR",
			"s2_opts": ["FROM tangki_limbah GROUP BY sektor", "FROM tangki_limbah WHERE sektor", "FROM tangki_limbah ORDER BY volume_liter"],
			"s3_label": "3. BATAS TOTAL",
			"s3_opts": ["WHERE SUM(volume_liter) > 1000", "HAVING SUM(volume_liter) > 1000", "DISTINCT SUM(volume_liter) > 1000"],
			"ans_1": 1, "ans_2": 0, "ans_3": 1,
			"explain": "SUM menjumlahkan angka volume_liter pada tiap kelompok sektor, kemudian HAVING menyaring hasil penjumlahan di atas 1000."
		},
		{
			"id": "src1-07",
			"title": "Pilar Basis Data · Daftar Wilayah Unik Tanpa Duplikat",
			"goal": "Ambil daftar kode_wilayah yang tercatat aktif tanpa menampilkan nilai kembar (duplikat), urut abjad A–Z!",
			"table_name": "log_stasiun",
			"headers": ["id_paket", "kode_wilayah", "aktif"],
			"rows": [
				["PK-1", "DANAU", "1"],
				["PK-2", "HUTAN", "1"],
				["PK-3", "DANAU", "1"],
				["PK-4", "CANDI", "0"]
			],
			"s1_label": "1. HAPUS DUPLIKAT",
			"s1_opts": ["SELECT DISTINCT kode_wilayah", "SELECT UNIQUE ROW kode_wilayah", "SELECT SUM kode_wilayah"],
			"s2_label": "2. SARING BARIS AKTIF",
			"s2_opts": ["FROM log_stasiun HAVING aktif = 1", "FROM log_stasiun WHERE aktif = 1", "FROM log_stasiun JOIN aktif = 1"],
			"s3_label": "3. URUT ABJAD",
			"s3_opts": ["ORDER BY kode_wilayah ASC", "GROUP BY aktif DESC", "WHERE kode_wilayah ASC"],
			"ans_1": 0, "ans_2": 1, "ans_3": 0,
			"explain": "DISTINCT menghilangkan baris hasil bernilai sama, sedangkan WHERE menyaring baris aktif sebelum hasil diurutkan."
		},
		{
			"id": "src1-08",
			"title": "Pilar Basis Data · Memperbarui Nilai Kalibrasi Sensor Tertentu",
			"goal": "Ubah nilai ph menjadi 7.0 HANYA pada baris sensor berkode 'SN-04' agar seluruh tabel tidak ikut tertimpa!",
			"table_name": "bacaan_dermaga",
			"headers": ["id_sensor", "ph", "zona"],
			"rows": [
				["SN-01", "7.1", "Utara"],
				["SN-04", "9.9", "Selatan"],
				["SN-07", "6.9", "Barat"],
				["SN-09", "7.2", "Timur"]
			],
			"s1_label": "1. PERINTAH UBAH",
			"s1_opts": ["UPDATE bacaan_dermaga", "ALTER TABLE bacaan_dermaga", "INSERT INTO bacaan_dermaga"],
			"s2_label": "2. NILAI BARU",
			"s2_opts": ["VALUES (ph = 7.0)", "SET ph = 7.0", "SELECT ph = 7.0"],
			"s3_label": "3. KUNCI SASARAN",
			"s3_opts": ["HAVING id_sensor = 'SN-04'", "GROUP BY 'SN-04'", "WHERE id_sensor = 'SN-04'"],
			"ans_1": 0, "ans_2": 1, "ans_3": 2,
			"explain": "UPDATE ... SET wajib dibatasi klausa WHERE pada primary key id_sensor agar tidak mengubah seluruh baris di dalam tabel."
		},
		{
			"id": "src1-09",
			"title": "Pilar Basis Data · Menghapus Log Uji Coba yang Rusak",
			"goal": "Hapus rekaman dari tabel log_uji yang memiliki nilai ph di bawah 0 (data korup akibat kabel putus)!",
			"table_name": "log_uji",
			"headers": ["id_log", "ph", "ket"],
			"rows": [
				["U-10", "7.0", "Valid"],
				["U-11", "-9.9", "Korup"],
				["U-12", "6.8", "Valid"],
				["U-13", "-1.0", "Korup"]
			],
			"s1_label": "1. OPERASI HAPUS BARIS",
			"s1_opts": ["DROP TABLE", "DELETE FROM", "TRUNCATE COLUMN"],
			"s2_label": "2. NAMA TABEL",
			"s2_opts": ["log_uji", "ph < 0", "WHERE log_uji"],
			"s3_label": "3. BATAS BARIS KORUP",
			"s3_opts": ["HAVING ph < 0", "WHERE ph < 0", "ON ph < 0"],
			"ans_1": 1, "ans_2": 0, "ans_3": 1,
			"explain": "DELETE FROM log_uji WHERE ph < 0 hanya menghapus baris yang memenuhi syarat tanpa menghancurkan struktur tabel (berbeda dari DROP TABLE)."
		},
		{
			"id": "src1-10",
			"title": "Pilar Basis Data · Mencari Suhu Puncak di Tiap Pos Pantau",
			"goal": "Ambil nilai suhu_c tertinggi pada setiap pos_id, lalu urutkan dari suhu puncak paling panas ke terendah!",
			"table_name": "suhu_harian",
			"headers": ["pos_id", "jam", "suhu_c"],
			"rows": [
				["POS-A", "12:00", "31.5"],
				["POS-A", "14:00", "36.2"],
				["POS-B", "12:00", "29.0"],
				["POS-B", "14:00", "30.4"]
			],
			"s1_label": "1. NILAI MAKSIMUM",
			"s1_opts": ["SELECT pos_id, MAX(suhu_c)", "SELECT pos_id, COUNT(suhu_c)", "SELECT pos_id, MIN(suhu_c)"],
			"s2_label": "2. KELOMPOK POS",
			"s2_opts": ["FROM suhu_harian GROUP BY pos_id", "FROM suhu_harian WHERE pos_id", "FROM suhu_harian HAVING pos_id"],
			"s3_label": "3. URUT MENURUN",
			"s3_opts": ["ORDER BY MAX(suhu_c) ASC", "ORDER BY MAX(suhu_c) DESC", "WHERE MAX(suhu_c) DESC"],
			"ans_1": 0, "ans_2": 0, "ans_3": 1,
			"explain": "MAX(suhu_c) mengambil nilai terbesar per kelompok pos_id, lalu ORDER BY ... DESC mengurutkan dari nilai tertinggi ke terendah."
		},
	],

	# =========================================================================
	# 2. INTI SISTEM OPERASI (10 soal) — Pilih Objek Kernel + Perintah OS
	# =========================================================================
	"source-2": [
		{
			"id": "src2-01",
			"title": "Inti Sistem · Memutus Siklus Saling Tunggu (Deadlock)",
			"goal": "P1 memegang X & menunggu Y, sedangkan P2 memegang Y & menunggu X. Pilih proses berprogres terkecil & solusinya!",
			"left_title": "1. PILIH PROSES SASARAN",
			"targets": [
				{"name": "Proses P1", "info": "Pegang X · Tunggu Y · Progres 85%"},
				{"name": "Proses P2", "info": "Pegang Y · Tunggu X · Progres 10%"},
				{"name": "Proses P3", "info": "Status: RUNNING normal tanpa kunci"}
			],
			"ans_target": 1,
			"right_title": "2. TINDAKAN KERNEL OS",
			"commands": [
				"Bebaskan resource-nya & tetapkan urutan kunci konsisten",
				"Tambah 10 proses baru agar antrean makin penuh",
				"Biarkan keduanya menunggu tanpa batas waktu"
			],
			"ans_cmd": 0,
			"explain": "Deadlock diputus dengan mem-preempt resource pada proses berprogres kecil (P2) dan mencegahnya lewat urutan permintaan resource yang seragam."
		},
		{
			"id": "src2-02",
			"title": "Inti Sistem · Mengatasi Kelaparan Proses (Starvation)",
			"goal": "Satu proses berprioritas rendah terus terlewati oleh proses baru selama 15 menit! Pilih proses korban & solusinya!",
			"left_title": "1. PILIH PROSES TERhambat",
			"targets": [
				{"name": "Tugas Sensor Cepat", "info": "Prioritas 1 (Tinggi) · Tunggu 0 dtk"},
				{"name": "Tugas Alarm Inti", "info": "Prioritas 2 (Sedang) · Tunggu 2 dtk"},
				{"name": "Tugas Arsip Log", "info": "Prioritas 9 (Rendah) · Tunggu 900 dtk"}
			],
			"ans_target": 2,
			"right_title": "2. MEKANISME PENJADWAL",
			"commands": [
				"Hapus antrean READY secara paksa",
				"Terapkan Aging (naikkan prioritas seiring lama menunggu)",
				"Ubah jatah waktu CPU (quantum) menjadi nol"
			],
			"ans_cmd": 1,
			"explain": "Aging mencegah starvation dengan menaikkan prioritas proses yang sudah menunggu terlalu lama hingga akhirnya mendapat jatah CPU."
		},
		{
			"id": "src2-03",
			"title": "Inti Sistem · Pergantian Proses (Context Switch) & PCB",
			"goal": "Jatah waktu quantum proses yang sedang memakai CPU habis! Pilih proses tersebut & langkah penyelamatan statusnya!",
			"left_title": "1. PILIH PROSES DI CPU",
			"targets": [
				{"name": "Proses Analitik", "info": "RUNNING · Quantum 20/20 ms HABIS"},
				{"name": "Proses Baca Disk", "info": "WAITING · Menunggu I/O selesai"},
				{"name": "Proses Selesai", "info": "TERMINATED · Sudah ditutup"}
			],
			"ans_target": 0,
			"right_title": "2. PROSEDUR CONTEXT SWITCH",
			"commands": [
				"Buang seluruh isi register agar mulai dari nol lagi",
				"Simpan register & PC ke PCB, lalu pindahkan ke antrean READY",
				"Pindahkan langsung ke TERMINATED walau belum selesai"
			],
			"ans_cmd": 1,
			"explain": "Saat quantum habis, OS menyimpan status eksekusi proses ke Process Control Block (PCB) lalu mengembalikannya ke keadaan READY."
		},
		{
			"id": "src2-04",
			"title": "Inti Sistem · Perlindungan Variabel Bersama (Race Condition)",
			"goal": "Dua thread mengubah saldo air bersama pada saat bersamaan sehingga angkanya kacau! Pilih proses kritis & pengamannya!",
			"left_title": "1. PILIH BAGIAN BERMASALAH",
			"targets": [
				{"name": "Thread Pembaca Jam", "info": "Hanya membaca konstanta read-only"},
				{"name": "Thread Hitung Debit", "info": "Menulis variabel global `total_debit` tanpa kunci"},
				{"name": "Thread Idle", "info": "Tidur menunggu interupsi"}
			],
			"ans_target": 1,
			"right_title": "2. SINKRONISASI KERNEL",
			"commands": [
				"Lindungi critical section dengan Mutex / Semaphore",
				"Hapus cache CPU pada seluruh core",
				"Perbesar ukuran partisi harddisk"
			],
			"ans_cmd": 0,
			"explain": "Race condition terjadi saat beberapa thread menulis data bersama tanpa sinkronisasi; Mutex memastikan hanya 1 thread masuk ke critical section."
		},
		{
			"id": "src2-05",
			"title": "Inti Sistem · Pemetaan Memori Virtual (Page Table)",
			"goal": "CPU meminta alamat pada Halaman Virtual 2 yang belum punya pemetaan ke Frame Fisik kosong! Pilih halaman & tugas OS!",
			"left_title": "1. PILIH HALAMAN VIRTUAL",
			"targets": [
				{"name": "Virtual Page 0", "info": "Valid = 1 · Terpeta ke Frame Fisik #4"},
				{"name": "Virtual Page 1", "info": "Valid = 1 · Terpeta ke Frame Fisik #7"},
				{"name": "Virtual Page 2", "info": "Valid = 0 (Page Fault · Belum di RAM)"}
			],
			"ans_target": 2,
			"right_title": "2. PENANGANAN PAGING OS",
			"commands": [
				"Muat halaman dari disk ke frame RAM kosong & perbarui Page Table",
				"Matikan komputer setiap kali terjadi Page Fault",
				"Hapus seluruh berkas sistem operasi di disk"
			],
			"ans_cmd": 0,
			"explain": "Saat mengakses halaman berstatus belum ada di RAM (Page Fault), OS memuatnya ke frame fisik dan mencatat pemetaannya di Page Table."
		},
		{
			"id": "src2-06",
			"title": "Inti Sistem · Selesai Operasi I/O Menuju Antrean Siap",
			"goal": "Satu proses baru saja menerima sinyal interupsi bahwa pembacaan disk I/O-nya SELESAI! Pilih proses & status tujuannya!",
			"left_title": "1. PILIH PROSES I/O",
			"targets": [
				{"name": "Proses Kriptografi", "info": "RUNNING · Sedang menghitung hash di CPU"},
				{"name": "Proses Muat Arsip", "info": "WAITING · Interupsi Disk I/O Selesai!"},
				{"name": "Proses Baru", "info": "NEW · Belum diinisialisasi"}
			],
			"ans_target": 1,
			"right_title": "2. TRANSISI KEADAAN PROSES",
			"commands": [
				"Pindahkan dari WAITING ke antrean READY menunggu giliran CPU",
				"Langsung paksa menimpa proses RUNNING tanpa penjadwal",
				"Biarkan selamanya di ruang WAITING"
			],
			"ans_cmd": 0,
			"explain": "Ketika operasi I/O tuntas, proses berpindah dari WAITING/BLOCKED kembali ke READY hingga dipilih dispatcher menuju RUNNING."
		},
		{
			"id": "src2-07",
			"title": "Inti Sistem · Penjadwalan Shortest Job First (SJF)",
			"goal": "Tiga tugas tiba bersamaan di antrean READY. Untuk meminimalkan rata-rata waktu tunggu (SJF), pilih tugas pertama & alasannya!",
			"left_title": "1. PILIH TUGAS PERTAMA",
			"targets": [
				{"name": "Kompresi Peta", "info": "Status: READY · Burst Time = 18 ms"},
				{"name": "Cek Sensor Cepat", "info": "Status: READY · Burst Time = 3 ms"},
				{"name": "Rekap Bulanan", "info": "Status: READY · Burst Time = 25 ms"}
			],
			"ans_target": 1,
			"right_title": "2. ATURAN PENJADWAL SJF",
			"commands": [
				"Jalankan proses dengan estimasi CPU burst paling pendek lebih dulu",
				"Jalankan proses dengan ukuran memori paling raksasa dulu",
				"Tunda semua proses pendek sampai proses panjang selesai"
			],
			"ans_cmd": 0,
			"explain": "Shortest Job First (SJF) mendahulukan proses dengan waktu eksekusi CPU terpendek (3 ms) sehingga rata-rata waktu tunggu antrean menjadi minimum."
		},
		{
			"id": "src2-08",
			"title": "Inti Sistem · Mengatasi Gejala Thrashing pada RAM",
			"goal": "Sistem menghabiskan 96% waktunya hanya untuk bongkar-pasang halaman (swapping) karena satu grup proses melebihi kapasitas RAM!",
			"left_title": "1. PILIH SUMBER BEBAN",
			"targets": [
				{"name": "Daemon Jam Kecil", "info": "Working Set: 4 MB · Page Fault 0/dtk"},
				{"name": "12 Proses Paralel Berat", "info": "Total Working Set > RAM · Page Fault 950/dtk"},
				{"name": "Driver Keyboard", "info": "Working Set: 1 MB · Stabil"}
			],
			"ans_target": 1,
			"right_title": "2. PEMULIHAN THRASHING",
			"commands": [
				"Kurangi derajat multiprogramming (tunda sebagian proses) / tambah RAM",
				"Jalankan lebih banyak aplikasi berat secara bersamaan",
				"Perkecil ukuran frame menjadi 1 bit"
			],
			"ans_cmd": 0,
			"explain": "Thrashing terjadi saat jumlah working set melebihi frame fisik; mengatasinya dengan mengurangi jumlah proses aktif bersamaan atau menambah RAM."
		},
		{
			"id": "src2-09",
			"title": "Inti Sistem · Alokasi Memori Best-Fit paling Hemat",
			"goal": "Proses baru membutuhkan tepat 18 MB RAM. Pilih blok kosong berdasarkan aturan Best-Fit beserta tujuannya!",
			"left_title": "1. PILIH BLOK RAM KOSONG",
			"targets": [
				{"name": "Blok Memori A", "info": "Kosong: 40 MB (sisa 22 MB)"},
				{"name": "Blok Memori B", "info": "Kosong: 20 MB (sisa 2 MB)"},
				{"name": "Blok Memori C", "info": "Kosong: 12 MB (tidak muat)"}
			],
			"ans_target": 1,
			"right_title": "2. PRINSIP BEST-FIT",
			"commands": [
				"Pilih blok kosong yang cukup muat dengan sisa ruang paling kecil",
				"Pilih blok yang ukurannya lebih kecil dari proses",
				"Selalu pilih blok paling besar agar terpecah"
			],
			"ans_cmd": 0,
			"explain": "Best-Fit memilih lubang memori kosong terkecil yang masih mencukupi (20 MB untuk kebutuhan 18 MB) agar menyisakan ruang terbuang minimum."
		},
		{
			"id": "src2-10",
			"title": "Inti Sistem · Proteksi Mode Kernel vs Mode Pengguna",
			"goal": "Sebuah aplikasi pengguna mencoba mengakses register perangkat keras disk secara langsung tanpa System Call!",
			"left_title": "1. PILIH PELANGGAR",
			"targets": [
				{"name": "Kernel Scheduler", "info": "Mode: Kernel (Bit Mode = 0) · Sah"},
				{"name": "Skrip Aplikasi User", "info": "Mode: User (Bit Mode = 1) · Akses I/O Langsung!"},
				{"name": "Interrupt Handler", "info": "Mode: Kernel · Sah"}
			],
			"ans_target": 1,
			"right_title": "2. TINDAKAN PROTEKSI OS",
			"commands": [
				"Tolak instruksi istimewa (trap) & wajibkan lewat System Call resmi",
				"Berikan akses penuh seluruh RAM kernel ke semua program user",
				"Matikan mekanisme dual-mode pada prosesor"
			],
			"ans_cmd": 0,
			"explain": "Dual-mode melindungi sistem: instruksi I/O istimewa dilarang di User Mode sehingga aplikasi harus meminta layanan OS lewat System Call."
		},
	],

	# =========================================================================
	# 3. ALTAR KRIPTOGRAFI (10 soal) — Kenop Angka Kunci + Sabuk Protokol
	# =========================================================================
	"source-3": [
		{
			"id": "src3-01",
			"title": "Altar Sandi · Melacak Kunci Caesar & Jaminan Keutuhan",
			"goal": "Tentukan besar pergeseran Caesar pada pesan The Source, lalu pilih pengaman pendeteksi perubahan isi!",
			"clue_top": "Plaintext: SUMBER   --->   Ciphertext: VXPEHU",
			"clue_sub": "Setiap huruf digeser maju (+K) langkah yang sama (S->V, U->X, M->P). Berapa nilai K?",
			"dial_label": "KUNCI GESER (+K)",
			"dial_unit": "langkah",
			"min_val": 1, "max_val": 8, "step_val": 1, "start_val": 1, "ans_val": 3,
			"proto_question": "Mekanisme apa yang mendeteksi perubahan 1 bit sekaligus mengautentikasi pengirim dengan kunci bersama?",
			"proto_opts": [
				"Base64 Encoding tanpa kunci",
				"HMAC-SHA256 dengan kunci rahasia bersama",
				"Kompresi ZIP ukuran berkas"
			],
			"ans_proto": 1,
			"explain": "S(18) ke V(21) bergeser +3 langkah, sedangkan HMAC-SHA256 menjaga integritas sekaligus keaslian pengirim memakai kunci bersama."
		},
		{
			"id": "src3-02",
			"title": "Altar Sandi · Perhitungan Enkripsi RSA & Pasangan Kunci",
			"goal": "Hitung nilai Ciphertext RSA untuk pesan M = 3, lalu pilih kunci pembukanya pada sisi penerima!",
			"clue_top": "Enkripsi RSA:  M = 3,  Kunci Publik (e = 3, n = 10)",
			"clue_sub": "Gunakan rumus C = M^e mod n  =  3^3 mod 10  (ingat 3^3 = 27, ambil sisa bagi 10)!",
			"dial_label": "CIPHERTEXT (C)",
			"dial_unit": "",
			"min_val": 1, "max_val": 9, "step_val": 1, "start_val": 1, "ans_val": 7,
			"proto_question": "Setelah dienkripsi dengan Kunci Publik penerima, kunci apa yang dapat mendekripsi pesan tersebut?",
			"proto_opts": [
				"Kunci Privat milik penerima sendiri",
				"Kunci Publik milik pengirim",
				"Nilai Salt publik di basis data"
			],
			"ans_proto": 0,
			"explain": "3^3 = 27 dan 27 mod 10 = 7, lalu ciphertext yang dikunci Kunci Publik penerima hanya dapat dibuka oleh Kunci Privat penerima."
		},
		{
			"id": "src3-03",
			"title": "Altar Sandi · Panjang Digest SHA-256 & Penyimpanan Password",
			"goal": "Atur jumlah digit heksadesimal keluaran SHA-256 (256-bit), lalu pilih cara aman menyimpan password!",
			"clue_top": "SHA-256 menghasilkan 256 bit  (1 digit Hex = 4 bit)",
			"clue_sub": "Berapa jumlah karakter heksadesimal tetap yang dihasilkan SHA-256 untuk masukan sepanjang apa pun?",
			"dial_label": "PANJANG HEX SHA-256",
			"dial_unit": "hex",
			"min_val": 16, "max_val": 128, "step_val": 16, "start_val": 16, "ans_val": 64,
			"proto_question": "Bagaimana cara terbaik menyimpan password akun penjaga di dalam tabel basis data?",
			"proto_opts": [
				"Hash satu-arah lambat (Argon2/bcrypt) + Random Salt unik per akun",
				"Enkripsi Caesar +3 agar admin mudah membaca password",
				"Hash MD5 cepat tanpa Salt sama sekali"
			],
			"ans_proto": 0,
			"explain": "256 bit ÷ 4 bit/hex = 64 digit heksadesimal tetap, dan password wajib disimpan memakai slow hash (Argon2/bcrypt) beserta Salt unik."
		},
		{
			"id": "src3-04",
			"title": "Altar Sandi · Skalabilitas Kunci Simetris vs Handshake TLS",
			"goal": "Hitung jumlah kunci simetris untuk 6 pos yang terhubung berpasangan, lalu pilih cara TLS mengatasi masalah ini!",
			"clue_top": "6 Pos Pemantau berkomunikasi berpasangan:  n(n − 1) ÷ 2",
			"clue_sub": "Jika tiap pasangan pos wajib memegang 1 kunci simetris sendiri, berapa total kunci untuk n = 6?",
			"dial_label": "TOTAL KUNCI SIMETRIS",
			"dial_unit": "kunci",
			"min_val": 3, "max_val": 21, "step_val": 3, "start_val": 6, "ans_val": 15,
			"proto_question": "Bagaimana protokol HTTPS / TLS menggabungkan kriptografi asimetris dan simetris secara efisien?",
			"proto_opts": [
				"Asimetris menyepakati kunci sesi, lalu cipher simetris (AES) mengenkripsi data",
				"Mengenkripsi seluruh video streaming hanya dengan RSA tanpa AES",
				"Mengganti semua enkripsi dengan encoding Base64"
			],
			"ans_proto": 0,
			"explain": "Untuk 6 pihak dibutuhkan 6×5÷2 = 15 kunci; TLS memakai kriptografi asimetris saat handshake untuk berbagi kunci sesi bagi AES yang cepat."
		},
		{
			"id": "src3-05",
			"title": "Altar Sandi · Ruang Kunci Caesar & Tanda Tangan Digital",
			"goal": "Setel jumlah seluruh kunci geser Caesar yang mengubah teks (tanpa geser 0), lalu pilih aturan Digital Signature!",
			"clue_top": "Alfabet Latin terdiri atas 26 huruf (A sampai Z)",
			"clue_sub": "Jika pergeseran 0 (atau 26) tidak mengubah teks asli, berapa banyak kunci geser Caesar yang efektif?",
			"dial_label": "RUANG KUNCI CAESAR",
			"dial_unit": "kunci",
			"min_val": 20, "max_val": 28, "step_val": 1, "start_val": 20, "ans_val": 25,
			"proto_question": "Pasangan kunci mana yang digunakan saat MEMBUAT lalu MEMVERIFIKASI tanda tangan digital?",
			"proto_opts": [
				"Buat dengan Kunci Privat penanda, verifikasi dengan Kunci Publik penanda",
				"Buat dengan Kunci Publik penerima, verifikasi dengan Kunci Privat penerima",
				"Buat dengan MD5 tanpa kunci sama sekali"
			],
			"ans_proto": 0,
			"explain": "Caesar hanya memiliki 25 kunci geser efektif (sangat mudah di-brute-force), sedangkan tanda tangan digital disegel Kunci Privat penanda."
		},
		{
			"id": "src3-06",
			"title": "Altar Sandi · Modulus Publik RSA & Kerahasiaan Kunci Privat",
			"goal": "Hitung nilai Totient Euler phi(n) untuk prima RSA p = 3 dan q = 7, lalu tentukan alasan merahasiakan Kunci Privat!",
			"clue_top": "Parameter Prima RSA:  p = 3  dan  q = 7   (n = 21)",
			"clue_sub": "Hitung nilai Totient Euler dengan rumus  phi(n) = (p - 1) x (q - 1)!",
			"dial_label": "NILAI TOTIENT phi(n)",
			"dial_unit": "",
			"min_val": 6, "max_val": 22, "step_val": 2, "start_val": 8, "ans_val": 12,
			"proto_question": "Mengapa Kunci Privat pada RSA tidak boleh pernah dibagikan kepada pihak lain?",
			"proto_opts": [
				"Siapa pun pemegangnya dapat membuka pesan rahasia & memalsukan tanda tangan pemilik",
				"Karena Kunci Privat hanya berlaku selama satu menit",
				"Karena Kunci Privat dipakai untuk mengompresi gambar PNG"
			],
			"ans_proto": 0,
			"explain": "phi(21) = (3-1)x(7-1) = 12 dipakai menghitung kunci privat d; kebocoran kunci privat menghancurkan kerahasiaan sekaligus keaslian identitas."
		},
		{
			"id": "src3-07",
			"title": "Altar Sandi · Ekspansi Ukuran Base64 & Fungsi Aslinya",
			"goal": "Hitung berapa karakter teks Base64 yang dihasilkan dari 6 Byte data biner, lalu pilih sifat Base64!",
			"clue_top": "Aturan Base64:  Setiap 3 Byte (24 bit)  --->  4 Karakter Base64",
			"clue_sub": "Jika sensor mengemas 6 Byte data biner ke Base64, berapa karakter teks yang dihasilkan?",
			"dial_label": "OUTPUT BASE64",
			"dial_unit": "karakter",
			"min_val": 4, "max_val": 12, "step_val": 1, "start_val": 6, "ans_val": 8,
			"proto_question": "Apakah mengubah data menjadi Base64 sudah melindungi kerahasiaan pesan dari penyadap?",
			"proto_opts": [
				"Tidak — Base64 hanyalah encoding biner ke teks yang langsung bisa didekode tanpa kunci",
				"Ya — Base64 setara dengan enkripsi AES-256",
				"Ya — Base64 adalah fungsi hash satu-arah permanen"
			],
			"ans_proto": 0,
			"explain": "6 Byte menghasilkan (6÷3)×4 = 8 karakter Base64, namun Base64 bukan enkripsi sehingga datanya tetap wajib dilindungi TLS/cipher."
		},
		{
			"id": "src3-08",
			"title": "Altar Sandi · Operasi Dekripsi XOR & Aturan Keunikan IV",
			"goal": "Hitung nilai desimal hasil 4-bit XOR `1010 XOR 1100`, lalu pilih aturan pemakaian Nonce / IV!",
			"clue_top": "Operasi 4-Bit XOR:   1010 (10)  XOR  1100 (12)",
			"clue_sub": "Ingat bit sama = 0, bit beda = 1 -> 0110 dalam biner. Berapa nilai angka desimal dari biner 0110?",
			"dial_label": "NILAI DESIMAL (0110)",
			"dial_unit": "",
			"min_val": 1, "max_val": 12, "step_val": 1, "start_val": 2, "ans_val": 6,
			"proto_question": "Mengapa Nonce atau IV pada mode stream / AES-GCM wajib berbeda untuk setiap enkripsi pesan?",
			"proto_opts": [
				"Mencegah pengulangan aliran kunci (keystream) yang membocorkan pola antarpesan",
				"Agar ukuran ciphertext menyusut menjadi 1 byte",
				"Supaya penerima tidak memerlukan kunci untuk mendekripsi"
			],
			"ans_proto": 0,
			"explain": "1010 XOR 1100 = 0110 (4 + 2 = 6), dan keunikan IV/Nonce mencegah aliran kunci XOR terulang pada dua pesan yang berbeda."
		},
		{
			"id": "src3-09",
			"title": "Altar Sandi · Efek Avalanche Hash & Kelemahan MD5",
			"goal": "Atur persentase rata-rata bit digest yang berubah saat 1 bit input diubah (Avalanche Effect), lalu evaluasi MD5!",
			"clue_top": "Sifat Efek Avalanche Fungsi Hash Kriptografis Ideal",
			"clue_sub": "Jika hanya 1 bit pada berkas pesan diubah, sekitar berapa persen bit keluaran hash yang ikut berubah acak?",
			"dial_label": "PERUBAHAN BIT HASH",
			"dial_unit": "%",
			"min_val": 10, "max_val": 90, "step_val": 10, "start_val": 10, "ans_val": 50,
			"proto_question": "Mengapa MD5 (128-bit) tidak lagi aman dipakai memverifikasi tanda tangan digital dokumen?",
			"proto_opts": [
				"Serangan kolisi (dua berkas berbeda ber-hash MD5 sama) sudah praktis dilakukan",
				"Karena hasil hash MD5 dapat di-unzip kembali menjadi berkas asli",
				"Karena MD5 hanya bekerja pada koneksi WiFi"
			],
			"ans_proto": 0,
			"explain": "Efek avalanche membalik sekitar 50% (separuh) bit digest saat 1 bit input berubah, dan MD5 ditinggalkan karena rentan serangan kolisi."
		},
		{
			"id": "src3-10",
			"title": "Altar Sandi · Dekripsi Vigenère & Sertifikat Otoritas (CA)",
			"goal": "Hitung posisi huruf asli (A=0..Z=25) saat huruf sandi 'J' (9) didekripsi dengan kunci 'D' (3), lalu pilih fungsi Sertifikat!",
			"clue_top": "Dekripsi Vigenère (A=0):  Huruf Sandi 'J' (9),  Huruf Kunci 'D' (3)",
			"clue_sub": "Hitung indeks huruf plaintext dengan rumus  P = (C − K) mod 26  =  (9 − 3)!",
			"dial_label": "INDEKS HURUF ASLI",
			"dial_unit": "(G)",
			"min_val": 1, "max_val": 12, "step_val": 1, "start_val": 2, "ans_val": 6,
			"proto_question": "Apa peran Sertifikat Digital yang ditandatangani Certificate Authority (CA) pada koneksi HTTPS?",
			"proto_opts": [
				"Mengikat Kunci Publik server dengan identitas resmi domain pemiliknya",
				"Menghapus kebutuhan enkripsi simetris pada sesi TLS",
				"Menyimpan daftar password pengguna dalam bentuk teks biasa"
			],
			"ans_proto": 0,
			"explain": "Indeks 9 − 3 = 6 (huruf 'G'), dan Sertifikat Digital CA menjamin bahwa kunci publik benar-benar milik domain resmi yang dituju."
		},
	],

	# =========================================================================
	# 4. GERBANG SINTESIS (10 soal) — Diagnostik Pipa 4-Bidang End-to-End
	#    Pemain mengklik 1 Simpul Bermasalah (0..3) + 1 Modul Perbaikan (0..2)!
	# =========================================================================
	"source-4": [
		{
			"id": "src4-01",
			"title": "Gerbang Sintesis · Data Sensor Hilang Sebelum Tampil di Dasbor",
			"symptom": "Gejala: Sensor menyala & mengirim angka di Serial Monitor, server aktif, tetapi grafik Dasbor kosong melompong!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "ADC normal · pH = 6.9 terbaca"},
				{"stage": "2. JARINGAN & MQTT", "status": "Pub: danau/ph · Sub: kota/ph"},
				{"stage": "3. PROSES SERVER OS", "status": "CPU 14% · Antrean lancar"},
				{"stage": "4. BASIS DATA SQL", "status": "Tabel log_air siap tulis"}
			],
			"ans_node": 1,
			"fixes": [
				"Samakan topik MQTT yang dilanggani Dasbor menjadi `danau/ph` & cek koneksi WiFi",
				"Ganti probe sensor pH yang masih terbaca normal di ADC",
				"Hapus tabel `log_air` di basis data pusat"
			],
			"ans_fix": 0,
			"explain": "Karena ADC sudah membaca pH normal, putusnya aliran ada pada ketidakcocokan topik MQTT antara publisher (`danau/ph`) dan subscriber (`kota/ph`)."
		},
		{
			"id": "src4-02",
			"title": "Gerbang Sintesis · Seluruh Rekaman Tercatat pada Detik yang Sama",
			"symptom": "Gejala: Ribuan data sensor masuk ke database dengan jam pencatatan yang membeku akibat dua layanan server saling mengunci!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Kirim paket tiap 5 dtk normal"},
				{"stage": "2. JARINGAN & TLS", "status": "TLS 1.3 & HMAC terverifikasi"},
				{"stage": "3. PROSES SERVER OS", "status": "Logger & Sync saling tunggu kunci!"},
				{"stage": "4. BASIS DATA SQL", "status": "Skema PK & FK valid"}
			],
			"ans_node": 2,
			"fixes": [
				"Putus siklus Deadlock pada layanan server & seragamkan urutan penguncian resource",
				"Matikan enkripsi TLS agar data dikirim sebagai teks biasa",
				"Cabut baterai seluruh sensor di lapangan"
			],
			"ans_fix": 0,
			"explain": "Dua proses server yang saling menunggu kunci menyebabkan deadlock sehingga antrean pencatat waktu berhenti memproses paket baru."
		},
		{
			"id": "src4-03",
			"title": "Gerbang Sintesis · Perintah Katup Palsu Menyusup di Tengah Malam",
			"symptom": "Gejala: Katup danau tiba-tiba menerima perintah buka palsu karena pesan MQTT tidak memverifikasi keaslian pengirim!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Katup solenoid & driver sehat"},
				{"stage": "2. JARINGAN & SANDI", "status": "HTTP/MQTT polos tanpa TLS & Signature"},
				{"stage": "3. PROSES SERVER OS", "status": "Penjadwal berjalan stabil"},
				{"stage": "4. BASIS DATA SQL", "status": "Riwayat perintah tersimpan rapi"}
			],
			"ans_node": 1,
			"fixes": [
				"Aktifkan TLS serta wajibkan verifikasi Digital Signature / HMAC pada setiap perintah katup",
				"Ubah tipe kolom primary key di basis data menjadi NULL",
				"Turunkan laju sampling ADC di bawah batas Nyquist"
			],
			"ans_fix": 0,
			"explain": "Tanpa enkripsi TLS dan tanda tangan digital/HMAC, penyusup di jaringan dapat menyuntikkan perintah palsu ke topik kendali aktuator."
		},
		{
			"id": "src4-04",
			"title": "Gerbang Sintesis · Laporan Rata-Rata Wilayah Gagal Dijalankan",
			"symptom": "Gejala: Paket sensor tiba utuh dan aman di server, tetapi dasbor gagal memuat rekap rata-rata pH akibat galat sintaks SQL!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Kalibrasi pH & ADC akurat"},
				{"stage": "2. JARINGAN & SANDI", "status": "MQTT QoS 1 over TLS aktif"},
				{"stage": "3. PROSES SERVER OS", "status": "RAM lega · Bebas thrashing"},
				{"stage": "4. BASIS DATA SQL", "status": "Query memakai `WHERE AVG(ph) < 6.5`"}
			],
			"ans_node": 3,
			"fixes": [
				"Pindahkan syarat fungsi agregat ke klausa `GROUP BY wilayah HAVING AVG(ph) < 6.5`",
				"Ganti komunikasi LoRa 5 km menjadi Bluetooth 10 meter",
				"Matikan semua proses kernel sistem operasi"
			],
			"ans_fix": 0,
			"explain": "SQL menolak fungsi agregat `AVG(ph)` di dalam klausa `WHERE`; penyaringan kelompok hasil agregasi harus menggunakan `GROUP BY` dan `HAVING`."
		},
		{
			"id": "src4-05",
			"title": "Gerbang Sintesis · Pembacaan pH Meleset +0,6 di Semua Laporan",
			"symptom": "Gejala: Jaringan aman, OS lancar, dan SQL benar, tetapi seluruh angka pH di dasbor selalu lebih tinggi 0,6 dari uji laboratorium!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Baca 7.6 pada larutan acuan 7.0"},
				{"stage": "2. JARINGAN & SANDI", "status": "Digest SHA-256 cocok 100%"},
				{"stage": "3. PROSES SERVER OS", "status": "Thread sinkron dengan Mutex"},
				{"stage": "4. BASIS DATA SQL", "status": "Relasi PK–FK konsisten"}
			],
			"ans_node": 0,
			"fixes": [
				"Terapkan kalibrasi offset satu-titik sebesar −0,6 pH pada node sensor di lapangan",
				"Ganti algoritma hash SHA-256 menjadi MD5",
				"Hapus indeks primary key pada tabel pengukuran"
			],
			"ans_fix": 0,
			"explain": "Ketika data utuh sepanjang jaringan hingga database namun nilainya melenceng tetap +0,6, sumbernya adalah galat sistematis sensor yang butuh kalibrasi −0,6."
		},
		{
			"id": "src4-06",
			"title": "Gerbang Sintesis · Data Duplikat Mengacaukan Identitas Sensor",
			"symptom": "Gejala: Tabel registrasi menyimpan tiga baris berbeda dengan kode sensor yang kembar sama persis sehingga laporan JOIN berlipat ganda!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Tiap unit bekerja normal"},
				{"stage": "2. JARINGAN & SANDI", "status": "Sertifikat CA server valid"},
				{"stage": "3. PROSES SERVER OS", "status": "Jadwal CPU Round-Robin normal"},
				{"stage": "4. BASIS DATA SQL", "status": "Kolom `id_sensor` tanpa Primary Key"}
			],
			"ans_node": 3,
			"fixes": [
				"Bersihkan baris duplikat lalu tetapkan `id_sensor` sebagai Primary Key (unik & NOT NULL)",
				"Cabut kabel ground pada papan rangkaian sensor",
				"Gunakan IV statis yang sama berulang-ulang pada AES-CTR"
			],
			"ans_fix": 0,
			"explain": "Tanpa kendala Primary Key, kolom identitas dapat kembar atau NULL dan merusak integritas entitas saat digabung (JOIN) dengan tabel lain."
		},
		{
			"id": "src4-07",
			"title": "Gerbang Sintesis · Katup Darurat Terlambat Menutup Saat Limbah Lewat",
			"symptom": "Gejala: Sensor mendeteksi pH asam 4.8 tepat waktu, tetapi katup baru menutup 9 detik kemudian karena menunggu balasan server jauh!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Keputusan katup dikirim ke Cloud jauh"},
				{"stage": "2. JARINGAN & SANDI", "status": "Jalur satelit WAN padat (delay 9 dtk)"},
				{"stage": "3. PROSES SERVER OS", "status": "Server pusat sehat"},
				{"stage": "4. BASIS DATA SQL", "status": "Arsip time-series berjalan normal"}
			],
			"ans_node": 0,
			"fixes": [
				"Pindahkan logika pemicu aktuator darurat + histeresis ke Edge Node lokal di dekat pipa",
				"Simpan password admin dalam bentuk teks biasa di Git",
				"Ubah semua query SELECT menjadi CROSS JOIN"
			],
			"ans_fix": 0,
			"explain": "Kendali keselamatan yang menuntut waktu respons di bawah 1–2 detik wajib dieksekusi secara lokal (Edge Computing) tanpa menunggu putaran ke Cloud."
		},
		{
			"id": "src4-08",
			"title": "Gerbang Sintesis · Kebocoran Tabel Akun Operator Stasiun",
			"symptom": "Gejala: Pencuri salinan backup database langsung mengetahui seluruh password asli operator karena disimpan tanpa hashing aman!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Firmware bertanda tangan digital"},
				{"stage": "2. KRIPTOGRAFI AKUN", "status": "Password disimpan Base64 tanpa Salt"},
				{"stage": "3. PROSES SERVER OS", "status": "Proteksi Kernel/User mode aktif"},
				{"stage": "4. BASIS DATA SQL", "status": "Backup teratur setiap malam"}
			],
			"ans_node": 1,
			"fixes": [
				"Ganti penyimpanan password ke slow hash satu-arah (Argon2id / bcrypt) + Salt acak per user",
				"Hapus seluruh backup basis data agar tidak ada cadangan",
				"Matikan penjadwalan CPU pada server utama"
			],
			"ans_fix": 0,
			"explain": "Base64 dapat langsung didekode tanpa kunci; password wajib disimpan sebagai digest slow-hash satu-arah (Argon2/bcrypt) dengan Salt unik."
		},
		{
			"id": "src4-09",
			"title": "Gerbang Sintesis · Server Pengumpul Melambat Akibat Swapping Ekstrem",
			"symptom": "Gejala: Paket MQTT tertumpuk tak terolah karena RAM server habis dan disk sibuk melakukan page-in/page-out 99% waktu!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Pengiriman hemat lewat ambang"},
				{"stage": "2. JARINGAN & SANDI", "status": "Koneksi TLS & kunci sesi valid"},
				{"stage": "3. MEMORI SERVER OS", "status": "Page Fault 1200/dtk (Thrashing!)"},
				{"stage": "4. BASIS DATA SQL", "status": "Indeks tabel optimal"}
			],
			"ans_node": 2,
			"fixes": [
				"Batasi jumlah proses berat yang berjalan serentak agar working set muat di RAM fisik",
				"Matikan kalibrasi sensor pH di dermaga",
				"Ganti pemisah topik MQTT `/` menjadi spasi"
			],
			"ans_fix": 0,
			"explain": "Gejala page fault beruntun akibat working set melampaui RAM disebut thrashing; diatasi dengan menurunkan derajat multiprogramming atau menambah RAM."
		},
		{
			"id": "src4-10",
			"title": "Gerbang Sintesis · Rekaman Pengukuran Mengarah ke Lokasi Hantu",
			"symptom": "Gejala: Tabel pengukuran menyimpan `id_lokasi = 'L-99'`, padahal kode `'L-99'` sama sekali tidak terdaftar di tabel induk `lokasi`!",
			"nodes": [
				{"stage": "1. PERANGKAT IOT", "status": "Baterai Deep Sleep hemat"},
				{"stage": "2. JARINGAN & SANDI", "status": "Enkripsi AES-256-GCM Nonce unik"},
				{"stage": "3. PROSES SERVER OS", "status": "Tidak ada starvation proses"},
				{"stage": "4. BASIS DATA SQL", "status": "Kolom `id_lokasi` tanpa Foreign Key"}
			],
			"ans_node": 3,
			"fixes": [
				"Perbaiki kode lokasi yatim lalu pasang kendala Foreign Key ke `lokasi(id_lokasi)`",
				"Gunakan password default pabrik `admin/admin` pada router",
				"Hubungkan kutub positif baterai langsung ke Ground"
			],
			"ans_fix": 0,
			"explain": "Kendala Foreign Key menjaga integritas referensial sehingga tabel anak tidak pernah bisa menyimpan rujukan ke baris induk yang tidak ada."
		},
	],
}


static func pool_of(challenge_id: String) -> Array:
	return POOLS.get(challenge_id, [])
