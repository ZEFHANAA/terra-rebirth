class_name Content
extends RefCounted

## Seluruh materi permainan Terra Rebirth.
## Dipisah dari logika agar mudah diperbarui tanpa menyentuh kode UI.
##
## Struktur mengikuti Bab III dokumen penelitian:
##   Map 1 Kota Unggul  : hub, tutorial, quest pengantar (tanpa materi utama)
##   Map 2 Hutan        : Basis Data
##   Map 3 Pabrik       : Sistem Operasi
##   Map 4 Candi        : Kriptografi
##   Map 5 Danau        : Internet of Things
##   Map 6 The Source   : integrasi keempat materi + post-test 20 soal
##
## Progresi: badge hanya diberikan setelah SELURUH quest pada satu map selesai,
## dan badge itulah syarat membuka map berikutnya (Tabel 2.2 & 2.5).

## Nilai batas ketuntasan post-test (Bab III 3.11).
const PASSING_SCORE := 70
## Nilai acuan rata-rata SUS (Hyzy dkk., 2022).
const SUS_REFERENCE := 68.0
## Empat materi pembelajaran beserta urutan penyajiannya.
const MATERI := ["Basis Data", "Sistem Operasi", "Kriptografi", "Internet of Things"]

## ---------------------------------------------------------------- bank soal
## Revisi dosen: soal tidak lagi statis. Setiap materi punya bank 50 soal dan
## quest wilayah menarik sebagian soal secara acak, sehingga dua pemain tidak
## menerima rangkaian soal yang sama.
const BANK_PER_MATERI := 50

## Berapa soal bank yang dijadikan quest pada tiap wilayah materi.
## Soal-soal ini ditambahkan sebagai tantangan MCQ di akhir daftar tantangan
## wilayah, dengan id stabil (mis. "hutan-b1") agar progres tetap tersimpan.
const BANK_QUIZ := {
	"hutan": {"materi": "Basis Data", "count": 5},
	"pabrik": {"materi": "Sistem Operasi", "count": 5},
	"candi": {"materi": "Kriptografi", "count": 5},
	"danau": {"materi": "Internet of Things", "count": 5},
}

## Quest puzzle per wilayah: 2 slot diambil acak dari 10 puzzle materi tersebut.
## Puzzle tidak memberi koin nyawa tambahan: sekali gagal, nyawa langsung habis.
const PUZZLE_PER_MATERI := 10
const PUZZLE_QUIZ := {
	"hutan": {"materi": "Basis Data", "count": 2},
	"pabrik": {"materi": "Sistem Operasi", "count": 2},
	"candi": {"materi": "Kriptografi", "count": 2},
	"danau": {"materi": "Internet of Things", "count": 2},
}

## Post-test tetap 20 soal, tetapi diambil acak dari bank: 5 soal per materi.
const POSTTEST_PER_MATERI := 5

## Nyawa per wilayah. Jawaban salah pertama pada sebuah quest menghabiskan satu
## nyawa; bila nyawa habis, SELURUH progres dan badge direset dan pemain kembali
## ke Kota Unggul. Uang, item, dan komponen yang sudah dibeli tetap tersimpan.
const LIVES_PER_MAP := 3

## Isi bank soal (200 soal) dipisah ke berkas sendiri agar data mudah ditinjau.
const QUESTION_BANK := preload("res://data/question_bank.gd").BANK
## Bank puzzle (40 puzzle, 10 per materi) untuk quest berjenis puzzle.
const PUZZLE_BANK := preload("res://data/puzzle_bank.gd").PUZZLES

## ---------------------------------------------------------------- alur cerita
## Penutup tiap wilayah: mengikat sebab-akibat antarwilayah dan memberi petunjuk
## ke wilayah berikutnya, supaya alur cerita tidak berhenti di badge.
const OUTRO := {
	"hutan": [
		"Arsip hutan sudah rapi. Titik paling tercemar ada di hilir, tetapi ada yang aneh: semua kejadian tercatat pada detik yang sama.",
		"Itu bukan kelalaian manusia. Ada yang membanjiri antrean proses di Pabrik Tua sampai catatan waktu sistem tidak lagi dipercaya.",
		"Bawa badge ini ke Pabrik Tua. Tanpa memahami cara kerja proses, kamu tidak akan tahu perintah mana yang menyumbat sistem.",
	],
	"pabrik": [
		"Pabrik kembali berjalan. Antrean proses normal, dan waktu sistem akurat lagi.",
		"Tetapi ada satu perintah yang tidak pernah diketik operator. Perintah itu datang sebagai pesan bersandi dari Candi Aksara.",
		"Buka Candi Aksara dan baca pesannya. Isi pesan itu menentukan ke mana kamu harus pergi berikutnya.",
	],
	"candi": [
		"Pesan terbaca: kirim data palsu dari sensor Danau setiap tengah malam.",
		"Penyusup tidak mematikan mesin. Mereka hanya membuat sistem melihat angka yang tidak pernah terjadi.",
		"Danau Kabut menunggu. Periksa sensornya, lalu telusuri siapa yang mengirim perintah itu.",
	],
	"danau": [
		"Sensor danau sudah bersih. Data yang masuk kembali sesuai kenyataan.",
		"Dari jejak perangkat, semua perintah palsu berasal dari satu titik di utara: The Source.",
		"Wilayah terakhir terbuka. Empat konsep sudah kamu pegang; sekarang hadapi sumbernya.",
	],
}

## Baris penutup satu wilayah (kosong bila wilayah tidak punya penutup).
static func outro_of(map_id: String) -> Array:
	return OUTRO.get(map_id, [])

## Materi yang dipakai untuk soal gabungan di The Source.
const MIXED_MATERI := "Campuran"

## Uang hanya diberikan untuk puzzle di Map 2 sampai Map 5 (Bab II 2.5,
## Tabel 2.4). Map 1 (hub/tutorial) dan Map 6 (post-test) tidak memberi uang.
const COINS_PER_CHALLENGE := 10
const COINS_MAPS := ["hutan", "pabrik", "candi", "danau"]

## Empat komponen perangkat pemantau air yang WAJIB DIBELI di toko Kota Unggul
## sebelum perakitan di Danau Citra (Tabel 2.4 dan 2.6; Bab III 3.6.4).
const COMPONENT_IDS := ["sensor", "papan", "mcu", "daya"]
const COMPONENT_TOTAL := 4

## Titik awal pemain per peta (dipakai world.gd dan audit_konten.gd).
const SPAWNS := {
	# Spawn di jalur selatan plaza. Posisi lama (25, 19) terlalu dekat
	# kolam air mancur dan membuat pemain terasa terjepit setelah intro.
	"kota": Vector2(30, 33),
	"hutan": Vector2(18, 18),
	"pabrik": Vector2(19, 18),
	"candi": Vector2(19, 19),
	"danau": Vector2(27, 12),
	"source": Vector2(12, 17),
}

## Barang yang dijual pedagang di Kota Unggul (Tabel 2.6 "membeli item").
## "component": true menandai komponen perangkat IoT — membelinya langsung
## mencatat komponen sebagai dimiliki (bukan barang sekali pakai).
const SHOP := {
	"sensor": {
		"name": "Sensor pH Air", "price": 35, "component": true,
		"desc": "Mengukur tingkat keasaman (pH) air.",
	},
	"papan": {
		"name": "Papan Rangkaian & Kabel Jumper", "price": 25, "component": true,
		"desc": "Menghubungkan sensor dengan mikrokontroler.",
	},
	"mcu": {
		"name": "Mikrokontroler Berkemampuan WiFi", "price": 40, "component": true,
		"desc": "Memproses data sensor, mengirim lewat WiFi (MQTT).",
	},
	"daya": {
		"name": "Sumber Daya", "price": 20, "component": true,
		"desc": "Kabel USB atau baterai untuk menyalakan perangkat.",
	},
	"lensa": {
		"name": "Lensa Analisis", "price": 20,
		"desc": "Sekali pakai. Membuka petunjuk tantangan.",
	},
}

