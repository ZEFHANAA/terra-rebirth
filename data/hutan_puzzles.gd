class_name HutanPuzzles
extends RefCounted
## Bank 40 soal visual ramah pemula untuk Map 2 (Hutan Pengetahuan - Basis Data).
## Setiap objek quest memiliki 10 soal sederhana; hanya 1 soal yang diundi acak
## saat objek dibuka, dan setelah dijawab benar panel langsung tertutup.
##
##   hutan-1 (Papan Data)       -> "db_key"    : Klik 1 kolom yang SELALU UNIK (Primary Key)
##   hutan-2 (Buku Registri)    -> "relation"  : Hubungkan 1 pasang kolom berkode sama pada 2 tabel
##   hutan-3 (Catatan Lapangan) -> "db_rescue" : Ketuk 2 kotak data yang salah (ID kembar/kosong atau angka salah)
##   hutan-4 (Pompa Rusak)      -> "db_valve"  : Atur 2 tombol saringan pipa agar sesuai permintaan

const BANK := {
	# =========================================================================
	# 1. PAPAN DATA (10 soal) — Pilih 1 Kolom Kunci Utama (Primary Key)
	# =========================================================================
	"hutan-1": [
		{
			"id": "hk-01",
			"title": "Kunci Utama · Tabel Sumber Air",
			"prompt": "Klik 1 kolom yang isinya SELALU UNIK (tidak ada yang kembar) untuk dijadikan Kunci Utama!",
			"table_name": "sumber_air",
			"cols": ["id_sumber", "nama", "ph", "lokasi"],
			"rows": [
				["SA-01", "Sungai Biru", "5.5", "Hulu"],
				["SA-02", "Sumur Tua", "6.2", "Rawa"],
				["SA-03", "Sungai Biru", "5.5", "Hulu"],
				["SA-04", "Mata Air", "6.2", "Rawa"],
			],
			"pk": "id_sumber",
			"explain": "id_sumber selalu berbeda di setiap baris, sehingga tepat menjadi Kunci Utama (Primary Key)."
		},
		{
			"id": "hk-02",
			"title": "Kunci Utama · Tabel Sensor Hutan",
			"prompt": "Klik 1 kolom yang isinya SELALU UNIK di setiap baris untuk dipasang Kunci Utama!",
			"table_name": "sensor_hutan",
			"cols": ["zona", "jenis", "no_seri", "baterai"],
			"rows": [
				["Utara", "Sensor pH", "SN-101", "80%"],
				["Selatan", "Sensor Suhu", "SN-102", "80%"],
				["Utara", "Sensor pH", "SN-103", "60%"],
				["Selatan", "Sensor Suhu", "SN-104", "60%"],
			],
			"pk": "no_seri",
			"explain": "no_seri tidak pernah kembar antar-sensor, sehingga aman menjadi Kunci Utama."
		},
		{
			"id": "hk-03",
			"title": "Kunci Utama · Tabel Botol Sampel",
			"prompt": "Kolom mana yang tidak punya data kembar sama sekali? Klik kolomnya!",
			"table_name": "botol_sampel",
			"cols": ["hari", "kode_botol", "warna_air", "petugas"],
			"rows": [
				["Senin", "BT-01", "Jernih", "Raka"],
				["Senin", "BT-02", "Keruh", "Sari"],
				["Selasa", "BT-03", "Jernih", "Raka"],
				["Selasa", "BT-04", "Keruh", "Sari"],
			],
			"pk": "kode_botol",
			"explain": "kode_botol unik untuk setiap botol sampel, sedangkan hari, warna, dan petugas berulang."
		},
		{
			"id": "hk-04",
			"title": "Kunci Utama · Tabel Pohon Hutan",
			"prompt": "Pilih 1 kolom yang layak menjadi Kunci Utama (unik & tidak kosong)!",
			"table_name": "pohon_hutan",
			"cols": ["id_pohon", "jenis_pohon", "tinggi", "kondisi"],
			"rows": [
				["PH-01", "Meranti", "20 m", "Sehat"],
				["PH-02", "Damar", "15 m", "Sehat"],
				["PH-03", "Meranti", "20 m", "Tua"],
				["PH-04", "Damar", "15 m", "Tua"],
			],
			"pk": "id_pohon",
			"explain": "id_pohon membedakan setiap pohon secara unik."
		},
		{
			"id": "hk-05",
			"title": "Kunci Utama · Tabel Laporan Warga",
			"prompt": "Klik 1 kolom pengenal unik yang tidak pernah kembar di tabel laporan_warga!",
			"table_name": "laporan_warga",
			"cols": ["pelapor", "desa", "no_laporan", "masalah"],
			"rows": [
				["Pak Tani", "Hulu", "LP-01", "Air Keruh"],
				["Bu Nenek", "Hilir", "LP-02", "Bau"],
				["Pak Tani", "Hulu", "LP-03", "Air Keruh"],
				["Bu Nenek", "Hilir", "LP-04", "Bau"],
			],
			"pk": "no_laporan",
			"explain": "Orang yang sama bisa melapor lebih dari sekali, jadi yang unik adalah no_laporan."
		},
		{
			"id": "hk-06",
			"title": "Kunci Utama · Tabel Pos Pantau",
			"prompt": "Klik 1 kolom yang nilainya unik dan tidak pernah kosong!",
			"table_name": "pos_pantau",
			"cols": ["sungai", "status", "penjaga", "kode_pos"],
			"rows": [
				["Sungai Biru", "Aktif", "Bima", "POS-1"],
				["Sungai Kabut", "Rusak", "Bima", "POS-2"],
				["Sungai Biru", "Aktif", "(kosong)", "POS-3"],
				["Sungai Kabut", "Rusak", "Citra", "POS-4"],
			],
			"pk": "kode_pos",
			"explain": "kode_pos selalu terisi dan berbeda di setiap baris."
		},
		{
			"id": "hk-07",
			"title": "Kunci Utama · Tabel Sumur Desa",
			"prompt": "Pilih 1 kolom yang bisa menjadi Kunci Utama pada tabel sumur_desa!",
			"table_name": "sumur_desa",
			"cols": ["blok", "id_sumur", "kedalaman", "air"],
			"rows": [
				["Utara", "SM-11", "12 m", "Bersih"],
				["Barat", "SM-12", "15 m", "Keruh"],
				["Utara", "SM-13", "12 m", "Bersih"],
				["Barat", "SM-14", "15 m", "Keruh"],
			],
			"pk": "id_sumur",
			"explain": "id_sumur unik untuk tiap sumur warga."
		},
		{
			"id": "hk-08",
			"title": "Kunci Utama · Tabel Alat Ukur",
			"prompt": "Klik 1 kolom yang setiap barisnya berbeda untuk dijadikan Kunci Utama!",
			"table_name": "alat_ukur",
			"cols": ["kode_alat", "nama_alat", "ruang", "kondisi"],
			"rows": [
				["AL-01", "pH Meter", "Lab A", "Baik"],
				["AL-02", "Termometer", "Lab B", "Baik"],
				["AL-03", "pH Meter", "Lab A", "Perlu Uji"],
				["AL-04", "Termometer", "Lab B", "Perlu Uji"],
			],
			"pk": "kode_alat",
			"explain": "Ada beberapa pH Meter dan Termometer, tetapi kode_alat tiap unit selalu unik."
		},
		{
			"id": "hk-09",
			"title": "Kunci Utama · Tabel Tangki Filter",
			"prompt": "Klik 1 kolom yang isinya unik di setiap baris tabel tangki_filter!",
			"table_name": "tangki_filter",
			"cols": ["bahan", "ukuran", "id_tangki", "status"],
			"rows": [
				["Karbon", "500 L", "TG-01", "Penuh"],
				["Pasir", "500 L", "TG-02", "Aktif"],
				["Karbon", "750 L", "TG-03", "Penuh"],
				["Pasir", "750 L", "TG-04", "Aktif"],
			],
			"pk": "id_tangki",
			"explain": "id_tangki membedakan setiap unit tangki tanpa ada nilai yang kembar."
		},
		{
			"id": "hk-10",
			"title": "Kunci Utama · Tabel Ranger Hutan",
			"prompt": "Pilih 1 kolom yang tepat sebagai Kunci Utama pendataan ranger_hutan!",
			"table_name": "ranger_hutan",
			"cols": ["nama", "id_ranger", "shift", "pos"],
			"rows": [
				["Budi", "RG-01", "Pagi", "Hulu"],
				["Sari", "RG-02", "Malam", "Rawa"],
				["Budi", "RG-03", "Pagi", "Hulu"],
				["Damar", "RG-04", "Malam", "Rawa"],
			],
			"pk": "id_ranger",
			"explain": "Nama orang bisa saja sama (dua orang bernama Budi), sehingga Kunci Utama wajib memakai id_ranger."
		},
	],

	# =========================================================================
	# 2. BUKU REGISTRI (10 soal) — Hubungkan 2 Tabel Sederhana (1 garis)
	# =========================================================================
	"hutan-2": [
		{
			"id": "hr-01",
			"title": "Relasi Tabel · Lokasi & Sumber Air",
			"prompt": "Hubungkan kolom yang punya KODE SAMA (L-01, L-02) di tabel kiri dan tabel kanan!",
			"data": {
				"prompt": "Klik kolom berkode L-01, L-02 di tabel kiri, lalu klik pasangannya di tabel kanan!",
				"tables": [
					{"name": "lokasi", "cols": [{"n": "id_lokasi", "pk": true}, {"n": "nama_lokasi"}], "rows": [["L-01", "Hutan Utara"], ["L-02", "Rawa Hilir"]]},
					{"name": "sumber_air", "cols": [{"n": "id_sumber", "pk": true}, {"n": "nama"}, {"n": "id_lokasi", "fk": true}], "rows": [["SA-01", "Sungai Biru", "L-01"], ["SA-02", "Sumur Tua", "L-02"]]}
				],
				"links": [{"a": "sumber_air.id_lokasi", "b": "lokasi.id_lokasi", "card": "N:1"}]
			},
			"explain": "Kolom id_lokasi menghubungkan setiap sumber air ke nama lokasinya."
		},
		{
			"id": "hr-02",
			"title": "Relasi Tabel · Peneliti & Catatan Uji",
			"prompt": "Hubungkan kolom kode peneliti (P-01, P-02) yang menghubungkan kedua tabel ini!",
			"data": {
				"prompt": "Lihat contoh isi tabel di bawah, lalu sambungkan dua kolom yang berisi kode P-01 & P-02!",
				"tables": [
					{"name": "peneliti", "cols": [{"n": "id_peneliti", "pk": true}, {"n": "nama"}], "rows": [["P-01", "Raka"], ["P-02", "Sari"]]},
					{"name": "catatan_uji", "cols": [{"n": "no_uji", "pk": true}, {"n": "id_peneliti", "fk": true}, {"n": "ph"}], "rows": [["U-1", "P-01", "5.4"], ["U-2", "P-02", "6.8"]]}
				],
				"links": [{"a": "catatan_uji.id_peneliti", "b": "peneliti.id_peneliti", "card": "N:1"}]
			},
			"explain": "id_peneliti pada catatan_uji menunjuk siapa peneliti yang melakukan pengujian."
		},
		{
			"id": "hr-03",
			"title": "Relasi Tabel · Zona & Sensor",
			"prompt": "Hubungkan kolom kode zona (Z-1, Z-2) antara tabel zona dan tabel sensor!",
			"data": {
				"prompt": "Klik kolom berkode Z-1, Z-2 di kiri lalu klik kolom berkode sama di kanan!",
				"tables": [
					{"name": "zona", "cols": [{"n": "kd_zona", "pk": true}, {"n": "area"}], "rows": [["Z-1", "Hulu"], ["Z-2", "Lembah"]]},
					{"name": "sensor", "cols": [{"n": "id_sensor", "pk": true}, {"n": "kd_zona", "fk": true}, {"n": "alat"}], "rows": [["S-1", "Z-1", "pH"], ["S-2", "Z-2", "Suhu"]]}
				],
				"links": [{"a": "sensor.kd_zona", "b": "zona.kd_zona", "card": "N:1"}]
			},
			"explain": "kd_zona menghubungkan sensor dengan zona tempat alat itu dipasang."
		},
		{
			"id": "hr-04",
			"title": "Relasi Tabel · Spesies & Pohon",
			"prompt": "Sambungkan tabel spesies dan tabel pohon melalui kolom kode spesiesnya!",
			"data": {
				"prompt": "Cari kolom yang sama-sama berisi SP-1 dan SP-2, lalu hubungkan keduanya!",
				"tables": [
					{"name": "spesies", "cols": [{"n": "id_spesies", "pk": true}, {"n": "jenis"}], "rows": [["SP-1", "Meranti"], ["SP-2", "Damar"]]},
					{"name": "pohon", "cols": [{"n": "id_pohon", "pk": true}, {"n": "id_spesies", "fk": true}, {"n": "tinggi"}], "rows": [["PH-1", "SP-1", "22 m"], ["PH-2", "SP-2", "18 m"]]}
				],
				"links": [{"a": "pohon.id_spesies", "b": "spesies.id_spesies", "card": "N:1"}]
			},
			"explain": "pohon.id_spesies merujuk spesies.id_spesies agar jenis pohon tercatat rapi."
		},
		{
			"id": "hr-05",
			"title": "Relasi Tabel · Zat Racun & Sampel",
			"prompt": "Hubungkan tabel zat_racun dengan tabel sampel_air melalui kolom kode zat!",
			"data": {
				"prompt": "Sambungkan dua kolom yang sama-sama menyimpan kode ZT-1 dan ZT-2!",
				"tables": [
					{"name": "zat_racun", "cols": [{"n": "id_zat", "pk": true}, {"n": "nama_zat"}], "rows": [["ZT-1", "Merkuri"], ["ZT-2", "Nitrat"]]},
					{"name": "sampel_air", "cols": [{"n": "id_sampel", "pk": true}, {"n": "id_zat", "fk": true}, {"n": "status"}], "rows": [["SM-1", "ZT-1", "Bahaya"], ["SM-2", "ZT-2", "Waspada"]]}
				],
				"links": [{"a": "sampel_air.id_zat", "b": "zat_racun.id_zat", "card": "N:1"}]
			},
			"explain": "id_zat menghubungkan temuan sampel air dengan katalog nama zat pencemarnya."
		},
		{
			"id": "hr-06",
			"title": "Relasi Tabel · Sungai & Pos Pantau",
			"prompt": "Hubungkan tabel sungai dengan tabel pos_pantau!",
			"data": {
				"prompt": "Lihat contoh isi SG-1 dan SG-2 di bawah, lalu hubungkan kedua kolomnya!",
				"tables": [
					{"name": "sungai", "cols": [{"n": "id_sungai", "pk": true}, {"n": "nama"}], "rows": [["SG-1", "Sungai Biru"], ["SG-2", "Sungai Kabut"]]},
					{"name": "pos_pantau", "cols": [{"n": "id_pos", "pk": true}, {"n": "id_sungai", "fk": true}, {"n": "desa"}], "rows": [["PS-1", "SG-1", "Hulu"], ["PS-2", "SG-2", "Hilir"]]}
				],
				"links": [{"a": "pos_pantau.id_sungai", "b": "sungai.id_sungai", "card": "N:1"}]
			},
			"explain": "pos_pantau.id_sungai menghubungkan pos dengan sungai yang dipantaunya."
		},
		{
			"id": "hr-07",
			"title": "Relasi Tabel · Alat Ukur & Kalibrasi",
			"prompt": "Hubungkan riwayat kalibrasi dengan tabel alat_ukur yang bersangkutan!",
			"data": {
				"prompt": "Sambungkan kolom berkode A-01 dan A-02 di kedua tabel!",
				"tables": [
					{"name": "alat_ukur", "cols": [{"n": "kd_alat", "pk": true}, {"n": "nama_alat"}], "rows": [["A-01", "pH Meter"], ["A-02", "Termometer"]]},
					{"name": "kalibrasi", "cols": [{"n": "no_uji", "pk": true}, {"n": "kd_alat", "fk": true}, {"n": "hasil"}], "rows": [["K-1", "A-01", "Lulus"], ["K-2", "A-02", "Lulus"]]}
				],
				"links": [{"a": "kalibrasi.kd_alat", "b": "alat_ukur.kd_alat", "card": "N:1"}]
			},
			"explain": "kd_alat pada tabel kalibrasi menunjuk alat mana yang diuji."
		},
		{
			"id": "hr-08",
			"title": "Relasi Tabel · Ranger & Jadwal Jaga",
			"prompt": "Hubungkan tabel ranger dengan tabel jadwal_jaga!",
			"data": {
				"prompt": "Klik kolom berkode R-01, R-02 di tabel kiri lalu klik pasangannya di tabel kanan!",
				"tables": [
					{"name": "ranger", "cols": [{"n": "id_ranger", "pk": true}, {"n": "nama"}], "rows": [["R-01", "Bima"], ["R-02", "Citra"]]},
					{"name": "jadwal_jaga", "cols": [{"n": "id_jadwal", "pk": true}, {"n": "id_ranger", "fk": true}, {"n": "shift"}], "rows": [["J-1", "R-01", "Pagi"], ["J-2", "R-02", "Malam"]]}
				],
				"links": [{"a": "jadwal_jaga.id_ranger", "b": "ranger.id_ranger", "card": "N:1"}]
			},
			"explain": "id_ranger menghubungkan jadwal piket dengan data anggota ranger."
		},
		{
			"id": "hr-09",
			"title": "Relasi Tabel · Dusun & Sumur Warga",
			"prompt": "Hubungkan tabel dusun dengan tabel sumur_warga!",
			"data": {
				"prompt": "Sambungkan dua kolom yang sama-sama berisi kode D-01 dan D-02!",
				"tables": [
					{"name": "dusun", "cols": [{"n": "id_dusun", "pk": true}, {"n": "nama_dusun"}], "rows": [["D-01", "Hulu"], ["D-02", "Kebon"]]},
					{"name": "sumur_warga", "cols": [{"n": "id_sumur", "pk": true}, {"n": "id_dusun", "fk": true}, {"n": "ph"}], "rows": [["SM-1", "D-01", "6.8"], ["SM-2", "D-02", "5.5"]]}
				],
				"links": [{"a": "sumur_warga.id_dusun", "b": "dusun.id_dusun", "card": "N:1"}]
			},
			"explain": "id_dusun mencatat di dusun mana setiap sumur warga berada."
		},
		{
			"id": "hr-10",
			"title": "Relasi Tabel · Media Filter & Tangki",
			"prompt": "Hubungkan tabel media_filter dengan tabel tangki_pompa!",
			"data": {
				"prompt": "Klik kolom kd_media (M-1, M-2) di kiri lalu hubungkan ke kd_media di kanan!",
				"tables": [
					{"name": "media_filter", "cols": [{"n": "kd_media", "pk": true}, {"n": "bahan"}], "rows": [["M-1", "Karbon"], ["M-2", "Zeolit"]]},
					{"name": "tangki_pompa", "cols": [{"n": "id_tangki", "pk": true}, {"n": "kd_media", "fk": true}, {"n": "liter"}], "rows": [["T-1", "M-1", "500 L"], ["T-2", "M-2", "750 L"]]}
				],
				"links": [{"a": "tangki_pompa.kd_media", "b": "media_filter.kd_media", "card": "N:1"}]
			},
			"explain": "kd_media pada tangki_pompa menunjuk jenis bahan penyaring di tabel media_filter."
		},
	],

	# =========================================================================
	# 3. CATATAN LAPANGAN (10 soal) — Cari 2 Kotak Data yang Salah (4x3 simpel!)
	# =========================================================================
	"hutan-3": [
		{
			"id": "hd-01",
			"title": "Cek Data Rusak · Tabel Sumber Air",
			"prompt": "Klik 2 kotak data yang SALAH pada tabel di bawah (ID kembar/kosong, atau kolom angka berisi teks)!",
			"table_name": "sumber_air",
			"rules": ["① Kolom ID tidak boleh kembar atau kosong", "② Kolom Angka pH harus berisi angka (0 – 14)"],
			"cols": ["id_sumber (ID)", "nama_sumber", "ph (Angka)"],
			"rows": [
				["SA-01", "Mata Air Hulu", "6.8"],
				["SA-01", "Rawa Gelap", "5.4"],
				["SA-03", "Sungai Biru", "KERUH"],
				["SA-04", "Pancuran Batu", "7.0"],
			],
			"bad_cells": [
				{"r": 1, "c": 0, "tag": "ID Kembar (SA-01)"},
				{"r": 2, "c": 2, "tag": "Bukan Angka (KERUH)"},
			],
			"explain": "SA-01 tertulis dua kali, dan kolom angka pH tidak boleh diisi kata 'KERUH'."
		},
		{
			"id": "hd-02",
			"title": "Cek Data Rusak · Tabel Sensor Hutan",
			"prompt": "Temukan dan klik 2 kotak data yang SALAH pada catatan sensor berikut!",
			"table_name": "sensor_hutan",
			"rules": ["① Kolom ID tidak boleh kosong / kembar", "② Baterai (%) harus berupa angka 0 – 100"],
			"cols": ["id_sensor (ID)", "lokasi", "baterai (%)"],
			"rows": [
				["SN-01", "Hutan Utara", "85"],
				["(KOSONG)", "Lembah Barat", "70"],
				["SN-03", "Tebing Timur", "90"],
				["SN-04", "Rawa Selatan", "PENUH"],
			],
			"bad_cells": [
				{"r": 1, "c": 0, "tag": "ID Kosong"},
				{"r": 3, "c": 2, "tag": "Bukan Angka (PENUH)"},
			],
			"explain": "ID sensor wajib terisi (tidak boleh kosong), dan kolom angka baterai harus ditulis angka, bukan kata 'PENUH'."
		},
		{
			"id": "hd-03",
			"title": "Cek Data Rusak · Tabel Suhu Air",
			"prompt": "Klik 2 kotak data yang SALAH agar tabel suhu_air bisa disimpan!",
			"table_name": "suhu_air",
			"rules": ["① Kode Botol (ID) tidak boleh kembar", "② Suhu (°C) harus berupa angka, bukan huruf"],
			"cols": ["kode_botol (ID)", "titik_ambil", "suhu (°C)"],
			"rows": [
				["BT-01", "Hulu Sungai", "22"],
				["BT-02", "Tengah Sungai", "DINGIN"],
				["BT-03", "Muara Rawa", "26"],
				["BT-01", "Sumur Desa", "24"],
			],
			"bad_cells": [
				{"r": 1, "c": 2, "tag": "Bukan Angka (DINGIN)"},
				{"r": 3, "c": 0, "tag": "ID Kembar (BT-01)"},
			],
			"explain": "Kolom suhu harus berisi angka derajat, dan kode BT-01 tidak boleh dipakai dua kali."
		},
		{
			"id": "hd-04",
			"title": "Cek Data Rusak · Tabel Tinggi Pohon",
			"prompt": "Ada 2 kotak data yang tidak masuk akal di tabel ini. Klik keduanya!",
			"table_name": "pohon_induk",
			"rules": ["① ID Pohon wajib diisi (tidak boleh kosong)", "② Tinggi pohon (meter) tidak boleh minus (-)"],
			"cols": ["id_pohon (ID)", "jenis_pohon", "tinggi (meter)"],
			"rows": [
				["PH-01", "Meranti", "24"],
				["PH-02", "Damar", "-15"],
				["(KOSONG)", "Ulin", "30"],
				["PH-04", "Trembesi", "18"],
			],
			"bad_cells": [
				{"r": 1, "c": 2, "tag": "Angka Minus (-15)"},
				{"r": 2, "c": 0, "tag": "ID Kosong"},
			],
			"explain": "Tinggi pohon tidak mungkin bernilai negatif (-15), dan kolom ID Pohon tidak boleh kosong."
		},
		{
			"id": "hd-05",
			"title": "Cek Data Rusak · Tabel Laporan Desa",
			"prompt": "Klik 2 kotak data yang melanggar aturan tabel laporan_desa!",
			"table_name": "laporan_desa",
			"rules": ["① Nomor Tiket (ID) tidak boleh kembar", "② Tingkat Bahaya hanya angka 1 sampai 5"],
			"cols": ["no_tiket (ID)", "dusun", "bahaya (1-5)"],
			"rows": [
				["TK-01", "Dusun Hulu", "3"],
				["TK-02", "Dusun Rawa", "4"],
				["TK-02", "Dusun Hilir", "2"],
				["TK-04", "Dusun Barat", "99"],
			],
			"bad_cells": [
				{"r": 2, "c": 0, "tag": "ID Kembar (TK-02)"},
				{"r": 3, "c": 2, "tag": "Lewat Batas (99)"},
			],
			"explain": "Tiket TK-02 kembar dengan baris di atasnya, dan nilai bahaya 99 melebihi batas 1–5."
		},
		{
			"id": "hd-06",
			"title": "Cek Data Rusak · Tabel Aliran Sungai",
			"prompt": "Ketuk 2 kotak data yang salah ketik pada tabel pos_sungai!",
			"table_name": "pos_sungai",
			"rules": ["① ID Pos wajib terisi", "② Debit Air (liter/dtk) harus berupa angka"],
			"cols": ["id_pos (ID)", "nama_sungai", "debit (L/dtk)"],
			"rows": [
				["PS-01", "Sungai Biru", "120"],
				["PS-02", "Sungai Kabut", "DERAS"],
				["PS-03", "Anak Sungai", "85"],
				["(KOSONG)", "Sungai Hulu", "100"],
			],
			"bad_cells": [
				{"r": 1, "c": 2, "tag": "Bukan Angka (DERAS)"},
				{"r": 3, "c": 0, "tag": "ID Kosong"},
			],
			"explain": "Kata 'DERAS' bukan angka debit air, dan baris keempat belum memiliki ID Pos."
		},
		{
			"id": "hd-07",
			"title": "Cek Data Rusak · Tabel Karung Filter",
			"prompt": "Klik 2 kotak yang salah pada catatan gudang karung_filter!",
			"table_name": "karung_filter",
			"rules": ["① Kode Karung (ID) tidak boleh kembar", "② Berat (kg) harus angka positif (> 0)"],
			"cols": ["kd_karung (ID)", "isi_bahan", "berat (kg)"],
			"rows": [
				["KR-01", "Karbon Aktif", "25"],
				["KR-02", "Pasir Silika", "-10"],
				["KR-03", "Zeolit Alam", "20"],
				["KR-01", "Karbon Halus", "15"],
			],
			"bad_cells": [
				{"r": 1, "c": 2, "tag": "Berat Minus (-10)"},
				{"r": 3, "c": 0, "tag": "ID Kembar (KR-01)"},
			],
			"explain": "Berat karung tidak boleh minus (-10 kg), dan kode KR-01 sudah terpakai di baris pertama."
		},
		{
			"id": "hd-08",
			"title": "Cek Data Rusak · Tabel Uji Alat",
			"prompt": "Temukan 2 kotak data yang rusak pada tabel uji_alat berikut!",
			"table_name": "uji_alat",
			"rules": ["① ID Uji tidak boleh kosong", "② Selisih Angka harus diisi angka, bukan teks"],
			"cols": ["id_uji (ID)", "nama_alat", "selisih_angka"],
			"rows": [
				["UJ-01", "pH Meter", "0.2"],
				["UJ-02", "Termometer", "RUSAK"],
				["(KOSONG)", "TDS Meter", "0.1"],
				["UJ-04", "Sensor Air", "0.3"],
			],
			"bad_cells": [
				{"r": 1, "c": 2, "tag": "Bukan Angka (RUSAK)"},
				{"r": 2, "c": 0, "tag": "ID Kosong"},
			],
			"explain": "Kolom angka tidak boleh diisi teks 'RUSAK', dan setiap baris wajib memiliki ID Uji."
		},
		{
			"id": "hd-09",
			"title": "Cek Data Rusak · Tabel Sumur Warga",
			"prompt": "Klik 2 kotak data yang salah pada catatan sumur_warga!",
			"table_name": "sumur_warga",
			"rules": ["① Kode Sumur (ID) tidak boleh kembar", "② Nilai pH air hanya antara 0 sampai 14"],
			"cols": ["kd_sumur (ID)", "pemilik", "ph_air (0-14)"],
			"rows": [
				["SM-01", "Warga A", "6.9"],
				["SM-02", "Warga B", "95.0"],
				["SM-02", "Warga C", "6.6"],
				["SM-04", "Warga D", "7.1"],
			],
			"bad_cells": [
				{"r": 1, "c": 2, "tag": "Lewat Batas (95.0)"},
				{"r": 2, "c": 0, "tag": "ID Kembar (SM-02)"},
			],
			"explain": "Nilai pH maksimum adalah 14 (95.0 tidak valid), dan kode SM-02 tertulis ganda."
		},
		{
			"id": "hd-10",
			"title": "Cek Data Rusak · Tabel Kadar Limbah",
			"prompt": "Tandai 2 kotak data yang salah agar laporan kadar_limbah bersih!",
			"table_name": "kadar_limbah",
			"rules": ["① ID Catatan wajib terisi", "② Kadar (ppm) harus berupa angka, bukan huruf"],
			"cols": ["id_catatan (ID)", "area_temuan", "kadar (ppm)"],
			"rows": [
				["CT-01", "Hulu Utara", "45"],
				["(KOSONG)", "Rawa Tengah", "120"],
				["CT-03", "Hilir Timur", "80"],
				["CT-04", "Parit Selatan", "BANYAK"],
			],
			"bad_cells": [
				{"r": 1, "c": 0, "tag": "ID Kosong"},
				{"r": 3, "c": 2, "tag": "Bukan Angka (BANYAK)"},
			],
			"explain": "Baris kedua belum memiliki ID, dan kata 'BANYAK' bukan nilai angka untuk kolom kadar (ppm)."
		},
	],

	# =========================================================================
	# 4. POMPA RUSAK (10 soal) — Saringan 2 Tombol Simpel + 4 Botol Air Visual
	# =========================================================================
	"hutan-4": [
		{
			"id": "hv-01",
			"title": "Saringan Pompa · Air Asam di Hulu",
			"prompt": "Ubah 2 tombol pada pipa untuk menyaring air dari:  Lokasi = Hulu   dan   pH < 6",
			"label_1": "Lokasi",
			"opts_1": ["Hulu", "Rawa", "Hilir"],
			"label_2": "Syarat pH",
			"opts_2": ["pH < 6", "pH = 7", "pH > 7"],
			"ans_1": "Hulu",
			"ans_2": "pH < 6",
			"bottles": [
				{"id": "Botol A", "c1": "Hulu", "c2": "pH < 6", "info": "Hulu · pH 4.8"},
				{"id": "Botol B", "c1": "Hulu", "c2": "pH = 7", "info": "Hulu · pH 7.0"},
				{"id": "Botol C", "c1": "Rawa", "c2": "pH < 6", "info": "Rawa · pH 5.2"},
				{"id": "Botol D", "c1": "Hilir", "c2": "pH > 7", "info": "Hilir · pH 8.1"},
			],
			"explain": "Saringan Lokasi = Hulu dan pH < 6 hanya meloloskan Botol A (Hulu · pH 4.8)."
		},
		{
			"id": "hv-02",
			"title": "Saringan Pompa · Air Netral dari Sumur",
			"prompt": "Ubah 2 tombol pada pipa untuk menyaring air dari:  Sumber = Sumur   dan   pH = 7",
			"label_1": "Sumber",
			"opts_1": ["Sumur", "Sungai", "Rawa"],
			"label_2": "Syarat pH",
			"opts_2": ["pH < 6", "pH = 7", "pH > 7"],
			"ans_1": "Sumur",
			"ans_2": "pH = 7",
			"bottles": [
				{"id": "Botol A", "c1": "Sumur", "c2": "pH = 7", "info": "Sumur · pH 7.0"},
				{"id": "Botol B", "c1": "Sumur", "c2": "pH < 6", "info": "Sumur · pH 5.4"},
				{"id": "Botol C", "c1": "Sungai", "c2": "pH = 7", "info": "Sungai · pH 7.0"},
				{"id": "Botol D", "c1": "Rawa", "c2": "pH > 7", "info": "Rawa · pH 7.9"},
			],
			"explain": "Saringan Sumber = Sumur dan pH = 7 tepat memilih air bersih siap minum pada Botol A."
		},
		{
			"id": "hv-03",
			"title": "Saringan Pompa · Lumpur Pekat di Hilir",
			"prompt": "Atur 2 tombol saringan agar memilih air dari:  Lokasi = Hilir   dan   Keruh > 50",
			"label_1": "Lokasi",
			"opts_1": ["Hulu", "Rawa", "Hilir"],
			"label_2": "Kekeruhan",
			"opts_2": ["Keruh < 20", "Keruh 20-50", "Keruh > 50"],
			"ans_1": "Hilir",
			"ans_2": "Keruh > 50",
			"bottles": [
				{"id": "Botol A", "c1": "Hulu", "c2": "Keruh < 20", "info": "Hulu · Keruh 10"},
				{"id": "Botol B", "c1": "Hilir", "c2": "Keruh > 50", "info": "Hilir · Keruh 75"},
				{"id": "Botol C", "c1": "Hilir", "c2": "Keruh < 20", "info": "Hilir · Keruh 15"},
				{"id": "Botol D", "c1": "Rawa", "c2": "Keruh > 50", "info": "Rawa · Keruh 64"},
			],
			"explain": "Saringan Lokasi = Hilir dan Keruh > 50 tepat mengalirkan Botol B ke penyaring lumpur."
		},
		{
			"id": "hv-04",
			"title": "Saringan Pompa · Air Panas Saluran Limbah",
			"prompt": "Atur 2 tombol saringan untuk menangkap:  Saluran = Limbah   dan   Suhu > 35°C",
			"label_1": "Saluran",
			"opts_1": ["Limbah", "Hujan", "Mata Air"],
			"label_2": "Suhu Air",
			"opts_2": ["Suhu < 25°C", "Suhu 25-35°C", "Suhu > 35°C"],
			"ans_1": "Limbah",
			"ans_2": "Suhu > 35°C",
			"bottles": [
				{"id": "Botol A", "c1": "Mata Air", "c2": "Suhu < 25°C", "info": "Mata Air · 21°C"},
				{"id": "Botol B", "c1": "Limbah", "c2": "Suhu 25-35°C", "info": "Limbah · 28°C"},
				{"id": "Botol C", "c1": "Limbah", "c2": "Suhu > 35°C", "info": "Limbah · 40°C"},
				{"id": "Botol D", "c1": "Hujan", "c2": "Suhu < 25°C", "info": "Hujan · 23°C"},
			],
			"explain": "Saringan Saluran = Limbah dan Suhu > 35°C mengarahkan Botol C ke kolam pendingin."
		},
		{
			"id": "hv-05",
			"title": "Saringan Pompa · Air Rawa Basa",
			"prompt": "Atur 2 tombol saringan agar memilih:  Lokasi = Rawa   dan   pH > 7",
			"label_1": "Lokasi",
			"opts_1": ["Hulu", "Rawa", "Hilir"],
			"label_2": "Syarat pH",
			"opts_2": ["pH < 6", "pH = 7", "pH > 7"],
			"ans_1": "Rawa",
			"ans_2": "pH > 7",
			"bottles": [
				{"id": "Botol A", "c1": "Rawa", "c2": "pH < 6", "info": "Rawa · pH 5.3"},
				{"id": "Botol B", "c1": "Hulu", "c2": "pH = 7", "info": "Hulu · pH 7.0"},
				{"id": "Botol C", "c1": "Hilir", "c2": "pH > 7", "info": "Hilir · pH 8.0"},
				{"id": "Botol D", "c1": "Rawa", "c2": "pH > 7", "info": "Rawa · pH 8.2"},
			],
			"explain": "Kombinasi Lokasi = Rawa dan pH > 7 menyaring tepat Botol D."
		},
		{
			"id": "hv-06",
			"title": "Saringan Pompa · Logam Berat di Sungai",
			"prompt": "Atur 2 tombol saringan untuk memilih:  Sumber = Sungai   dan   Racun > 20 ppm",
			"label_1": "Sumber",
			"opts_1": ["Sungai", "Danau", "Sumur"],
			"label_2": "Kadar Racun",
			"opts_2": ["Racun < 5 ppm", "Racun 5-20 ppm", "Racun > 20 ppm"],
			"ans_1": "Sungai",
			"ans_2": "Racun > 20 ppm",
			"bottles": [
				{"id": "Botol A", "c1": "Sungai", "c2": "Racun > 20 ppm", "info": "Sungai · 35 ppm"},
				{"id": "Botol B", "c1": "Sungai", "c2": "Racun < 5 ppm", "info": "Sungai · 2 ppm"},
				{"id": "Botol C", "c1": "Danau", "c2": "Racun > 20 ppm", "info": "Danau · 28 ppm"},
				{"id": "Botol D", "c1": "Sumur", "c2": "Racun < 5 ppm", "info": "Sumur · 1 ppm"},
			],
			"explain": "Saringan Sumber = Sungai dan Racun > 20 ppm mengisolasi Botol A untuk dinetralkan."
		},
		{
			"id": "hv-07",
			"title": "Saringan Pompa · Cadangan Mata Air Murni",
			"prompt": "Atur 2 tombol saringan untuk memilih:  Sumber = Mata Air   dan   Racun < 5 ppm",
			"label_1": "Sumber",
			"opts_1": ["Mata Air", "Parit", "Rawa"],
			"label_2": "Kadar Racun",
			"opts_2": ["Racun < 5 ppm", "Racun 5-20 ppm", "Racun > 20 ppm"],
			"ans_1": "Mata Air",
			"ans_2": "Racun < 5 ppm",
			"bottles": [
				{"id": "Botol A", "c1": "Parit", "c2": "Racun > 20 ppm", "info": "Parit · 40 ppm"},
				{"id": "Botol B", "c1": "Mata Air", "c2": "Racun < 5 ppm", "info": "Mata Air · 1 ppm"},
				{"id": "Botol C", "c1": "Mata Air", "c2": "Racun 5-20 ppm", "info": "Mata Air · 12 ppm"},
				{"id": "Botol D", "c1": "Rawa", "c2": "Racun < 5 ppm", "info": "Rawa · 4 ppm"},
			],
			"explain": "Sumber = Mata Air dan Racun < 5 ppm memilih air paling murni pada Botol B."
		},
		{
			"id": "hv-08",
			"title": "Saringan Pompa · Kolam Kekurangan Oksigen",
			"prompt": "Atur 2 tombol saringan untuk memilih:  Area = Kolam   dan   Oksigen < 4",
			"label_1": "Area",
			"opts_1": ["Kolam", "Jeram", "Telaga"],
			"label_2": "Kadar Oksigen",
			"opts_2": ["Oksigen < 4", "Oksigen 4-7", "Oksigen > 7"],
			"ans_1": "Kolam",
			"ans_2": "Oksigen < 4",
			"bottles": [
				{"id": "Botol A", "c1": "Jeram", "c2": "Oksigen > 7", "info": "Jeram · Oksigen 8"},
				{"id": "Botol B", "c1": "Kolam", "c2": "Oksigen 4-7", "info": "Kolam · Oksigen 6"},
				{"id": "Botol C", "c1": "Kolam", "c2": "Oksigen < 4", "info": "Kolam · Oksigen 2"},
				{"id": "Botol D", "c1": "Telaga", "c2": "Oksigen < 4", "info": "Telaga · Oksigen 3"},
			],
			"explain": "Area = Kolam dan Oksigen < 4 mengalirkan Botol C ke mesin pemberi udara."
		},
		{
			"id": "hv-09",
			"title": "Saringan Pompa · Tekanan Stabil Pipa Utama",
			"prompt": "Atur 2 tombol saringan untuk memilih:  Jalur = Utama   dan   Tekanan = 3 bar",
			"label_1": "Jalur",
			"opts_1": ["Utama", "Cabang", "Buang"],
			"label_2": "Tekanan",
			"opts_2": ["Tekanan < 3 bar", "Tekanan = 3 bar", "Tekanan > 3 bar"],
			"ans_1": "Utama",
			"ans_2": "Tekanan = 3 bar",
			"bottles": [
				{"id": "Botol A", "c1": "Utama", "c2": "Tekanan < 3 bar", "info": "Utama · 1 bar"},
				{"id": "Botol B", "c1": "Cabang", "c2": "Tekanan = 3 bar", "info": "Cabang · 3 bar"},
				{"id": "Botol C", "c1": "Buang", "c2": "Tekanan > 3 bar", "info": "Buang · 5 bar"},
				{"id": "Botol D", "c1": "Utama", "c2": "Tekanan = 3 bar", "info": "Utama · 3 bar"},
			],
			"explain": "Jalur = Utama dan Tekanan = 3 bar menjaga aliran stabil pada Botol D."
		},
		{
			"id": "hv-10",
			"title": "Saringan Pompa · Air Jernih Pegunungan",
			"prompt": "Atur 2 tombol saringan untuk memilih:  Lokasi = Gunung   dan   Keruh < 20",
			"label_1": "Lokasi",
			"opts_1": ["Gunung", "Lembah", "Muara"],
			"label_2": "Kekeruhan",
			"opts_2": ["Keruh < 20", "Keruh 20-50", "Keruh > 50"],
			"ans_1": "Gunung",
			"ans_2": "Keruh < 20",
			"bottles": [
				{"id": "Botol A", "c1": "Gunung", "c2": "Keruh < 20", "info": "Gunung · Keruh 8"},
				{"id": "Botol B", "c1": "Gunung", "c2": "Keruh 20-50", "info": "Gunung · Keruh 35"},
				{"id": "Botol C", "c1": "Lembah", "c2": "Keruh < 20", "info": "Lembah · Keruh 12"},
				{"id": "Botol D", "c1": "Muara", "c2": "Keruh > 50", "info": "Muara · Keruh 70"},
			],
			"explain": "Lokasi = Gunung dan Keruh < 20 mengalirkan air pegunungan yang jernih (Botol A)."
		},
	],
}


static func pool_of(challenge_id: String) -> Array:
	return BANK.get(challenge_id, [])