const MAPS := [
	{
		"id": "kota", "name": "Kota Unggul", "material": "Tutorial & Hub",
		"desc": "Pusat kota untuk bersiap, berbelanja komponen, dan mempelajari aturan main sebelum menjelajah.",
		"badge": "", "badge_name": "",
		"npc_name": "Kepala Kota", "npc_role": "Kepala Kota", "npc_sprite": "kepala_kota",
		"npcs": [
			{"id": "kepala", "name": "Kepala Desa", "role": "Kepala Desa", "sprite": "kepala_kota", "x": 30, "y": 12, "action": "info",
				"story": [
					"Aku sudah tiga puluh tahun mencatat setiap sumur di kota ini.",
					"Anakku dulu yang memeriksa kualitas air; sekarang giliranmu.",
				],
				"dialog": [
					"Selamat datang di Kota Unggul. Wilayah ini adalah pusat persiapan sebelum kamu menelusuri empat wilayah materi.",
					"Di sini kamu bisa menemui Pedagang untuk membeli Lensa Analisis dan komponen perangkat, atau memeriksa Papan Pengumuman dan Buku Aturan.",
					"Gerbang menuju Hutan Pengetahuan di timur sudah terbuka. Berjalanlah ke sana kapan saja kamu siap."
				]},
			{"id": "gerbang", "name": "Penjaga Gerbang", "role": "Penjaga jalan", "sprite": "penjaga_gerbang", "x": 30, "y": 31, "action": "gate",
				"story": [
					"Gerbang ini hanya terbuka bagi yang membawa badge wilayah sebelumnya.",
					"Aku tidak bosan mengulanginya setiap hari.",
				],
				"dialog": [
					"Gerbang ini hanya terbuka bagi yang sudah menyelesaikan seluruh quest di wilayahnya. Bukan karena aku pelit, tapi karena wilayah di luar sana tidak bersahabat bagi yang belum siap.",
					"Aturannya satu: selesaikan semua quest di satu wilayah, maka badge wilayah itu kamu dapat. Badge itulah kunci gerbang berikutnya."
				]},
			{"id": "pedagang", "name": "Pedagang", "role": "Penjual item & komponen", "sprite": "pedagang", "x": 18, "y": 18, "action": "shop",
				"story": [
					"Barangku datang dari Danau, tetapi sejak sensor di sana rusak, kiriman berhenti.",
					"Kalau butuh komponen, beli dulu di sini.",
				],
				"dialog": [
					"Uang? Aku terima. Uang itu bukan badge, jadi ia tidak membuka gerbang apa pun — hanya bisa ditukar barang di sini.",
					"Aku juga menyimpan komponen perangkat pemantau air: sensor pH, papan rangkaian dan kabel jumper, mikrokontroler ber-WiFi, serta sumber daya. Tanpa keempatnya, perakitan di Danau Citra tidak akan jalan.",
					"Lensa Analisis paling laris. Sekali pakai, tapi cukup untuk membuka petunjuk saat kamu benar-benar buntu."
				]},
			{"id": "peneliti", "name": "Peneliti Lingkungan", "role": "Peneliti", "sprite": "peneliti_lingkungan", "x": 40, "y": 21, "action": "info",
				"story": [
					"Aku mengukur pH air kota setiap pagi; angkanya terus turun.",
					"Kota butuh orang yang paham data, bukan cuma berani.",
				],
				"dialog": [
					"Aku mencatat kerusakan lingkungan di enam wilayah. Polanya selalu sama: data kacau, mesin berhenti, pesan tak terbaca, lalu alat pemantau mati.",
					"Karena itu perjalananmu disusun berurutan: Basis Data di Hutan, Sistem Operasi di Pabrik, Kriptografi di Candi, lalu IoT di Danau. Yang terakhir adalah sumbernya.",
					"Jangan lompat urutan. Konsep di wilayah awal dipakai lagi di wilayah akhir."
				]},
			{"id": "penjaga_keamanan_1", "name": "Penjaga Keamanan 1", "role": "Patroli Kota", "sprite": "penjaga_keamanan_1", "x": 18, "y": 11, "action": "info",
				"patrol": [[18, 11], [22, 11], [22, 13], [18, 13]], "patrol_speed": 38,
				"story": ["Halo. Kabar baik, kota cukup tenang hari ini.", "Aku sedang berkeliling memastikan jalan dan rumah warga aman."],
				"dialog": [
					"Kalau kamu melihat orang mencurigakan atau menemukan jejak penjahat, segera laporkan kepadaku.",
					"Sejauh ini belum ada penjahat yang terlihat. Tapi aku tetap patroli, siapa tahu ada sesuatu di sudut kota.",
					"Kadang aku juga lupa sudah melewati jalan ini berapa kali. Yang penting warga merasa aman."
				]},
			{"id": "penjaga_keamanan_2", "name": "Penjaga Keamanan 2", "role": "Patroli Kota", "sprite": "penjaga_keamanan_2", "x": 38, "y": 11, "action": "info",
				"patrol": [[38, 11], [43, 11], [43, 13], [38, 13]], "patrol_speed": 34,
				"story": ["Salam. Aku baik-baik saja, masih kuat berjaga.", "Lagi memeriksa keadaan sekitar. Ada yang bisa kubantu?"],
				"dialog": [
					"Kalau bertanya sedang apa, ya patroli seperti biasa. Belum ada kejadian yang perlu ditangani.",
					"Penjahat? Belum ada laporan hari ini. Semoga tetap begitu, tapi mataku tetap terbuka.",
					"Kalau kamu melihat sesuatu yang aneh, beri tahu penjaga terdekat. Kami biasanya tidak jauh—sedang berkeliling saja."
				]},
		],
		"req_badge": "", "req_clear": "",
		"intro": [
			"Selamat datang di Kota Unggul, pengembara. Dulu kota ini makmur, sampai catatan data, mesin, sandi, dan perangkat pemantau kami rusak satu per satu.",
			"Kami butuh seseorang yang memahami cara kerja keempatnya. Bukan sekadar menghafal, tetapi mampu memakainya saat keadaan mendesak.",
			"Aturannya sederhana: selesaikan seluruh quest di satu wilayah, dan kamu memperoleh badge wilayah itu. Badge itulah yang membuka jalan berikutnya. Satu quest saja belum cukup."
		],
		"objects": [
			{"id": "kota-papan", "label": "Papan Pengumuman", "x": 33, "y": 16, "icon": "sign",
				"text": [
					"Papan Pengumuman Kota: setiap wilayah materi menjaga satu badge sebagai kunci akses menuju wilayah berikutnya.",
					"Gerbang menuju Hutan Pengetahuan di timur sudah terbuka tanpa syarat. Persiapkan dirimu di toko sebelum berangkat."
				]},
			{"id": "kota-buku", "label": "Buku Aturan", "x": 44, "y": 20, "icon": "sign",
				"text": [
					"Peraturan Wilayah: bicaralah dengan NPC pengajar untuk mempelajari materi, lalu periksa objek bertanda ? untuk memulai tantangan.",
					"Setiap wilayah memberi 3 nyawa. Jika nyawa habis, progres tantangan dan badge direset dan kamu kembali ke Kota Unggul, sementara uang serta barang tetap tersimpan."
				]},
		],
		"challenges": []
	},
	{
		"id": "hutan", "name": "Hutan Pengetahuan", "material": "Basis Data",
		"desc": "Catatan sumber air rusak dan lokasi pencemaran hilang. Susun ulang data untuk menemukannya.",
		"badge": "nature", "badge_name": "Nature Data Crystal",
		"npc_name": "Peneliti Hutan", "npc_role": "Ahli data lingkungan", "npc_sprite": "peneliti",
		"npcs": [
			{"id": "peneliti", "name": "Peneliti Hutan", "role": "Pengajar Basis Data", "sprite": "characters_idle/02_ranger_hutan", "x": 18, "y": 6, "action": "materi",
				"story": [
					"Aku menanam pohon di hulu sejak sebelum pabrik berdiri.",
					"Sekarang aku mencatat setiap perubahan air, bukan menebang.",
				]},
			{"id": "arsip", "name": "Asisten Arsip", "role": "Penyusun tabel", "sprite": "characters_idle/11_pustakawan", "x": 14, "y": 13, "action": "info",
				"story": [
					"Aku menyalin ulang tabel sumber air setiap pagi.",
					"Salah satu kolom yang keliru bisa membuat seluruh laporan salah.",
				],
				"challenge": "hutan-p1",
				"dialog": [
					"Aku menyalin ulang tabel sumber air setiap pagi. Kolom id_sumber tidak pernah kembar, sedangkan nama dan pH bisa berulang.",
					"Kalau kamu mau tahu di mana kunci relasi diletakkan, tanyakan pada Peneliti Hutan. Dia yang mengajari materi ini."
				]},
			{"id": "petani", "name": "Petani Hulu", "role": "Saksi pencemaran", "sprite": "characters_idle/04_petani", "x": 42, "y": 22, "action": "info",
				"story": [
					"Sawahku bergantung pada air hulu, dan air itu berubah warna.",
					"Aku tidak bisa membaca data, jadi kuserahkan catatanku padamu.",
				],
				"dialog": [
					"Air di hulu berubah warna sejak pabrik berdiri. Aku mencatatnya, tetapi catatanku terpisah dari data lokasi.",
					"Papan data dan buku registri di sekitar hutan masih menyimpan keterangan. Mulai quest dari benda itu, bukan dari orang."
				]},
		],
		"req_badge": "", "req_clear": "kota",
		"intro": [
			"Kamu datang tepat waktu. Arsip hutan ini kacau: tabel sumber air terpisah dari tabel lokasi, dan tidak ada yang tahu titik mana yang paling tercemar.",
			"Aku butuh seseorang yang bisa membaca relasi antartabel dan menyusun query. Tanpa itu, kami hanya menebak-nebak."
		],
		"objects": [
			{"id": "hutan-cari-1", "label": "Papan Data", "x": 12, "y": 7, "challenge": "hutan-1",
				"text": [
					"Papan ini mencatat sumber air, tetapi kolom lokasinya kosong. Tidak ada yang tahu baris mana milik titik mana.",
					"Untuk memperbaikinya, kamu harus tahu kolom mana yang bisa menjadi primary key dan kolom mana yang menghubungkan kedua tabel."
				]},
			{"id": "hutan-cari-2", "label": "Buku Registri", "x": 36, "y": 9, "challenge": "hutan-2",
				"text": [
					"Registri ini mencatat daftar lokasi. Satu lokasi bisa memiliki banyak sumber air, tetapi satu sumber air hanya berada di satu lokasi.",
					"Kalau kamu bisa menentukan di tabel mana kunci penghubungnya diletakkan, relasinya bisa dipulihkan."
				]},
			{"id": "hutan-cari-3", "label": "Catatan Lapangan", "x": 34, "y": 21, "challenge": "hutan-3",
				"text": [
					"Catatan ini menyebut dua tabel yang terpisah: sumber air dan lokasi. Tidak ada query yang bisa menggabungkannya.",
					"Kalau kamu bisa menulis query yang menghubungkan keduanya, daftar titik tercemar bisa disusun ulang."
				]},
			{"id": "hutan-terminal", "label": "Terminal Soal", "bank": true, "x": 28, "y": 27, "icon": "sign",
				"text": [
					"Terminal ini menampilkan soal acak dari bank soal Basis Data.",
					"Setiap jawaban benar membuka soal baru sampai kuota ujian terpenuhi."
				]},
			{"id": "hutan-pompa", "label": "Pompa Rusak", "puzzle": true, "x": 46, "y": 14, "icon": "sign",
				"text": [
					"Pompa penyaring air berhenti sejak banjir terakhir.",
					"Susun langkah perbaikannya dengan benar; salah urutan, pompa jebol.",
				]},
		],
		"challenges": [
			{
				"id": "hutan-1", "title": "Kunci Tabel", "type": "build",
				"prompt": "Pada tabel sumber_air, kolom mana yang menjadi primary key?",
				"lesson": {"text": "Primary key mengenali satu baris secara unik. Foreign key menghubungkan baris itu ke tabel lain.", "prompt": "Simulasi: pilih kolom yang paling tepat dijadikan primary key.", "options": ["id_sumber", "nama", "ph"], "answer": 0, "success": "Kunci unik ditemukan. Sekarang susun peran kolom tabel.", "wrong": "Nama dan pH dapat berulang. Cari kolom identitas yang unik."},
				"table": {
					"head": ["id_sumber", "nama", "ph", "id_lokasi"],
					"rows": [
						["SA-01", "Mata Air Tujuh", "4.8", "L-03"],
						["SA-02", "Sungai Biru", "5.9", "L-01"],
						["SA-03", "Sumur Tua", "6.3", "L-02"]
					]
				},
				"tables": "Pilih peran kolom pada tabel sumber_air.",
				"parts": [
					{"pre": "PRIMARY KEY", "answer": "id_sumber", "options": ["id_sumber", "nama", "ph"]},
					{"pre": "FOREIGN KEY", "answer": "id_lokasi", "options": ["id_lokasi", "nama", "ph"]}
				],
				"explain": "id_sumber bersifat unik dan tidak boleh kosong, sehingga dapat menjadi primary key. Kolom id_lokasi adalah foreign key yang merujuk ke tabel lokasi, sedangkan nama dan pH bisa berubah atau berulang."
			},
			{
				"id": "hutan-2", "title": "Relasi Satu ke Banyak", "type": "relation",
				"prompt": "Hubungkan foreign key sumber_air.id_lokasi ke primary key lokasi.id_lokasi.",
				"lesson": {"text": "Pada relasi satu ke banyak, tabel di sisi banyak menyimpan foreign key.", "prompt": "Simulasi: ikuti alur pemulihan relasi.", "options": ["Lokasi -> sumber_air -> id_lokasi", "Sumber_air -> lokasi -> id_sumber", "Nama lokasi ditulis ulang tanpa kunci"], "answer": 0, "success": "Relasi berhasil dipulihkan. Susun langkahnya dalam misi.", "wrong": "Satu lokasi dapat dirujuk banyak sumber air, jadi kunci berada di sisi sumber_air."},
				"data": {
					"prompt": "Satu lokasi dapat memiliki banyak sumber air. Hubungkan kunci relasinya.",
					"tables": [
						{"name": "lokasi", "cols": [{"n": "id_lokasi", "pk": true}, {"n": "nama_lokasi"}], "rows": [["L-01", "Hutan Utara"], ["L-02", "Rawa"], ["L-03", "Mata Air"]]},
						{"name": "sumber_air", "cols": [{"n": "id_sumber", "pk": true}, {"n": "nama"}, {"n": "id_lokasi", "fk": true}], "rows": [["SA-01", "Mata Air Tujuh", "L-03"], ["SA-02", "Sungai Biru", "L-01"], ["SA-03", "Sumur Tua", "L-02"]]}
					],
					"links": [{"a": "sumber_air.id_lokasi", "b": "lokasi.id_lokasi", "card": "N:1"}]
				},
				"explain": "Pada relasi satu ke banyak, foreign key diletakkan di sisi 'banyak', yaitu tabel sumber_air. Dengan begitu satu baris lokasi dapat dirujuk oleh banyak baris sumber air tanpa mengulang data lokasi."
			},
			{
				"id": "hutan-3", "title": "Menyusun Query", "type": "build", "final": true,
				"prompt": "Lengkapi query SQL untuk menampilkan nama sumber air dan nama lokasinya. Pilih sumber_air dengan ph < 6.5, lalu urutkan ph dari terkecil ke terbesar.",
				"lesson": {"text": "Klausa query ditulis dengan urutan SELECT, FROM, JOIN, WHERE, ORDER BY.", "prompt": "Pilih urutan klausa SQL yang benar.", "options": ["SELECT -> FROM -> JOIN -> WHERE -> ORDER BY", "FROM -> SELECT -> WHERE -> JOIN -> ORDER BY", "SELECT -> WHERE -> ORDER BY -> FROM -> JOIN"], "answer": 0, "success": "Urutan klausa SQL benar. Sekarang lengkapi query.", "wrong": "Dalam sintaks SQL, SELECT ditulis sebelum FROM, JOIN, WHERE, dan ORDER BY."},
				"tables": "sumber_air (id_sumber, nama, ph, id_lokasi)  ·  lokasi (id_lokasi, nama_lokasi)",
				"parts": [
					{"pre": "SELECT", "answer": "s.nama, l.nama_lokasi", "options": ["s.nama, l.nama_lokasi", "s.nama, s.ph", "l.nama_lokasi, l.id_lokasi"]},
					{"pre": "FROM", "answer": "sumber_air s", "options": ["sumber_air s", "lokasi s", "sumber_air l"]},
					{"pre": "JOIN", "answer": "lokasi l ON s.id_lokasi = l.id_lokasi", "options": ["lokasi l ON s.id_lokasi = l.id_lokasi", "lokasi l", "sumber_air l ON l.id_sumber = s.id_lokasi"]},
					{"pre": "WHERE", "answer": "s.ph < 6.5", "options": ["s.ph < 6.5", "l.ph < 6.5", "s.ph > 6.5"]},
					{"pre": "ORDER BY", "answer": "s.ph ASC", "options": ["s.ph ASC", "s.nama ASC", "s.ph DESC"]}
				],
				"explain": "Query lengkap: SELECT s.nama, l.nama_lokasi FROM sumber_air s JOIN lokasi l ON s.id_lokasi = l.id_lokasi WHERE s.ph < 6.5 ORDER BY s.ph ASC;  — JOIN menghubungkan kedua tabel melalui kolom relasi, WHERE menyaring baris, dan ORDER BY mengurutkan hasil."
			},
		]
	},
	{
		"id": "pabrik", "name": "Pabrik Limbah", "material": "Sistem Operasi",
		"desc": "Mesin pengolahan berhenti. Atur proses dan sumber daya agar pabrik kembali bekerja.",
		"badge": "core", "badge_name": "Core Fragment",
		"npc_name": "Teknisi Mesin", "npc_role": "Operator pabrik", "npc_sprite": "teknisi",
		"npcs": [
			{"id": "teknisi", "name": "Teknisi Mesin", "role": "Pengajar Sistem Operasi", "sprite": "characters_idle/09_tukang_kayu", "x": 17, "y": 8, "action": "materi",
				"story": [
					"Aku merawat mesin sejak pabrik masih berjalan normal.",
					"Sejak antrean proses macet, aku tidur di lantai ini.",
				]},
			{"id": "operator", "name": "Operator Lini", "role": "Pengatur antrean proses", "sprite": "characters_idle/01_penjaga_keamanan", "x": 9, "y": 12, "action": "info",
				"story": [
					"Aku menekan tombol yang sama setiap shift, tetapi hasilnya berbeda.",
					"Ada yang mengubah jadwal proses tanpa memberitahuku.",
				],
				"challenge": "pabrik-p1",
				"dialog": [
					"Antrean proses di lini ini macet sejak pagi. Proses yang selesai I/O tidak kembali ke running, tetapi menunggu di ready.",
					"Materinya diajarkan Teknisi Mesin. Kalau kamu sudah paham, periksa panel dan mesin di lantai pabrik untuk memulai quest."
				]},
			{"id": "mandor", "name": "Mandor Pabrik", "role": "Pengawas lantai", "sprite": "characters_idle/03_pedagang", "x": 29, "y": 15, "action": "info",
				"story": [
					"Aku mencatat setiap mesin yang berhenti, satu per satu.",
					"Laporan itu tidak berguna kalau tidak ada yang membaca.",
				],
				"dialog": [
					"Setiap mesin di sini punya panel sendiri. Panel itu yang mencatat masalah, bukan mulut pekerja.",
					"Jadi jangan menungguku membuka misi. Dekati panel atau mesin yang bertanda tanya."
				]},
		],
		"req_badge": "nature", "req_clear": "",
		"intro": [
			"Mesinnya tidak rusak. Masalahnya penjadwalan: proses saling menunggu sumber daya yang dipegang proses lain, lalu semuanya berhenti.",
			"Kalau kamu bisa membaca keadaan proses dan mengatur urutannya, mesin ini bisa hidup lagi dalam hitungan menit."
		],
		"objects": [
			{"id": "pabrik-panel", "label": "Panel Proses", "x": 10, "y": 6, "challenge": "pabrik-1", "icon": "sign",
				"text": [
					"Panel menampilkan daftar proses beserta keadaannya. Satu proses berhenti tepat setelah operasi I/O selesai.",
					"Untuk memulihkannya, kamu harus tahu ke keadaan apa proses itu kembali."
				]},
			{"id": "pabrik-kendali", "label": "Ruang Kendali", "x": 24, "y": 9, "challenge": "pabrik-2", "icon": "sign",
				"text": [
					"Ruang ini mengatur proses mana yang boleh memakai CPU. Dispatcher hanya memilih dari antrean yang siap.",
					"Susun urutan langkah agar sebuah proses baru dapat berjalan pertama kali."
				]},
			{"id": "pabrik-mesin", "label": "Mesin Utama", "x": 14, "y": 15, "challenge": "pabrik-3", "icon": "sign",
				"text": [
					"Mesin berhenti karena dua proses saling menunggu sumber daya yang dipegang proses lain.",
					"Cari cara mencegah kondisi itu terjadi lagi."
				]},
			{"id": "pabrik-jadwal", "label": "Jadwal Lini", "x": 30, "y": 13, "challenge": "pabrik-4", "icon": "sign",
				"text": [
					"Jadwal lini menunjukkan proses mana yang harus dilayani lebih dulu agar tidak ada yang menunggu terlalu lama.",
					"Bandingkan algoritma penjadwalan yang tersedia dan pilih yang paling tepat untuk beban kerja ini."
				]},
			{"id": "pabrik-terminal", "label": "Terminal Soal", "bank": true, "x": 21, "y": 17, "icon": "sign",
				"text": [
					"Terminal ini menampilkan soal acak dari bank soal Sistem Operasi.",
					"Setiap soal yang berhasil dijawab akan diganti soal baru sampai kuota ujian terpenuhi."
				]},
			{"id": "pabrik-katup", "label": "Katup Macet", "puzzle": true, "x": 21, "y": 19, "icon": "sign",
				"text": [
					"Katup uap macet di posisi terbuka.",
					"Urutan penutupan yang salah akan merusak pipa dan menghabiskan nyawamu.",
				]},
		],
		"challenges": [
			{
				"id": "pabrik-1", "title": "Keadaan Proses", "type": "order",
				"prompt": "Ke keadaan apa proses berpindah setelah operasi I/O selesai?",
				"lesson": {"text": "Proses yang selesai I/O kembali menunggu giliran CPU, bukan langsung berjalan.", "prompt": "Simulasi: pilih lintasan proses yang benar.", "options": ["Waiting -> Ready -> Running", "Waiting -> Terminated", "Running -> Waiting -> New"], "answer": 0, "success": "Lintasan proses benar. Susun simulasi keadaan proses.", "wrong": "Setelah I/O selesai, proses masuk Ready dan menunggu dispatcher."},
				"items": ["Proses selesai operasi I/O", "Proses kembali ke antrean ready", "Dispatcher memilih proses", "Proses masuk ke keadaan running"],
				"explain": "Setelah I/O selesai, proses tidak langsung berjalan. Proses kembali ke antrean Ready dan menunggu dipilih kembali oleh penjadwal (dispatcher) untuk masuk ke keadaan Running."
			},
			{
				"id": "pabrik-2", "title": "Urutan Penjadwalan", "type": "order",
				"prompt": "Urutkan keadaan dan langkah yang dilalui proses baru hingga mulai berjalan di CPU.",
				"lesson": {"text": "Dispatcher hanya dapat memilih proses yang berada di antrean ready.", "prompt": "Simulasi: apa yang harus terjadi sebelum CPU menjalankan proses?", "options": ["New -> Ready -> Dispatcher -> Running", "New -> Running -> Ready", "Waiting -> New -> Running"], "answer": 0, "success": "Jalur menuju CPU dipahami. Sekarang susun urutan lengkapnya.", "wrong": "Proses harus berada di ready sebelum dispatcher memilihnya."},
				"items": [
					"Proses baru dibuat dan masuk ke antrean ready",
					"Dispatcher memilih proses dari antrean ready",
					"Proses berjalan pada CPU (running)",
					"Proses meminta I/O lalu berpindah ke waiting",
					"I/O selesai dan proses kembali ke ready"
				],
				"explain": "Alur keadaan proses: New → Ready → Running → Waiting → Ready. Dispatcher hanya memilih proses yang berada di antrean ready, dan proses yang menunggu I/O tidak dapat dijalankan sampai I/O-nya selesai."
			},
			{
				"id": "pabrik-3", "title": "Memilih Penjadwalan", "type": "scheduler",
				"prompt": "Empat proses tiba bersamaan. Susun jadwal SJF dari burst time terkecil ke terbesar.",
				"table": {
					"head": ["Proses", "Burst time"],
					"rows": [["P1", "8"], ["P2", "4"], ["P3", "2"], ["P4", "6"]]
				},
				"lesson": {"text": "SJF memilih burst time paling pendek. Ini sering menurunkan rata-rata waktu tunggu, tetapi proses panjang bisa menunggu lebih lama.", "prompt": "Simulasi: susun proses dengan strategi SJF.", "options": ["P3 -> P2 -> P4 -> P1", "P1 -> P2 -> P3 -> P4", "P4 -> P3 -> P2 -> P1"], "answer": 0, "success": "Strategi SJF dipahami. Hitung dan susun jadwal proses.", "wrong": "SJF berarti shortest job first, mulai dari burst time terkecil."},
				"data": {"title": "Penjadwal SJF", "goal": "Susun proses dari burst time terpendek agar rata-rata waktu tunggu minimum.", "procs": [{"n": "P1", "burst": 8}, {"n": "P2", "burst": 4}, {"n": "P3", "burst": 2}, {"n": "P4", "burst": 6}], "order": ["P3", "P2", "P4", "P1"], "shuffle": true},
				"explain": "FCFS (P1,P2,P3,P4): tunggu = 0+8+12+14 = 34, rata-rata 8,5. SJF (P3,P2,P4,P1): tunggu = 0+2+6+12 = 20, rata-rata 5,0. SJF memilih burst time terkecil lebih dulu sehingga rata-rata waktu tunggu lebih kecil."
			},
			{
				"id": "pabrik-4", "title": "Sumber Daya Bersama", "type": "order", "final": true,
				"prompt": "Apa tujuan mutual exclusion saat beberapa proses menggunakan printer yang sama?",
				"lesson": {"text": "Critical section harus dilindungi agar dua proses tidak menulis ke printer pada waktu yang sama.", "prompt": "Simulasi: susun prosedur aman memakai printer.", "options": ["Lock -> satu proses mencetak -> unlock -> proses berikutnya", "Dua proses mencetak bersamaan", "Hapus printer dari sistem"], "answer": 0, "success": "Mutual exclusion aktif. Selesaikan prosedur perlindungan resource.", "wrong": "Resource bersama perlu dikunci, dipakai satu proses, lalu dilepas."},
				"items": ["Proses meminta lock printer", "Sistem memberi lock kepada satu proses", "Proses mencetak di critical section", "Proses melepas lock printer"],
				"explain": "Mutual exclusion menjamin bahwa pada satu waktu hanya satu proses berada di critical section yang memakai sumber daya bersama. Tanpa itu, hasil kedua proses dapat bercampur (race condition) dan keluaran menjadi rusak."
			},
		]
	},
	{
		"id": "candi", "name": "Candi Kuno", "material": "Kriptografi",
		"desc": "Prasasti menyimpan pesan terenkripsi tentang penyebab kerusakan lingkungan.",
		"badge": "cipher", "badge_name": "Cipher Key",
		"npc_name": "Penjaga Arsip", "npc_role": "Penjaga prasasti", "npc_sprite": "penjaga",
		"npcs": [
			{"id": "arsip", "name": "Penjaga Arsip", "role": "Pengajar Kriptografi", "sprite": "characters_idle/11_pustakawan", "x": 35, "y": 5, "action": "materi",
				"story": [
					"Aku menjaga prasasti ini sejak masih utuh.",
					"Setiap huruf yang hilang membuat satu kisah ikut hilang.",
				]},
			{"id": "juru_sandi", "name": "Juru Sandi", "role": "Pembaca cipher", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 4, "y": 13, "action": "info",
				"story": [
					"Aku membaca pesan lama untuk orang yang belum lahir.",
					"Sandi ini bukan hiasan; ini peringatan.",
				],
				"challenge": "candi-p1",
				"dialog": [
					"Aku membuka prasasti ini dengan pergeseran huruf. Caesar menggeser tiap huruf dengan jumlah yang sama, Vigenere memakai kunci berulang.",
					"Teorinya diajarkan Penjaga Arsip. Praktiknya ada di prasasti dan meja sandi sekitar candi."
				]},
			{"id": "pemulung", "name": "Pemulung Misterius", "role": "Saksi kejadian", "sprite": "characters_idle/05_nenek_warga", "x": 34, "y": 20, "action": "info",
				"story": [
					"Aku mencari sisa logam di sekitar candi untuk dijual.",
					"Suatu malam aku melihat cahaya di sumur pesan.",
				],
				"dialog": [
					"Semua kejadian di candi ini tercatat pada detik yang sama. Aneh, bukan?",
					"Aku hanya pemulung. Yang tahu arti catatan itu penjaga arsip. Kalau butuh quest, cari prasasti atau meja yang bertanda tanya."
				]},
		],
		"req_badge": "core", "req_clear": "",
		"intro": [
			"Prasasti ini ditulis oleh leluhur kami. Isinya tidak boleh dibaca sembarang orang, jadi mereka menguncinya dengan sandi.",
			"Aku hanya bisa memberi petunjuk, bukan jawabannya. Kamu harus mengenali polanya sendiri."
		],
		"objects": [
			{"id": "candi-prasasti", "label": "Prasasti Tua", "x": 4, "y": 8, "challenge": "candi-1", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [32, 0, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Prasasti ini ditulis dengan pergeseran huruf. Setiap huruf digeser dengan jumlah yang sama.",
					"Baca pesannya, lalu tentukan pergeseran yang dipakai."
				]},
			{"id": "candi-meja", "label": "Meja Sandi", "x": 35, "y": 8, "challenge": "candi-2", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [96, 64, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Di meja ini tersisa kunci sandi berulang dan potongan pesan yang sudah dienkripsi.",
					"Cocokkan kunci dengan pesan untuk membuka isinya."
				]},
			{"id": "candi-relief", "label": "Relief Sandi", "x": 4, "y": 19, "challenge": "candi-3", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [32, 96, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Relief menggambarkan pesan yang harus disandikan ulang agar tidak bisa dibaca pencuri.",
					"Pilih metode yang sesuai dengan kebutuhan kerahasiaan di relief itu."
				]},
			{"id": "candi-gapura", "label": "Gapura Terkunci", "x": 35, "y": 14, "challenge": "candi-4", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [64, 32, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Gapura ini hanya terbuka bila checksum pesan cocok dengan yang tercatat.",
					"Hitung nilai hash sederhana dari pesan yang tertera."
				]},
			{"id": "candi-sumur", "label": "Sumur Pesan", "x": 27, "y": 20, "challenge": "candi-5", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [160, 0, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Sumur ini menyimpan pesan terakhir penjaga candi. Sebagian hurufnya hilang.",
					"Pulihkan pesan itu dengan aturan sandi yang sudah kamu pelajari."
				]},
			{"id": "candi-terminal", "label": "Terminal Soal", "bank": true, "x": 16, "y": 20, "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [32, 32, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Terminal batu ini menampilkan soal acak dari bank soal Kriptografi.",
					"Jawab dengan benar untuk membuka soal berikutnya sampai kuota ujian terpenuhi."
				]},
			{"id": "candi-lonceng", "label": "Lonceng Retak", "puzzle": true, "x": 12, "y": 20, "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [64, 0, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Lonceng penanda waktu retak dan nadanya tidak lagi sama.",
					"Susun langkah perbaikannya; salah langkah, lonceng pecah.",
				]},
		],
		"challenges": [
			{
				"id": "candi-1", "title": "Mengenali Sandi", "type": "cipher",
				"prompt": "Setiap huruf pada teks UHELUWK bergeser tiga posisi dari huruf aslinya. Metode enkripsi apa yang digunakan?",
				"lesson": {"text": "Sandi Caesar menggeser setiap huruf dengan jumlah langkah yang sama.", "prompt": "Simulasi: atur pergeseran agar A berubah menjadi D.", "options": ["Geser 3 ke depan", "Geser 3 ke belakang", "Gunakan hash"], "answer": 0, "success": "Pola Caesar dikenali. Putar cakram untuk membaca pesan.", "wrong": "Caesar memakai pergeseran tetap pada setiap huruf."},
				"ciphertext": "UHELUWK", "answer": "REBIRTH", "answer_shift": 3,
				"explain": "Caesar cipher menggeser setiap huruf dengan jumlah tetap, sehingga polanya masih terlihat. SHA-256 adalah fungsi hash satu arah (tidak dapat dikembalikan), RSA memakai kunci publik-privat, dan MQTT adalah protokol komunikasi IoT, bukan sandi."
			},
			{
				"id": "candi-2", "title": "Memutar Cakram", "type": "wheel",
				"prompt": "Dekripsi teks sandi pada prasasti dengan memutar cakram ke arah yang benar.",
				"lesson": {"text": "Untuk membalik sandi yang digeser ke depan, putar cakram ke arah sebaliknya.", "prompt": "Simulasi: ciphertext U berubah menjadi R dengan cara apa?", "options": ["Geser 3 ke belakang", "Geser 3 ke depan", "Urutkan alfabet acak"], "answer": 0, "success": "Arah pembalikan benar. Pecahkan ciphertext prasasti.", "wrong": "U harus mundur tiga langkah menjadi R."},
				"data": {"title": "Gembok Candi", "cipher": "UHELUWK", "answer": "REBIRTH", "hint": "Putar cakram ke belakang hingga terbaca REBIRTH.", "start_key": 0}, "answer_shift": 3,
				"explain": "Dengan pergeseran 3 ke belakang, U→R, H→E, E→B, L→I, U→R, W→T, K→H, sehingga terbaca REBIRTH."
			},
			{
				"id": "candi-3", "title": "Analisis Frekuensi", "type": "order",
				"prompt": "Dalam teks sandi, huruf H paling sering muncul. Jika huruf E paling sering muncul dalam bahasa Indonesia, berapa pergeseran Caesar yang mungkin digunakan?",
				"lesson": {"text": "Frekuensi huruf membantu memperkirakan substitusi pada pesan panjang.", "prompt": "Simulasi: susun langkah analisis frekuensi.", "options": ["Cari huruf paling sering -> bandingkan dengan E -> uji pergeseran", "Dekripsi tanpa mengamati pola", "Hash seluruh pesan"], "answer": 0, "success": "Metode analisis dipahami. Susun proses pemeriksaan ciphertext.", "wrong": "Amati pola kemunculan huruf sebelum mencoba pergeseran."},
				"items": ["Hitung frekuensi setiap huruf", "Cari huruf ciphertext yang paling sering", "Bandingkan dengan huruf E", "Uji pergeseran pada beberapa kata"],
				"explain": "Jika H mewakili E, maka setiap huruf telah digeser 3 ke depan (E→F→G→H). Analisis frekuensi memanfaatkan kenyataan bahwa pola kemunculan huruf pada teks asli masih terbawa ke ciphertext."
			},
			{
				"id": "candi-4", "title": "Memilih Metode", "type": "build",
				"prompt": "Metode apa yang tepat untuk menyimpan kata sandi dan mengenkripsi pesan agar hanya penerima yang memiliki kunci privat dapat membukanya?",
				"lesson": {"text": "Hash cocok untuk verifikasi kata sandi. Enkripsi kunci publik cocok untuk pesan yang perlu dibuka penerima.", "prompt": "Simulasi: pasangkan kebutuhan dengan metode.", "options": ["Kata sandi -> hash; pesan -> RSA", "Kata sandi -> Caesar; pesan -> hash", "Keduanya -> Caesar"], "answer": 0, "success": "Metode kriptografi dipilih. Bangun rantai keamanan arsip.", "wrong": "Kata sandi tidak perlu dikembalikan, sedangkan pesan rahasia perlu dienkripsi untuk penerima."},
				"parts": [
					{"pre": "PASSWORD", "answer": "SHA-256", "options": ["SHA-256", "Caesar", "MQTT"]},
					{"pre": "MESSAGE", "answer": "RSA public key", "options": ["RSA public key", "SHA-256", "Caesar"]}
				],
				"explain": "Hash satu arah digunakan untuk verifikasi kata sandi, sedangkan RSA dengan kunci publik digunakan untuk mengenkripsi pesan bagi penerima yang memiliki kunci privat."
			},
			{
				"id": "candi-5", "title": "Jejak Hash", "type": "cipher", "final": true,
				"prompt": "Bandingkan nilai hash arsip untuk menentukan apakah isi pesan berubah.",
				"lesson": {"text": "Hash yang berubah berarti isi data juga berubah, meskipun nama filenya sama.", "prompt": "Simulasi: kapan arsip harus ditolak?", "options": ["Hash baru berbeda dari hash referensi", "Nama file masih sama", "Ukuran layar berubah"], "answer": 0, "success": "Integritas data dipahami. Verifikasi jejak hash arsip.", "wrong": "Bandingkan nilai hash, bukan hanya nama file."},
				"ciphertext": "ARSIP", "answer": "ARSIP", "answer_shift": 0,
				"explain": "Hash dipakai untuk memeriksa integritas. Perbedaan hash menandakan isi arsip berubah dan harus diperiksa sebelum dipercaya."
			}
		]
	},
	{
		"id": "danau", "name": "Danau Citra", "material": "Internet of Things",
		"desc": "Danau tercemar dan perlu sistem pemantauan kualitas air dari sensor hingga dasbor.",
		"badge": "aqua", "badge_name": "Aqua Signal Core",
		"npc_name": "Inventor", "npc_role": "Perakit perangkat", "npc_sprite": "inventor",
		"npcs": [
			{"id": "inventor", "name": "Inventor", "role": "Pengajar Internet of Things", "sprite": "characters_idle/09_tukang_kayu", "x": 27, "y": 8, "action": "materi",
				"story": [
					"Aku merakit alat pengukur air dari barang bekas.",
					"Alatku sempat bekerja, lalu mati karena daya habis.",
				]},
			{"id": "teknisi_sensor", "name": "Teknisi Sensor", "role": "Kalibrasi alat", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 33, "y": 14, "action": "info",
				"story": [
					"Aku mengkalibrasi sensor setiap minggu.",
					"Angka yang melenceng membuat laporan dipercaya padahal salah.",
				],
				"challenge": "danau-p1",
				"dialog": [
					"Sensor pH harus dikalibrasi sebelum dipakai. Tanpa kalibrasi, angka 7,0 pun bisa berarti 6,4.",
					"Materi lengkapnya dari Inventor. Perakitan dan pengujian dilakukan di meja kerja dan dermaga, bukan di sini."
				]},
			{"id": "nelayan", "name": "Nelayan Danau", "role": "Warga danau", "sprite": "characters_idle/10_nelayan", "x": 25, "y": 17, "action": "info",
				"story": [
					"Ikan di danau ini menipis sejak airnya keruh.",
					"Aku tidak paham angka, tetapi aku tahu danau sedang sakit.",
				],
				"dialog": [
					"Ikan di danau ini menghilang sejak alat pemantau mati. Kami tidak tahu airnya masih layak atau tidak.",
					"Kalau kamu mau menolong, rakit dulu perangkatnya di meja kerja. Ambil quest dari benda di peta."
				]},
		],
		"req_badge": "cipher", "req_clear": "",
		"intro": [
			"Danau ini tercemar, dan kami butuh alat pemantau kualitas air. Masalahnya, komponennya tidak ada di wilayah ini — semuanya harus dibeli di toko Kota Unggul.",
			"Ada empat komponen yang kamu perlukan: sensor pH air, papan rangkaian dan kabel jumper, mikrokontroler berkemampuan WiFi, serta sumber daya berupa kabel USB atau baterai.",
			"Uang dari puzzle di Hutan, Pabrik, dan Candi cukup untuk membelinya. Setelah keempat komponen lengkap, kembali ke sini dan rakit perangkatnya."
		],
		"objects": [
			{"id": "danau-dermaga", "label": "Dermaga Sensor", "x": 24, "y": 9, "challenge": "danau-1", "sheet": "lake_spritesheet.png", "region": [64, 32, 32, 32], "sprite_scale": 2.2,
				"text": [
					"Sensor pH di dermaga mati. Kabelnya masih tersambung, tetapi tidak ada data yang dikirim.",
					"Tentukan bagian perangkat yang harus diperiksa lebih dulu."
				]},
			{"id": "danau-meja", "label": "Meja Perakitan", "x": 33, "y": 9, "challenge": "danau-2", "sheet": "lake_spritesheet.png", "region": [96, 64, 32, 32], "sprite_scale": 2.0,
				"text": [
					"Meja ini berisi mikrokontroler, sensor, dan modul jaringan yang belum dirakit.",
					"Susun urutan perakitan agar perangkat pemantau dapat bekerja."
				]},
			{"id": "danau-menara", "label": "Menara Sinyal", "x": 31, "y": 16, "challenge": "danau-3", "sheet": "lake_spritesheet.png", "region": [160, 0, 32, 32], "sprite_scale": 2.2,
				"text": [
					"Menara sinyal hanya menerima data dari perangkat yang memakai protokol ringan.",
					"Pilih protokol yang paling sesuai untuk pengiriman data sensor."
				]},
			{"id": "danau-pos", "label": "Pos Pemantau", "x": 25, "y": 14, "challenge": "danau-6", "sheet": "lake_spritesheet.png", "region": [32, 32, 32, 32], "sprite_scale": 2.0,
				"text": [
					"Pos ini menerima data sensor, tetapi dasbor belum menampilkan kondisi danau.",
					"Susun alur data dari perangkat sampai dasbor untuk menuntaskan quest terakhir."
				]},
			{"id": "danau-terminal", "label": "Terminal Soal", "bank": true, "x": 35, "y": 16, "sheet": "lake_spritesheet.png", "region": [64, 32, 32, 32], "sprite_scale": 1.9,
				"text": [
					"Terminal ini menampilkan soal acak dari bank soal Internet of Things.",
					"Soal berganti setiap kali kamu menjawab benar, sampai kuota ujian terpenuhi."
				]},
			{"id": "danau-pipa", "label": "Pipa Bocor", "puzzle": true, "x": 34, "y": 19, "sheet": "lake_spritesheet.png", "region": [0, 96, 32, 32], "sprite_scale": 2.0,
				"text": [
					"Pipa penyalur air bocor di sambungan.",
					"Susun urutan perbaikan dengan tepat; kalau salah, sambungan patah.",
				]},
		],
		"challenges": [
			{
				"id": "danau-1", "title": "Memilih Komponen", "type": "craft",
				"prompt": "Komponen apa yang mengukur pH air dan mengubahnya menjadi sinyal listrik?",
				"lesson": {"text": "Sensor menjadi pintu masuk data IoT: ia membaca kondisi fisik lalu menghasilkan sinyal.", "prompt": "Simulasi: pasang komponen input ke slot pengukuran.", "options": ["Sensor pH", "Mikrokontroler", "Broker MQTT"], "answer": 0, "success": "Komponen input dikenali. Rakit pilihan komponen untuk misi.", "wrong": "Cari komponen yang membaca kondisi fisik, bukan yang mengolah atau mengirim data."},
				"slots": ["Sensor pH Air", "Mikrokontroler Berkemampuan WiFi"],
				"pool": ["Sensor pH Air", "Mikrokontroler Berkemampuan WiFi", "Broker MQTT"],
				"explain": "Sensor berperan sebagai komponen input yang mengubah besaran fisik menjadi sinyal listrik. Mikrokontroler mengolah sinyal menjadi data digital, modul WiFi mengirim data, dan broker MQTT meneruskan data ke penerima."
			},
			{
				"id": "danau-2", "title": "Fungsi Daya dan Pengolahan", "type": "order",
				"prompt": "Sensor dan mikrokontroler sudah terpasang, tetapi perangkat tidak menyala. Bagian apa yang diperiksa terlebih dahulu?",
				"lesson": {"text": "Diagnosis IoT mengikuti rantai: daya, input, pengolahan, jaringan, lalu tampilan.", "prompt": "Simulasi: susun urutan pemeriksaan perangkat mati.", "options": ["Daya -> sensor -> mikrokontroler -> jaringan", "Dasbor -> broker -> daya", "Jaringan -> sensor -> daya"], "answer": 0, "success": "Urutan diagnosis benar. Terapkan pada kasus perangkat mati.", "wrong": "Periksa prasyarat paling awal: perangkat harus mendapat daya."},
				"items": ["Periksa sumber daya", "Periksa sensor dan sinyal input", "Periksa mikrokontroler", "Periksa koneksi jaringan", "Periksa dasbor"],
				"explain": "Daya adalah prasyarat seluruh rangkaian. Tanpa catu daya, sensor tidak menghasilkan sinyal, mikrokontroler tidak menyala, dan modul WiFi tidak dapat terhubung. Urutan pemeriksaan yang benar: daya → input → pengolahan → pengiriman → penyajian."
			},
			{
				"id": "danau-3", "title": "Merakit Perangkat", "type": "wire",
				"prompt": "Rakit alat pemantau pH memakai empat komponen yang kamu beli di toko. Pilih pin yang tepat agar daya tersalur, sensor terbaca, dan data masuk ke pengolah. Ada komponen tambahan yang tidak diperlukan. Klik dua pin untuk memasang kabel; klik ulang pasangan untuk melepasnya.",
				"lesson": {"text": "Rangkaian dirakit dari dasar, input, pengolah, lalu sumber daya.", "prompt": "Simulasi: apa yang menjadi dasar rangkaian?", "options": ["Papan rangkaian", "Sensor pH", "Broker MQTT"], "answer": 0, "success": "Dasar rangkaian benar. Susun semua komponen perangkat.", "wrong": "Papan rangkaian menjadi dasar penghubung komponen fisik."},
				# Empat komponen asli (dibeli di toko) + empat pengganggu yang bukan
				# bagian rangkaian. pos = letak kartu di papan perakitan (px).
				"nodes": [
					{"id": "daya", "name": "Sumber Daya", "glyph": "battery", "pin": "right", "pos": [20, 6]},
					{"id": "papan", "name": "Papan Rangkaian", "glyph": "board", "pin": "left", "pos": [310, 6]},
					{"id": "mcu", "name": "Mikrokontroler WiFi", "glyph": "chip", "pin": "left", "pos": [600, 6]},
					{"id": "sensor", "name": "Sensor pH Air", "glyph": "probe", "pin": "right", "pos": [20, 104]},
					{"id": "kipas", "name": "Kipas Pendingin", "glyph": "fan", "pin": "left", "pos": [310, 104], "decoy": true},
					{"id": "led", "name": "Lampu LED", "glyph": "led", "pin": "left", "pos": [600, 104], "decoy": true},
					{"id": "wifi", "name": "Modul WiFi Eksternal", "glyph": "wifi", "pin": "right", "pos": [20, 202], "decoy": true},
					{"id": "lcd", "name": "Layar LCD", "glyph": "display", "pin": "left", "pos": [310, 202], "decoy": true},
				],
				# Sambungan yang benar: daya menghidupi papan & mikrokontroler,
				# sensor dipasang di papan, dan sinyal sensor dibaca mikrokontroler.
				"links": [["daya", "papan"], ["papan", "sensor"], ["sensor", "mcu"], ["daya", "mcu"]],
				"explain": "Perangkat menyala karena sumber daya menghidupi papan rangkaian dan mikrokontroler, sensor pH dipasang di papan sebagai masukan, dan sinyalnya dibaca mikrokontroler. Kipas pendingin dan lampu LED bukan bagian rangkaian pemantau pH — itulah gunanya membedakan komponen inti dari pelengkap."
			},
			{
				"id": "danau-6", "title": "Alur Data ke Dasbor", "type": "order", "final": true,
				"prompt": "Urutkan alur data IoT dari pembacaan sensor hingga tampil di dasbor.",
				"lesson": {"text": "Data IoT bergerak dari dunia fisik menuju pemrosesan, jaringan, broker, lalu pengguna.", "prompt": "Simulasi: susun jalur data sensor.", "options": ["Sensor -> mikrokontroler -> WiFi -> MQTT -> dasbor", "Dasbor -> sensor -> broker -> mikrokontroler", "WiFi -> sensor -> dasbor -> mikrokontroler"], "answer": 0, "success": "Alur data dipahami. Susun jalur lengkap menuju dasbor.", "wrong": "Data dimulai dari sensor dan berakhir pada tampilan dasbor."},
				"items": [
					"Sensor pH membaca kondisi air dan mengirim sinyal listrik",
					"Mikrokontroler mengubah sinyal menjadi data digital",
					"Modul WiFi mengirim data melalui jaringan WiFi",
					"Broker MQTT meneruskan data ke topik yang sesuai",
					"Dasbor menampilkan data sehingga kondisi air dapat dipantau"
				],
				"explain": "Data mengalir dari sensor ke mikrokontroler, jaringan WiFi, broker MQTT, lalu dasbor. Jika satu mata rantai terputus, data tidak akan tampil."
			}
		]
	},
	{
		"id": "source", "name": "The Source", "material": "Integrasi 4 Bidang",
		"desc": "Final dungeon. Semua yang kamu pelajari diuji sekaligus, lalu post-test dikerjakan di sini.",
		"badge": "", "badge_name": "",
		"npc_name": "Guardian", "npc_role": "Penjaga sumber", "npc_sprite": "guardian",
		"npcs": [
			{"id": "guardian", "name": "Guardian", "role": "Pengajar materi akhir", "sprite": "characters_idle/01_penjaga_keamanan", "x": 20, "y": 12, "action": "materi",
				"story": [
					"Aku menjaga inti sumber sejak generasi sebelumnya.",
					"Hanya yang memahami seluruh materi boleh lewat.",
				]},
			{"id": "analis", "name": "Penjaga Sumber", "role": "Analis akhir", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 9, "y": 8, "action": "info",
				"story": [
					"Aku memeriksa data dari semua wilayah, satu per satu.",
					"Polanya sama: kesalahan kecil yang dibiarkan menumpuk.",
				],
				"dialog": [
					"Di sumber ini semua materi bertemu: data, proses, sandi, dan perangkat.",
					"Aku tidak memberi quest. Aku hanya menjaga. Quest ada pada benda dan tempat di sekitar sumber."
				]},
			{"id": "peneliti", "name": "Peneliti Lingkungan", "role": "Peneliti", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 31, "y": 16, "action": "info",
				"story": [
					"Aku datang dari kota untuk menutup kasus ini.",
					"Ternyata jawabannya ada pada catatan yang tak pernah dibaca.",
				],
				"dialog": [
					"Enam wilayah, satu pola: data kacau, mesin berhenti, pesan tak terbaca, lalu alat mati.",
					"Semua yang kamu pelajari bermuara di sini. Bicara dulu dengan Guardian sebelum menghadapi sumbernya."
				]},
		],
		"req_badge": "aqua", "req_clear": "",
		"intro": [
			"Kamu sampai juga. Di sini tidak ada petunjuk bertahap. Data, sistem, sandi, dan perangkat harus kamu pakai bersamaan.",
			"Empat ujian terakhir. Jika kamu lulus, sumber kerusakan akan berhenti dan Terra pulih."
		],
		"boss": {"name": "The Source", "hp": 4},
		"objects": [
			{"id": "source-inti", "label": "Inti Sumber", "x": 14, "y": 8, "challenge": "source-1", "icon": "sign",
				"text": [
					"Inti sumber memancarkan data bercampur. Hanya sebagian yang bisa dibaca.",
					"Tentukan cara memisahkan data yang sah dari yang rusak."
				]},
			{"id": "source-pilar", "label": "Pilar Data", "x": 26, "y": 10, "challenge": "source-2", "icon": "sign",
				"text": [
					"Pilar ini menyimpan rekaman seluruh wilayah dalam satu tabel besar.",
					"Susun query untuk mengambil hanya rekaman yang dibutuhkan."
				]},
			{"id": "source-altar", "label": "Altar Sandi", "x": 30, "y": 15, "challenge": "source-3", "icon": "sign",
				"text": [
					"Altar mengunci dirinya dengan sandi yang berubah tiap menit.",
					"Pilih metode sandi yang paling tepat untuk penguncian seperti itu."
				]},
			{"id": "source-gerbang", "label": "Gerbang Akhir", "x": 16, "y": 14, "challenge": "source-4", "icon": "sign",
				"text": [
					"Gerbang terakhir hanya terbuka bila seluruh materi dipahami.",
					"Buktikan pemahamanmu pada soal terakhir di gerbang ini."
				]},
		],
		"challenges": [
			{
				"id": "source-1", "title": "Ujian Data", "type": "mcq",
				"prompt": "Query SQL mana yang menampilkan rata-rata ph untuk setiap lokasi dan hanya menyertakan lokasi dengan rata-rata ph di bawah 6.5?",
				"options": [
					"SELECT l.nama_lokasi, AVG(s.ph) FROM sumber_air s JOIN lokasi l ON s.id_lokasi = l.id_lokasi GROUP BY l.nama_lokasi HAVING AVG(s.ph) < 6.5",
					"SELECT l.nama_lokasi, AVG(s.ph) FROM sumber_air s JOIN lokasi l ON s.id_lokasi = l.id_lokasi WHERE AVG(s.ph) < 6.5",
					"SELECT nama_lokasi, SUM(ph) FROM sumber_air GROUP BY ph HAVING SUM(ph) < 6.5",
					"SELECT l.nama_lokasi FROM lokasi l ORDER BY AVG(ph) < 6.5"
				],
				"answer": 0,
				"explain": "Fungsi agregat seperti AVG tidak dapat disaring dengan WHERE, melainkan dengan HAVING setelah GROUP BY. Klausa WHERE menyaring baris sebelum pengelompokan, sedangkan HAVING menyaring hasil kelompok."
			},
			{
				"id": "source-2", "title": "Ujian Sandi", "type": "mcq",
				"prompt": "Teks sandi VXPEHU didekripsi menjadi SUMBER dengan sandi Caesar. Berapa posisi pergeseran yang dipakai saat mengenkripsi?",
				"options": ["2", "3", "4", "5"],
				"answer": 1,
				"explain": "S→V, U→X, M→P, B→E, E→H, R→U: setiap huruf digeser 3 ke depan. Dengan mengurangkan 3, ciphertext kembali menjadi SUMBER."
			},
			{
				"id": "source-3", "title": "Ujian Sistem", "type": "mcq",
				"prompt": "Proses P1 memegang sumber daya X dan menunggu Y. Proses P2 memegang Y dan menunggu X. Tindakan apa yang dapat menghentikan kondisi saling menunggu (deadlock)?",
				"options": [
					"Membebaskan salah satu resource dan menetapkan urutan permintaan resource yang sama untuk semua proses",
					"Menambahkan proses baru agar antrean lebih panjang",
					"Mematikan seluruh sistem lalu menyalakannya kembali",
					"Mengulang kedua proses tanpa mengubah apa pun"
				],
				"answer": 0,
				"explain": "Kondisi tersebut adalah deadlock (saling menunggu). Salah satu penanganannya adalah memaksa satu proses melepas resource (preemption) dan mencegahnya terulang dengan menetapkan urutan permintaan resource yang konsisten."
			},
			{
				"id": "source-4", "title": "Ujian Perangkat", "type": "mcq", "final": true,
				"prompt": "Perangkat mengirim data, tetapi data tidak muncul di dasbor. Dua bagian mana yang paling mungkin bermasalah?",
				"options": [
					"Perangkat tidak terhubung ke WiFi, atau dasbor tidak berlangganan topik MQTT yang sama",
					"Sensor rusak, atau baterai habis",
					"Mikrokontroler terlalu cepat, atau kabel terlalu panjang",
					"Ambang pH salah ditetapkan, atau data terlalu banyak"
				],
				"answer": 0,
				"explain": "Jika data tidak pernah tampil padahal perangkat menyala, rantai pengiriman yang terputus berada di jaringan (WiFi) atau di topik MQTT yang dilanggani dasbor. Sensor rusak atau daya habis akan terlihat lebih awal pada serial monitor, bukan pada dasbor yang kosong."
			}
		]
	}
]

## Post-test: 20 soal pilihan ganda, 5 soal untuk setiap materi (Bab III 3.9).
## Setiap butir diberi tanda materi agar skor per bidang dapat dilaporkan.
## Kuesioner SUS (10 butir, skala 1-5) — instrumen Bab III 3.9, interpretasi mengacu Tabel 3.4.
const SUS_ITEMS := [
	"Saya ingin sering menggunakan game ini.",
	"Saya merasa game ini terlalu rumit.",
	"Saya merasa game ini mudah digunakan.",
	"Saya membutuhkan bantuan teknis untuk dapat memainkan game ini.",
	"Saya merasa fitur-fitur dalam game ini berjalan dengan baik.",
	"Saya merasa terlalu banyak hal yang tidak konsisten dalam game ini.",
	"Saya membayangkan kebanyakan orang akan cepat memahami cara memainkan game ini.",
	"Saya merasa game ini membingungkan saat dimainkan.",
	"Saya merasa percaya diri saat memainkan game ini.",
	"Saya perlu belajar banyak hal sebelum bisa memainkan game ini."
]

## Peta yang sudah diperluas dengan quest dari bank soal. Hasil perluasan
## disimpan agar id tantangan tetap sama setiap kali dipanggil.
static var _expanded_maps: Dictionary = {}

## Mengembalikan data peta. Untuk wilayah materi, daftar tantangan sudah
## ditambah soal acak dari bank (BANK_QUIZ) dengan id stabil "<map>-b<n>".
static func map_by_id(id: String) -> Dictionary:
	if _expanded_maps.has(id):
		return _expanded_maps[id]
	for m in MAPS:
		if m["id"] == id:
			var out: Dictionary = m.duplicate(true)
			_expand_bank(out)
			_expanded_maps[id] = out
			return out
	return {}

## Pemicu sebuah tantangan: benda di peta, NPC, atau terminal/puzzle wilayah.
## Dipakai jurnal misi untuk memberi tahu pemain harus menemui siapa.
## Hasil: {"kind": "benda"|"npc", "id", "label", "x", "y"} atau {} bila tidak ada.
static func trigger_of(map_id: String, challenge_id: String) -> Dictionary:
	var m := map_by_id(map_id)
	if m.is_empty() or challenge_id == "":
		return {}
	var slot := _slot_kind(challenge_id)
	for o in m.get("objects", []):
		var same := str(o.get("challenge", "")) == challenge_id
		var by_slot := (slot == "bank" and bool(o.get("bank", false))) \
			or (slot == "puzzle" and bool(o.get("puzzle", false)))
		if same or by_slot:
			return {
				"kind": "benda", "id": str(o.get("id", "")),
				"label": str(o.get("label", "Benda")),
				"x": int(o.get("x", 0)), "y": int(o.get("y", 0)),
			}
	for n in m.get("npcs", []):
		if str(n.get("challenge", "")) == challenge_id:
			return {
				"kind": "npc", "id": str(n.get("id", "")),
				"label": str(n.get("name", "NPC")),
				"x": int(n.get("x", 0)), "y": int(n.get("y", 0)),
			}
	return {}

## Jenis slot bank soal: "bank" untuk id berakhiran -b<n>, "puzzle" untuk -p<n>.
static func _slot_kind(challenge_id: String) -> String:
	var parts := challenge_id.split("-")
	if parts.size() < 2:
		return ""
	var last := str(parts[parts.size() - 1])
	if last.length() < 2:
		return ""
	var head := last.substr(0, 1)
	var tail := last.substr(1)
	if not tail.is_valid_int():
		return ""
	if head == "b":
		return "bank"
	if head == "p":
		return "puzzle"
	return ""

## Menambahkan tantangan MCQ dari bank soal ke satu peta (sekali saja).
static func _expand_bank(m: Dictionary) -> void:
	var mid := str(m.get("id", ""))
	if not BANK_QUIZ.has(mid):
		return
	var cfg: Dictionary = BANK_QUIZ[mid]
	var n := int(cfg.get("count", 0))
	var chs: Array = m["challenges"]
	for i in range(n):
		chs.append({
			"id": "%s-b%d" % [mid, i + 1],
			"title": "Uji %s %d" % [str(cfg["materi"]), i + 1],
			"type": "mcq",
			"bank_materi": str(cfg["materi"]),
			"bank_slot": i,
			"final": false,
		})
	# quest puzzle: 2 slot, diambil acak dari 10 puzzle materi yang sama
	if not PUZZLE_QUIZ.has(mid):
		return
	var pcfg: Dictionary = PUZZLE_QUIZ[mid]
	for i in range(int(pcfg.get("count", 0))):
		chs.append({
			"id": "%s-p%d" % [mid, i + 1],
			"title": "Puzzle %s %d" % [str(pcfg["materi"]), i + 1],
			"type": "puzzle",
			"puzzle_bank": true,
			"bank_materi": str(pcfg["materi"]),
			"fatal": true,
			"final": false,
		})

static func bank_of(materi: String) -> Array:
	return QUESTION_BANK.get(materi, [])

static func puzzles_of(materi: String) -> Array:
	return PUZZLE_BANK.get(materi, [])

## Menduplikasi soal bank ke format post-test lama (m=..., a=...).
static func items_by_ids(ids: Array) -> Array:
	var out: Array = []
	for id in ids:
		for materi in MATERI:
			for q in bank_of(materi):
				if str(q.get("id", "")) == str(id):
					out.append({"id": q["id"], "m": materi, "q": q["prompt"], "o": q["options"], "a": q["answer"], "why": q["explain"]})
					break
	return out

## Memilih 5 soal per materi secara acak; hasilnya disimpan agar stabil saat save.
static func posttest_ids(_participant: String) -> Array:
	var out: Array = []
	for materi in MATERI:
		var bank := bank_of(materi).duplicate()
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		for i in range(POSTTEST_PER_MATERI):
			if bank.is_empty():
				break
			var at := rng.randi_range(0, bank.size() - 1)
			out.append(str(bank[at].get("id", "")))
			bank.remove_at(at)
	return out

static func map_index(id: String) -> int:
	for i in range(MAPS.size()):
		if MAPS[i]["id"] == id:
			return i
	return -1

## Nama badge berdasarkan id badge.
static func badge_name_of(badge_id: String) -> String:
	for m in MAPS:
		if str(m.get("badge", "")) == badge_id:
			return str(m.get("badge_name", badge_id))
	return badge_id

## Nama map berdasarkan id badge yang diberikan.
static func map_name_of_badge(badge_id: String) -> String:
	for m in MAPS:
		if str(m.get("badge", "")) == badge_id:
			return str(m.get("name", ""))
	return ""

## Jumlah badge yang bisa diperoleh (map dengan badge, yaitu Map 2-5).
static func badge_total() -> int:
	var n := 0
	for m in MAPS:
		if str(m.get("badge", "")) != "":
			n += 1
	return n

static func total_challenges() -> int:
	var n := 0
	for m in MAPS:
		n += (m["challenges"] as Array).size()
	return n

## Contoh set post-test (dipakai audit untuk memeriksa bentuk instrumen).
static func flat_test_items() -> Array:
	return items_by_ids(posttest_ids("AUDIT"))

## Daftar NPC pada satu map. Map yang belum punya daftar sendiri
## memakai satu NPC pemberi tugas dari data lama.
static func npcs_of(m: Dictionary) -> Array:
	if m.has("npcs"):
		return m["npcs"]
	return [{
		"id": "utama",
		"name": str(m.get("npc_name", "NPC")),
		"role": str(m.get("npc_role", "")),
		"sprite": str(m.get("npc_sprite", "kepala")),
		"action": "quest",
	}]

static func npc_by_id(m: Dictionary, npc_id: String) -> Dictionary:
	for n in npcs_of(m):
		if str(n.get("id", "")) == npc_id:
			return n
	return {}
