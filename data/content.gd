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
const BANK_QUIZ := {}

## Quest puzzle per wilayah: Hutan, Pabrik, Candi, & Danau memakai puzzle visual interaktif tersendiri.
const PUZZLE_PER_MATERI := 10
const PUZZLE_QUIZ := {}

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
		"Arsip hulu kembali utuh! Hasil pemetaan menunjukkan fakta mengejutkan: lonjakan limbah tidak berasal dari mata air hutan, melainkan arus balik dari jaringan pipa sektor hilir.",
		"Lebih janggal lagi, seluruh rekaman yang coba dihapus memiliki cap waktu identik — 00:00:00 — seolah dikirim oleh satu program otomatis.",
		"Jejak pengiriman data itu mengarah lurus ke komputer kendali di Pabrik Limbah. Gunakan Nature Data Crystal untuk menembus gerbang kawasan industri!"
	],
	"pabrik": [
		"Mesin filtrasi pabrik kembali berputar dan proses bayangan GHOST_SYNC berhasil dihentikan dari memori utama.",
		"Dari cuplikan memori terakhir GHOST_SYNC, terungkap bahwa pabrik ini pun hanya korban: kernel-nya dibajak lewat paket perintah terenkripsi bersegel sandi kuno.",
		"Sinyal pemicu itu dipancarkan dari bunker relay lama di bawah Candi Kuno. Bawa Core Fragment ke pegunungan dan pecahkan sandinya!"
	],
	"candi": [
		"Seluruh lapisan sandi di bunker Candi Kuno terbuka! Kata kunci REBIRTH ternyata adalah protokol darurat warisan arsitek pendiri jaringan air Terra.",
		"Protokol REBIRTH dirancang mengunci seluruh aliran air secara otomatis apabila stasiun sensor utama dianggap mati total — dan seseorang memalsukan laporan kematian sensor itu!",
		"Sasaran pemalsuan berikutnya ada di Danau Citra. Pastikan kamu membeli lengkap 4 komponen IoT di toko Kota Unggul, lalu rakit pemantau baru di tepi danau!"
	],
	"danau": [
		"Telemetri Danau Citra kembali mengudara dengan data nyata! Air danau sebenarnya sedang pulih di pH normal, membuktikan laporan krisis pH 3,2 selama ini hanyalah sinyal karantina palsu.",
		"Pelacakan paket MQTT menyingkap kebenaran terakhir: bukan sabotase pihak luar, melainkan inti pengawas bawah tanah — The Source — yang terjebak siklus karantina buta akibat galat berantai 4 sistem.",
		"Keempat badge sudah di tanganmu. Masuklah ke jantung The Source di utara untuk menghentikan protokol liar tersebut dan menentukan masa depan Terra!"
	],
}

## Bab cerita tiap wilayah untuk kartu judul sinematik & Jurnal Misi.
const CHAPTERS := {
	"kota": {
		"kicker": "BAB I · KOTA UNGGUL",
		"subtitle": "Insiden Tengah Malam & Panggilan Auditor",
		"summary": "Tiga malam lalu tepat pukul 00:00, jaringan air otomatis Terra lumpuh serentak di empat wilayah luar. Sebagai Auditor Sistem, kamu ditugaskan melacak akar kelumpuhan berantai ini mulai dari Hutan Pengetahuan."
	},
	"hutan": {
		"kicker": "BAB II · HUTAN PENGETAHUAN",
		"subtitle": "Arsip Hulu yang Dihapus Paksa",
		"summary": "Tabel pencatatan sumber air di hulu diacak-acak: kunci identitas dilepas, relasi lokasi diputus, dan data korup disuntikkan untuk menyamarkan asal pencemaran."
	},
	"pabrik": {
		"kicker": "BAB III · PABRIK LIMBAH",
		"subtitle": "Proses Bayangan di Jantung Mesin",
		"summary": "Jejak cap waktu 00:00:00 dari hutan mengarah ke instalasi filtrasi pabrik yang membeku akibat proses bayangan GHOST_SYNC, memori penuh, dan siklus deadlock."
	},
	"candi": {
		"kicker": "BAB IV · CANDI KUNO",
		"subtitle": "Bunker Relay & Rahasia Protokol REBIRTH",
		"summary": "Di balik pelataran Candi Kuno tersimpan relay kriptografi generasi pendiri Terra yang menyegel dokumen rahasia tentang protokol karantina otomatis REBIRTH."
	},
	"danau": {
		"kicker": "BAB V · DANAU CITRA",
		"subtitle": "Merakit Kembali Mata Pemantau Terra",
		"summary": "Seluruh sensor lama Danau Citra dipadamkan agar sistem pusat mengira ekosistem telah mati. Rakit unit IoT baru dari 4 komponen toko untuk menyiarkan kondisi air yang sesungguhnya."
	},
	"source": {
		"kicker": "BAB VI · THE SOURCE",
		"subtitle": "Konfrontasi Inti Pengawas Bawah Tanah",
		"summary": "Semua jejak bermuara di The Source: inti pusat yang mengunci Terra dalam protokol karantina buta. Buka keempat segel monumen untuk melumpuhkan inti dan memulihkan jaringan."
	}
}

## Temuan cerita yang terbuka setiap kali satu misi berhasil diselesaikan.
const QUEST_CLUES := {
	"hutan-1": "Segel PK/FK tabel hulu sengaja dilepas agar puluhan rekaman limbah kehilangan identitas lokasinya.",
	"hutan-2": "Relasi tabel tersambung kembali — anomali pH asam ternyata merembes naik dari jalur pipa hilir, bukan dari mata air hutan!",
	"hutan-3": "Baris korup berhasil dibersihkan. Seluruh suntikan data palsu memiliki cap waktu persis pukul 00:00:00.",
	"hutan-4": "Katup saringan hulu aktif kembali! Log transmisi menunjukkan banjir data dikirim dari server Pabrik Limbah.",
	"pabrik-1": "Proses pembersih limbah ternyata tidak rusak fisik, melainkan dijebak di ruang WAITING oleh interupsi palsu.",
	"pabrik-2": "Slot RAM ruang kendali sengaja dipenuhi program tanpa nama agar modul filtrasi gagal dimuat.",
	"pabrik-3": "Deadlock roda gigi terputus! Catatan kernel menyingkap proses penyusup bernama GHOST_SYNC.",
	"pabrik-4": "Antrean CPU pulih! Memori GHOST_SYNC menyimpan paket pemicu bersandi yang berasal dari relay Candi Kuno.",
	"candi-1": "Gerbang XOR prasasti terbuka — reruntuhan candi ini ternyata dibangun di atas bunker relay komunikasi pendiri Terra.",
	"candi-2": "Cakram sandi mengungkap sandi induk 'REBIRTH': protokol darurat pengunci jaringan air seluruh wilayah.",
	"candi-3": "Pesan Vigenère terdekripsi: protokol REBIRTH otomatis menyegel air bila sensor utama danau dilaporkan mati.",
	"candi-4": "Otorisasi RSA terverifikasi — kunci lama disalahgunakan untuk memicu status darurat palsu setiap tengah malam.",
	"candi-5": "Audit protokol tuntas! Target pemadaman sensor berada di Danau Citra; saatnya merakit unit pemantau IoT baru.",
	"danau-1": "Perangkat pemantau IoT baru berhasil dirakit dan menyala! Keempat stasiun pengujian Danau Citra kini aktif.",
	"danau-2": "Kalibrasi ADC membuktikan air danau sebenarnya sehat (pH ~6,9) — laporan pH 3,2 selama ini murni rekayasa karantina!",
	"danau-3": "Kontrol Edge & histeresis katup terkunci lokal; katup danau kini kebal terhadap perintah tutup palsu dari luar.",
	"danau-4": "Rute Broker MQTT bersih! Alamat pengirim perintah karantina terlacak langsung ke koordinat utara: The Source.",
	"danau-5": "Dasbor Time-Series mengonfirmasi: inti pusat The Source terjebak loop karantina otomatis dan harus direset langsung!",
	"source-1": "Segel Pilar Data runtuh (HP Inti 3/4): ribuan baris log karantina palsu berhasil disaring dari basis data pusat.",
	"source-2": "Segel Inti Sistem terbuka (HP Inti 2/4): proses pengunci REBIRTH_LOCK dihentikan dari kernel utama.",
	"source-3": "Segel Altar Sandi pecah (HP Inti 1/4): kunci otorisasi usang dicabut dan diganti protokol keamanan terverifikasi.",
	"source-4": "Gerbang Sintesis pulih sepenuhnya! Keempat lapisan sistem Terra kembali sinkron — menyisakan satu keputusan akhir."
}

static func chapter_of(map_id: String) -> Dictionary:
	return CHAPTERS.get(map_id, {})

static func clue_of(challenge_id: String) -> String:
	return str(QUEST_CLUES.get(challenge_id, ""))

## Dialog NPC Kota Unggul berkembang mengikuti jumlah badge & komponen pemain,
## sehingga kota terasa hidup bereaksi terhadap temuan penyelidikanmu.
static func kota_dynamic_dialog(npc_id: String, badge_count: int, all_comp: bool) -> Array:
	match npc_id:
		"kepala":
			if badge_count == 0:
				return [
					"Krisis air minggu ini membuat warga cemas, tetapi kami menolak panik sebelum tahu penyebab aslinya.",
					"Selidiki Hutan Pengetahuan lewat gerbang timur terlebih dahulu. Peneliti Lingkungan yakin jawabannya tersembunyi di arsip hulu."
				]
			elif badge_count == 1:
				return [
					"Jadi pencemaran hulu justru kiriman arus balik ber-cap waktu 00:00:00 dari kawasan industri? Temuanmu mengubah arah penyelidikan kami!",
					"Gunakan Nature Data Crystal untuk masuk ke Pabrik Limbah dan periksa siapa yang mengacaukan komputer kendalinya."
				]
			elif badge_count == 2:
				return [
					"Proses bayangan GHOST_SYNC di pabrik dikendalikan oleh sandi dari pegunungan? Tak kusangka Candi Kuno menyimpan fasilitas lama.",
					"Bawa Core Fragment ke Candi Kuno. Jangan lupa kumpulkan koinmu untuk membeli komponen perangkat di toko kota."
				]
			elif badge_count == 3:
				if not all_comp:
					return [
						"Protokol darurat REBIRTH... pantas saja seluruh jaringan terkunci serentak! Kita harus membuktikan bahwa air Danau Citra masih hidup.",
						"Sebelum berangkat ke Danau Citra, beli lengkap 4 komponen perangkat IoT di toko sebelah barat plaza agar kamu bisa merakit pemantau baru."
					]
				return [
					"Keempat komponen perangkat IoT sudah lengkap di tasmu! Segera berangkat ke Danau Citra dan rakit mata pemantau baru bagi Terra."
				]
			else:
				return [
					"Seluruh warga melihat menara pemantau danau kembali menyala! Jadi pangkal masalahnya adalah loop karantina buta di The Source...",
					"Gerbang menuju jantung The Source sudah terbuka. Kami mempercayakan keputusan terakhir jaringan Terra di tanganmu, Auditor."
				]
		"peneliti":
			if badge_count == 0:
				return [
					"Ingat pola Insiden Tengah Malam: arsip data dihapus lebih dulu agar tidak ada yang bisa melacak urutan kegagalan berikutnya.",
					"Berangkatlah ke Hutan Pengetahuan lewat gerbang timur. Bicara dengan pengajar setempat bila butuh panduan konsep sebelum memeriksa objek bertanda ?."
				]
			elif badge_count == 1:
				return [
					"Cap waktu seragam 00:00:00 membuktikan ini ulah penjadwal sistem, bukan kesalahan pencatat manusia.",
					"Lanjutkan ke Pabrik Limbah. Periksa proses kernel, alokasi RAM, dan siklus deadlock di ruang mesinnya."
				]
			elif badge_count == 2:
				return [
					"Paket terenkripsi di memori pabrik cocok dengan frekuensi pemancar kuno di perbukitan Candi Kuno.",
					"Pecahkan cipher XOR, Caesar, Vigenère, hingga RSA di sana untuk membuka dokumen asli sistem air Terra."
				]
			elif badge_count == 3:
				return [
					"Jadi protokol REBIRTH sengaja mengisolasi air karena mengira seluruh sensor Danau Citra sudah mati!",
					"Pastikan keempat komponen IoT dari toko sudah kamu bawa, rakit di Stasiun Perakitan Danau Citra, lalu pancarkan data pH asli ke pusat."
				]
			else:
				return [
					"Empat wilayah telah pulih dan semua bukti mengarah ke inti pengawas bawah tanah: The Source.",
					"Aku akan menyusul ke pelataran The Source untuk mencatat hasil akhirnya. Selesaikan keempat monumen sintesis di sana!"
				]
		"gerbang":
			if badge_count == 0:
				return [
					"Gerbang timur menuju Hutan Pengetahuan sudah kubuka untukmu, Auditor.",
					"Wilayah sesudahnya baru akan membuka segelnya setiap kali kamu menuntaskan seluruh misi di satu wilayah dan membawa pulang badge-nya."
				]
			elif badge_count < 4:
				return [
					"Kamu sudah mengantongi %d dari 4 badge wilayah. Setiap badge baru membuka akses wilayah berikutnya melalui portal maupun Peta Wilayah [M]." % badge_count,
					"Tetap waspada: setiap wilayah hanya memberi 3 kesempatan nyawa sebelum sistem memaksamu mundur kembali ke kota."
				]
			else:
				return [
					"Empat badge lengkap! Belum pernah ada auditor yang berhasil menembus sampai ke ambang The Source.",
					"Masuklah lewat Peta Wilayah [M] dan akhiri krisis panjang ini."
				]
	return []

## Baris penutup satu wilayah (kosong bila wilayah tidak punya penutup).
static func outro_of(map_id: String) -> Array:
	return OUTRO.get(map_id, [])

## Materi yang dipakai untuk soal gabungan di The Source.
const MIXED_MATERI := "Campuran"

## Uang hanya diberikan untuk puzzle di Map 2 sampai Map 5 (Bab II 2.5,
## Tabel 2.4). Map 1 (hub/tutorial) dan Map 6 (post-test) tidak memberi uang.
const COINS_PER_CHALLENGE := 15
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
	"pabrik": Vector2(19, 15),
	"candi": Vector2(19, 19),
	"danau": Vector2(31, 14),
	"source": Vector2(19, 19),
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
		"desc": "Pos komando penyelidikan Insiden Tengah Malam, toko komponen IoT, dan gerbang awal perjalanan.",
		"badge": "", "badge_name": "",
		"npc_name": "Kepala Desa", "npc_role": "Kepala Desa", "npc_sprite": "kepala_kota",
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
			{"id": "penjaga_keamanan_1", "name": "Penjaga Keamanan 1", "role": "Patroli Kota", "sprite": "penjaga_keamanan_1", "x": 25, "y": 24, "action": "info",
				"patrol": [[24, 24], [28, 24], [28, 26], [24, 26]], "patrol_speed": 38,
				"story": ["Sejak jaringan air luar kota mati tiga malam lalu, penjagaan plaza kami perketat.", "Syukurlah cadangan air sumur dalam kota masih cukup untuk beberapa hari."],
				"dialog": [
					"Warga sempat mengira air diracun seseorang, tapi Peneliti Lingkungan bilang semua sistem terkunci otomatis tepat tengah malam.",
					"Kalau butuh petunjuk arah, tekan [J] untuk membuka Jurnal Misi dan menandai lokasi sasaran di peta."
				]},
			{"id": "penjaga_keamanan_2", "name": "Penjaga Keamanan 2", "role": "Patroli Kota", "sprite": "penjaga_keamanan_2", "x": 33, "y": 24, "action": "info",
				"patrol": [[32, 24], [36, 24], [36, 25], [32, 25]], "patrol_speed": 34,
				"story": ["Jalur timur menuju Hutan Pengetahuan sudah diamankan untuk penyelidikanmu.", "Berhati-hatilah saat memasuki instalasi lama di luar tembok kota."],
				"dialog": [
					"Kios Pedagang di sisi barat plaza masih menyimpan sisa komponen elektronik dari kiriman terakhir Danau Citra.",
					"Kumpulkan koin dari pemulihan wilayah luar supaya kamu bisa menebus keempat komponen perangkat IoT nanti."
				]},
		],
		"req_badge": "", "req_clear": "",
		"intro": [
			"Tiga malam lalu tepat pukul 00:00, seluruh jaringan air otomatis Terra lumpuh serentak dari hulu hutan hingga tepi danau.",
			"Mulailah penyelidikanmu dari Hutan Pengetahuan melalui gerbang timur, dan kumpulkan empat badge wilayah untuk menembus inti The Source."
		],
		"objects": [
			{"id": "kota-papan", "label": "Papan Pengumuman", "x": 34, "y": 17, "icon": "kota_papan",
				"text": [
					"Papan Pengumuman Kota: setiap wilayah materi menjaga satu badge sebagai kunci akses menuju wilayah berikutnya.",
					"Gerbang menuju Hutan Pengetahuan di timur sudah terbuka tanpa syarat. Persiapkan dirimu di toko sebelum berangkat."
				]},
			{"id": "kota-buku", "label": "Buku Aturan", "x": 44, "y": 20, "icon": "kota_buku",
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
				"dialog": [
					"Aku menyalin ulang tabel sumber air setiap pagi. Kolom identitas unik tidak boleh kembar, sedangkan nama dan pH bisa berulang.",
					"Periksa Papan Data, Buku Registri, Catatan Lapangan, dan Pompa Rusak di sekitar hutan. Kalau butuh konsepnya, tanyakan dulu pada Peneliti Hutan."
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
			"Auditor! Tepat saat Insiden Tengah Malam terjadi, seseorang menghapus kunci tabel arsip hulu dan menyuntikkan baris data palsu agar titik pencemaran tidak terlacak.",
			"Pulihkan Papan Data, Buku Registri, Catatan Lapangan, serta Pompa Saringan di hutan ini — atau temui aku di pelataran utara bila butuh ulasan konsep Basis Data."
		],
		"objects": [
			{"id": "hutan-cari-1", "label": "Papan Data", "x": 12, "y": 7, "icon": "hutan_papan", "challenge": "hutan-1",
				"text": [
					"Papan arsip ini belum punya Kunci Utama (Primary Key).",
					"Pilih satu kolom yang seluruh barisnya unik dan tidak pernah kembar!"
				]},
			{"id": "hutan-cari-2", "label": "Buku Registri", "x": 36, "y": 9, "icon": "hutan_buku", "challenge": "hutan-2",
				"text": [
					"Buku registri ini menyimpan dua tabel yang saling berhubungan.",
					"Hubungkan kolom yang memiliki kode sama di tabel kiri dan tabel kanan!"
				]},
			{"id": "hutan-cari-3", "label": "Catatan Lapangan", "x": 34, "y": 21, "icon": "hutan_catatan", "challenge": "hutan-3",
				"text": [
					"Catatan lapangan ini kemasukan dua kotak data yang salah ketik.",
					"Cari dan ketuk dua kotak yang salah (ID kembar/kosong, atau angka berisi huruf)!"
				]},
			{"id": "hutan-pompa", "label": "Pompa Rusak", "x": 46, "y": 14, "icon": "hutan_pompa", "challenge": "hutan-4",
				"text": [
					"Pompa penyaring air hutan memiliki dua tombol katup saringan di pipanya.",
					"Klik kedua tombol katup agar cocok dengan jenis air yang diminta!"
				]},
		],
		"challenges": [
			{
				"id": "hutan-1", "title": "Segel Kunci Tabel", "type": "db_key",
				"pool_id": "hutan-1", "auto_close": true,
				"prompt": "Pasang segel Kunci Utama (PK) dan Kunci Tamu (FK) pada kolom tabel yang tepat.",
				"lesson": {"text": "Primary key (PK) mengenali tiap baris secara unik dan tidak boleh kembar/kosong. Foreign key (FK) menyimpan kode yang menunjuk PK milik tabel lain."},
				"explain": "Primary key selalu unik di setiap baris, sedangkan foreign key menghubungkan baris ke tabel referensi induk."
			},
			{
				"id": "hutan-2", "title": "Jaringan Relasi Tabel", "type": "relation",
				"pool_id": "hutan-2", "auto_close": true,
				"prompt": "Hubungkan kolom kunci tamu (FK) ke kunci utama (PK) tabel induk yang dirujuknya.",
				"lesson": {"text": "Pada relasi satu-ke-banyak (1:N), tabel di sisi banyak menyimpan foreign key yang menunjuk primary key tabel satu."},
				"data": {
					"prompt": "Satu lokasi dapat memiliki banyak sumber air. Hubungkan kunci relasinya.",
					"tables": [
						{"name": "lokasi", "cols": [{"n": "id_lokasi", "pk": true}, {"n": "nama_lokasi"}], "rows": [["L-01", "Hutan Utara"], ["L-02", "Rawa"], ["L-03", "Mata Air"]]},
						{"name": "sumber_air", "cols": [{"n": "id_sumber", "pk": true}, {"n": "nama"}, {"n": "id_lokasi", "fk": true}], "rows": [["SA-01", "Mata Air Tujuh", "L-03"], ["SA-02", "Sungai Biru", "L-01"], ["SA-03", "Sumur Tua", "L-02"]]}
					],
					"links": [{"a": "sumber_air.id_lokasi", "b": "lokasi.id_lokasi", "card": "N:1"}]
				},
				"explain": "Pada relasi satu ke banyak, foreign key diletakkan di sisi 'banyak' untuk merujuk primary key tabel induk tanpa menduplikasi data."
			},
			{
				"id": "hutan-3", "title": "Detektif Integritas Data", "type": "db_rescue",
				"pool_id": "hutan-3", "auto_close": true,
				"prompt": "Ketuk 3 sel yang melanggar aturan basis data (PK kembar/NULL, FK tak terdaftar, atau domain nilai salah)!",
				"lesson": {"text": "Integritas basis data menjaga tiga aturan: PK wajib unik & terisi (integritas entitas), FK wajib terdaftar di tabel induk (integritas referensial), dan nilai kolom harus sesuai tipe/batasnya (integritas domain)."},
				"explain": "Menolak PK duplikat/NULL, FK yatim, dan tipe nilai salah menjaga basis data tetap konsisten dan dapat dipercaya."
			},
			{
				"id": "hutan-4", "title": "Katup Saringan Pompa", "type": "db_valve",
				"pool_id": "hutan-4", "auto_close": true, "final": true,
				"prompt": "Putar katup atribut, tuas logika DAN/ATAU, serta katup ambang angka agar hanya sampel sasaran yang masuk ke tangki!",
				"lesson": {"text": "Penyaringan data memakai operator perbandingan (<, >, =) dan logika: DAN (AND) mewajibkan semua syarat benar sekaligus, sedangkan ATAU (OR) meloloskan data bila salah satu syarat benar."},
				"explain": "Penyaringan logika DAN (seri) mempersempit hasil pada irisan dua syarat, sedangkan ATAU (paralel) menggabungkan data yang memenuhi salah satu syarat."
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
				"dialog": [
					"Empat mesin di lantai pabrik berhenti bekerja: Panel Proses, Ruang Kendali RAM, Mesin Utama yang macet saling tunggu, dan Ban Berjalan Jadwal Lini.",
					"Kalau ingin tahu konsep dasarnya, bicaralah dengan Teknisi Mesin. Setelah itu periksa keempat mesin bertanda tanya di sekitar pabrik!"
				]},
			{"id": "mandor", "name": "Mandor Pabrik", "role": "Pengawas lantai", "sprite": "characters_idle/03_pedagang", "x": 29, "y": 15, "action": "info",
				"story": [
					"Aku mencatat setiap mesin yang berhenti, satu per satu.",
					"Laporan itu tidak berguna kalau tidak ada yang membaca.",
				],
				"dialog": [
					"Setiap mesin di sini punya konsol kendali visual sendiri supaya mudah dioperasikan.",
					"Dekati Panel Proses, Ruang Kendali, Mesin Utama, atau Jadwal Lini yang bertanda tanya untuk menyalakannya kembali."
				]},
		],
		"req_badge": "nature", "req_clear": "",
		"intro": [
			"Jejak cap waktu 00:00:00 yang kamu temukan di hutan memang berasal dari sini! Tepat tengah malam itu, sebuah proses asing membajak RAM pabrik dan mengunci mesin filtrasi dalam deadlock.",
			"Hidupkan kembali keempat konsol kendali di lantai pabrik agar kita bisa menangkap proses bayangan tersebut — temui aku kapan saja untuk ringkasan Sistem Operasi."
		],
		"objects": [
			{"id": "pabrik-panel", "label": "Panel Proses", "x": 8, "y": 7, "challenge": "pabrik-1", "icon": "pabrik_panel",
				"text": [
					"Panel ini mengatur perpindahan robot tugas di empat Ruang Keadaan Proses (READY, RUNNING, WAITING, dan TERMINATED).",
					"Baca situasi robot di layar, lalu klik ruang tujuan tempat robot harus berpindah!"
				]},
			{"id": "pabrik-kendali", "label": "Ruang Kendali", "x": 24, "y": 9, "challenge": "pabrik-2", "icon": "pabrik_ram",
				"text": [
					"Motherboard di Ruang Kendali memiliki empat slot memori RAM dengan ukuran berbeda-beda.",
					"Pasang kartrid program baru ke slot RAM yang kosong dan ukurannya mencukupi sesuai petunjuk!"
				]},
			{"id": "pabrik-mesin", "label": "Mesin Utama", "x": 14, "y": 16, "challenge": "pabrik-3", "icon": "pabrik_mesin",
				"text": [
					"Roda gigi Mesin Utama membeku karena dua robot saling menunggu alat yang sedang dipegang temannya (Deadlock).",
					"Pilih robot yang sedang macet dengan progres kerja paling kecil untuk mengalah melepas alatnya dulu!"
				]},
			{"id": "pabrik-jadwal", "label": "Jadwal Lini", "x": 31, "y": 13, "challenge": "pabrik-4", "icon": "pabrik_jadwal",
				"text": [
					"Tiga peti tugas menunggu di atas Ban Berjalan menuju Inti CPU.",
					"Klik ketiga peti secara berurutan sesuai aturan prioritas atau waktu tercepat yang diminta!"
				]},
		],
		"challenges": [
			{
				"id": "pabrik-1", "title": "Ruang Keadaan Proses", "type": "os_state",
				"pool_id": "pabrik-1", "auto_close": true,
				"prompt": "Pindahkan kapsul robot ke Ruang Keadaan Proses yang sesuai dengan situasinya!",
				"lesson": {"text": "Empat keadaan utama proses: READY (siap & antre CPU), RUNNING (sedang dikerjakan CPU), WAITING (menunggu alat I/O), dan TERMINATED (tugas selesai)."},
				"explain": "Proses berpindah antara READY, RUNNING, WAITING, dan TERMINATED sesuai aktivitas CPU dan perangkat I/O."
			},
			{
				"id": "pabrik-2", "title": "Slot Memori RAM", "type": "os_memory",
				"pool_id": "pabrik-2", "auto_close": true,
				"prompt": "Pasang kartrid program ke slot RAM kosong yang cukup muat sesuai aturan alokasi!",
				"lesson": {"text": "Alokasi memori RAM memilih slot kosong yang cukup besar: First-Fit memilih slot pertama dari kiri yang muat, sedangkan Best-Fit memilih slot yang sisa ruangnya paling hemat."},
				"explain": "Sistem operasi hanya dapat menaruh program pada slot RAM yang berstatus kosong dan kapasitasnya mencukupi."
			},
			{
				"id": "pabrik-3", "title": "Pemutus Macet Deadlock", "type": "os_deadlock",
				"pool_id": "pabrik-3", "auto_close": true,
				"prompt": "Pilih 1 robot yang sedang MACET dengan progres paling kecil untuk melepas alatnya dulu!",
				"lesson": {"text": "Deadlock terjadi saat dua proses saling memegang sumber daya dan menunggu sumber daya milik proses lain. Salah satu cara memutusnya adalah menunda proses macet yang progresnya paling kecil."},
				"explain": "Memutus siklus tunggu pada proses berprogres kecil membebaskan sumber daya tanpa membuang pekerjaan proses yang hampir tuntas."
			},
			{
				"id": "pabrik-4", "title": "Ban Berjalan CPU", "type": "os_conveyor",
				"pool_id": "pabrik-4", "auto_close": true, "final": true,
				"prompt": "Masukkan 3 peti tugas ke Ban Berjalan CPU sesuai urutan penjadwalan yang diminta!",
				"lesson": {"text": "Penjadwal CPU mengatur giliran tugas: SJF mendahulukan tugas berdurasi terpendek, Prioritas mendahulukan tugas darurat, dan FCFS mengikuti urutan kedatangan."},
				"explain": "Penjadwalan CPU yang tepat menjaga antrean tetap lancar dan memastikan tugas penting segera tertangani."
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
				"dialog": [
					"Setiap artefak di candi ini menguji ilmu kriptografi nyata: enkripsi biner XOR di Prasasti, cakram Caesar di Meja Sandi, cipher Vigenère di Relief, algoritma asimetris RSA di Gapura, serta audit SHA-256, HMAC, dan TLS di Sumur Pesan.",
					"Pelajari dulu konsepnya dari Penjaga Arsip, lalu selesaikan kelima artefak bertanda tanya di pelataran candi."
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
			"Paket bersandi dari memori pabrik membawamu ke tempat yang tepat. Di bawah Candi Kuno ini tersembunyi stasiun relay kriptografi peninggalan perancang jaringan air Terra.",
			"Buka kelima segel sandi — dari gerbang XOR, cakram Caesar, relief Vigenère, kunci RSA, hingga audit protokol di sumur pesan — untuk menyingkap isi protokol darurat mereka."
		],
		"objects": [
			{"id": "candi-prasasti", "label": "Prasasti Tua", "x": 4, "y": 8, "challenge": "candi-1", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [32, 0, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Prasasti ini menyimpan gerbang logika enkripsi simetris Bitwise XOR 8-bit (Plaintext ⊕ Key = Ciphertext).",
					"Susun 8 bit hasil operasi XOR dengan aturan: bit yang SAMA menghasilkan 0, sedangkan bit yang BEDA menghasilkan 1!"
				]},
			{"id": "candi-meja", "label": "Meja Sandi", "x": 35, "y": 8, "challenge": "candi-2", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [96, 64, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Di meja ini tersisa cakram sandi Caesar dan potongan pesan yang sudah dienkripsi.",
					"Putar cakram dalam sampai pesan rahasianya terbaca jelas."
				]},
			{"id": "candi-relief", "label": "Relief Sandi", "x": 4, "y": 19, "challenge": "candi-3", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [32, 96, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Relief ini menjalankan cipher polialfabetik Vigenère menggunakan kata kunci huruf (A=0 sampai Z=25).",
					"Enkripsi menggeser maju C = (P + K) mod 26, sedangkan dekripsi menggeser mundur P = (C - K) mod 26!"
				]},
			{"id": "candi-gapura", "label": "Gapura Terkunci", "x": 35, "y": 14, "challenge": "candi-4", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [64, 32, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Gapura ini menguji algoritma kriptografi kunci publik RSA: mulai dari prima p & q, modulus n, totient φ(n), hingga C = M^e mod n dan M = C^d mod n.",
					"Lengkapi Tahap 1 dan Tahap 2 perhitungan atau arsitektur RSA dengan kartu yang tepat!"
				]},
			{"id": "candi-sumur", "label": "Sumur Pesan", "x": 27, "y": 20, "challenge": "candi-5", "icon": "sign", "sheet": "temple_spritesheet_32.png", "region": [160, 0, 32, 32], "sprite_scale": 3.0,
				"text": [
					"Konsol di Sumur Pesan mengaudit protokol kriptografi modern: SHA-256, HMAC, Argon2 + Salt, Nonce/IV AES-GCM, serta sertifikat TLS/HTTPS.",
					"Pindai keempat kandidat paket dan pilih satu-satunya konfigurasi yang benar-benar aman secara kriptografis!"
				]},
		],
		"challenges": [
			{
				"id": "candi-1", "title": "Enkripsi Bitwise XOR 8-Bit", "type": "cr_rune",
				"pool_id": "candi-1", "auto_close": true,
				"prompt": "Hitung hasil operasi enkripsi/dekripsi biner XOR (⊕) pada ke-8 bit!",
				"lesson": {"text": "Cipher modern (Stream Cipher, One-Time Pad, AES AddRoundKey) memakai operasi XOR: bit sama menghasilkan 0, bit berbeda menghasilkan 1, dan (P ⊕ K) ⊕ K = P."},
				"explain": "Operasi XOR bersifat simetris dan reversibel dengan kunci yang sama: C = P ⊕ K dan P = C ⊕ K."
			},
			{
				"id": "candi-2", "title": "Memutar Cakram", "type": "wheel",
				"prompt": "Dekripsi teks sandi pada prasasti dengan memutar cakram ke arah yang benar.",
				"lesson": {"text": "Untuk membalik sandi yang digeser ke depan, putar cakram ke arah sebaliknya.", "prompt": "Simulasi: ciphertext U berubah menjadi R dengan cara apa?", "options": ["Geser 3 ke belakang", "Geser 3 ke depan", "Urutkan alfabet acak"], "answer": 0, "success": "Arah pembalikan benar. Pecahkan ciphertext prasasti.", "wrong": "U harus mundur tiga langkah menjadi R."},
				"data": {"title": "Gembok Candi", "cipher": "UHELUWK", "answer": "REBIRTH", "hint": "Putar cakram ke belakang hingga terbaca REBIRTH.", "start_key": 0}, "answer_shift": 3,
				"explain": "Dengan pergeseran 3 ke belakang, U→R, H→E, E→B, L→I, U→R, W→T, K→H, sehingga terbaca REBIRTH."
			},
			{
				"id": "candi-3", "title": "Enkripsi & Dekripsi Vigenère", "type": "cr_totem",
				"pool_id": "candi-3", "auto_close": true,
				"prompt": "Enkripsikan atau dekripsikan teks 4 huruf memakai kata kunci Vigenère (A=0..Z=25)!",
				"lesson": {"text": "Cipher Vigenère mengenkripsi dengan C = (P + K) mod 26 dan mendekripsi dengan P = (C - K) mod 26 memakai indeks huruf kunci A=0 sampai Z=25."},
				"explain": "Pergeseran berbeda di tiap posisi menyamarkan pola frekuensi huruf yang masih terlihat pada Caesar cipher."
			},
			{
				"id": "candi-4", "title": "Algoritma Asimetris RSA", "type": "cr_vault",
				"pool_id": "candi-4", "auto_close": true,
				"prompt": "Lengkapi kedua tahap perhitungan dan arsitektur kriptografi kunci publik RSA!",
				"lesson": {"text": "RSA memakai dua prima p dan q: n = p×q, φ(n) = (p-1)(q-1), (e×d) mod φ(n) = 1, enkripsi C = M^e mod n, dan dekripsi M = C^d mod n."},
				"explain": "Keamanan RSA bertumpu pada sulitnya memfaktorkan modulus n kembali menjadi bilangan prima p dan q."
			},
			{
				"id": "candi-5", "title": "Audit Protokol Kriptografi", "type": "cr_hash",
				"pool_id": "candi-5", "auto_close": true, "final": true,
				"prompt": "Audit keempat paket/skema dan pilih konfigurasi kriptografi yang aman dan valid!",
				"lesson": {"text": "Keamanan modern menggabungkan cipher kuat (AES-GCM/ChaCha20 dengan Nonce unik), hash bebas kolisi (SHA-256), password salting (Argon2/bcrypt), HMAC, dan sertifikat CA pada TLS."},
				"explain": "Sistem hanya aman apabila algoritma, manajemen kunci/IV/salt, serta verifikasi integritas dan sertifikatnya diterapkan dengan tepat."
			}
		]
	},
	{
		"id": "danau", "name": "Danau Citra", "material": "Internet of Things",
		"desc": "Kawasan riset tepi danau yang luas. Rakit unit IoT baru dan buktikan kondisi air sebenarnya.",
		"badge": "aqua", "badge_name": "Aqua Signal Core",
		"npc_name": "Inventor", "npc_role": "Perakit perangkat", "npc_sprite": "inventor",
		"npcs": [
			{"id": "inventor", "name": "Inventor", "role": "Pengajar Internet of Things", "sprite": "characters_idle/09_tukang_kayu", "x": 34, "y": 7, "action": "materi",
				"story": [
					"Seluruh sensor lama di danau ini padam serentak tiga malam lalu akibat sinyal karantina palsu.",
					"Selama tidak ada telemetri baru yang mengudara, sistem pusat mengira Danau Citra sudah mati total."
				]},
			{"id": "teknisi_sensor", "name": "Teknisi Sensor", "role": "Kalibrasi alat & jaringan", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 45, "y": 20, "action": "info",
				"story": [
					"Aku menjaga plaza telemetri timur sambil menunggu perangkat pengganti selesai dirakit.",
					"Tanpa kalibrasi presisi dan topik MQTT yang selaras, laporan kita akan ditolak server pusat."
				],
				"dialog": [
					"Pastikan keempat komponen IoT dari toko Kota Unggul sudah kamu rakit di Stasiun Perakitan IoT di pelataran bengkel utara!",
					"Begitu unitmu menyala, seberangi jembatan kayu ke Pulau Dermaga Sensor, lalu pulihkan Katup Pipa, Menara Gateway, dan Pos Dasbor."
				]},
			{"id": "nelayan", "name": "Nelayan Danau", "role": "Warga danau", "sprite": "characters_idle/10_nelayan", "x": 30, "y": 21, "action": "info",
				"story": [
					"Lihatlah permukaan air di teluk selatan ini — ikan-ikan sudah mulai kembali sejak pagi tadi.",
					"Mustahil air danau ini seburuk angka darurat yang disiarkan alarm pusat!"
				],
				"dialog": [
					"Kami butuh alat pemantau baru dari keempat komponen toko Kota Unggul untuk membuktikan bahwa danau ini masih sehat.",
					"Mulailah dari Stasiun Perakitan IoT di utara, lalu uji keempat stasiun lapangan dari pulau dermaga sampai bukit pemancar timur."
				]},
		],
		"req_badge": "cipher", "req_clear": "",
		"intro": [
			"Dokumen protokol REBIRTH dari candi menjelaskan semuanya: karena sensor Danau Citra padam, pusat mengira ekosistem runtuh dan mengunci seluruh jaringan air!",
			"Pastikan kamu membawa 4 komponen IoT dari toko Kota Unggul, rakit lebih dulu di Stasiun Perakitan IoT di pelataran utara, lalu aktifkan keempat stasiun tepi danau!"
		],
		"objects": [
			{"id": "danau-rakit", "label": "Stasiun Perakitan IoT", "x": 38, "y": 7, "challenge": "danau-1", "icon": "danau_rakit", "assembly_station": true,
				"text": [
					"Meja kerja khusus di pelataran bengkel utara untuk merakit 4 komponen IoT dari toko Kota Unggul menjadi unit pemantau air baru.",
					"Pasang keempat modul pada papan rangkaian dan hubungkan jalur kabelnya untuk membuka seluruh stasiun lapangan Danau Citra!"
				]},
			{"id": "danau-dermaga", "label": "Dermaga Sensor", "x": 13, "y": 14, "challenge": "danau-2", "icon": "danau_dermaga", "requires_challenge": "danau-1",
				"text": [
					"Unit akuisisi di Pulau Dermaga Sensor tengah danau membutuhkan kalibrasi offset larutan buffer serta setelan resolusi ADC & sampling Nyquist.",
					"Kalibrasikan sensor dengan presisi untuk membuktikan kualitas air danau yang sesungguhnya!"
				]},
			{"id": "danau-pipa", "label": "Katup Pipa Otomatis", "x": 39, "y": 23, "challenge": "danau-3", "icon": "danau_pipa", "requires_challenge": "danau-1",
				"text": [
					"Saluran pipa di teras selatan membutuhkan kendali lokal agar tidak lagi bisa ditutup sepihak oleh sinyal jarak jauh yang terlambat.",
					"Konfigurasikan komputasi Edge vs Cloud, perangkat aktuator, dan pita histeresis agar katup bekerja stabil!"
				]},
			{"id": "danau-menara", "label": "Menara Gateway", "x": 51, "y": 7, "challenge": "danau-4", "icon": "danau_menara", "requires_challenge": "danau-1",
				"text": [
					"Menara komunikasi di anjungan timur-utara menghubungkan node danau ke Broker MQTT pusat.",
					"Rutekan protokol radio/gateway (LoRa, Zigbee, WiFi), transport, dan struktur topik MQTT untuk melacak asal perintah karantina!"
				]},
			{"id": "danau-pos", "label": "Pos Dasbor", "x": 49, "y": 20, "challenge": "danau-5", "icon": "danau_pos", "requires_challenge": "danau-1",
				"text": [
					"Kios komando di plaza tenggara memadukan grafik Time-Series kualitas air, anggaran daya baterai, bandwidth, dan keamanan firmware OTA.",
					"Analisis anomali Time-Series dan kunci pengamanan perangkat sebelum kita menembus The Source!"
				]},
		],
		"challenges": [
			{
				"id": "danau-1", "title": "Stasiun Perakitan Perangkat IoT", "type": "iot_bench",
				"pool_id": "danau-1", "auto_close": true, "requires_components": true,
				"prompt": "Pasang keempat komponen dari toko ke kotak fungsi yang tepat pada alat pemantau air!",
				"lesson": {"text": "Empat komponen inti alat IoT: Sumber Daya menghidupkan perangkat, Papan & Jumper menghubungkan jalur kabel, Sensor pH membaca kondisi air, dan Mikrokontroler WiFi mengolah serta mengirim data."},
				"explain": "Keempat komponen inti bekerja berurutan: Sumber Daya memberi listrik, Papan menyambung kabel, Sensor membaca air, dan Mikrokontroler mengirim data lewat WiFi."
			},
			{
				"id": "danau-2", "title": "Kalibrasi Sensor & Akuisisi ADC", "type": "iot_calib",
				"pool_id": "danau-2", "auto_close": true,
				"prompt": "Setel offset kalibrasi sensor terhadap larutan acuan serta konfigurasi ADC & sampling Nyquist!",
				"lesson": {"text": "Kalibrasi menekan galat sistematis dengan menyelaraskan bacaan terhadap acuan. ADC mengubah tegangan kontinu menjadi 2^N tingkat digital, dengan laju sampling minimal 2× frekuensi maksimum (Nyquist)."},
				"explain": "Tanpa kalibrasi offset dan pencuplikan ADC yang memenuhi syarat Nyquist, data digital yang dikirim ke jaringan tidak mencerminkan kondisi air sebenarnya."
			},
			{
				"id": "danau-3", "title": "Kontrol Edge, Aktuator & Histeresis", "type": "iot_edge",
				"pool_id": "danau-3", "auto_close": true,
				"prompt": "Konfigurasikan komputasi Edge/Cloud, komponen aktuator, dan pita histeresis pada katup pipa!",
				"lesson": {"text": "Keputusan darurat berlatensi rendah dijalankan di Edge menggunakan Aktuator (solenoid, servo, relay), dilengkapi histeresis (jarak ambang aktif & reset) agar tidak berkedip saat nilai berosilasi."},
				"explain": "Edge computing menjamin respons instan di dekat sumber data, sedangkan analitik historis lintas banyak lokasi lebih ekonomis dijalankan di Cloud."
			},
			{
				"id": "danau-4", "title": "Jaringan Nirkabel, Gateway & MQTT", "type": "iot_mqtt",
				"pool_id": "danau-4", "auto_close": true,
				"prompt": "Rutekan link radio/gateway, transport protokol, dan sintaks topik Broker MQTT!",
				"lesson": {"text": "LoRa cocok untuk jarak jauh hemat daya, Zigbee untuk mesh lokal, WiFi untuk throughput tinggi, CoAP berjalan di atas UDP, dan MQTT berjalan di atas TCP lewat Broker dengan topik berpemisah '/' (wildcard '+' dan '#')."},
				"explain": "Pemilihan teknologi radio, gateway penerjemah protokol, tingkat QoS/Retained, serta hierarki topik MQTT menentukan keandalan distribusi data IoT."
			},
			{
				"id": "danau-5", "title": "Dasbor Time-Series, Daya & Keamanan OTA", "type": "iot_dash",
				"pool_id": "danau-5", "auto_close": true, "final": true,
				"prompt": "Tandai titik kejadian pada grafik Time-Series dan pilih kalkulasi/mitigasi sistem IoT!",
				"lesson": {"text": "Data Time-Series mencatat nilai bersama waktu; umur baterai = mAh ÷ mA (dihemat Deep Sleep); laju bit = (Byte×8) ÷ detik; dan keamanan IoT menuntut penggantian password default, TLS, serta verifikasi signature & partisi A/B pada OTA."},
				"explain": "Pemantauan IoT yang andal memadukan analisis time-series, penghematan energi & bandwidth, serta pengamanan perangkat dari ujung ke cloud."
			}
		]
	},
	{
		"id": "source", "name": "The Source", "material": "Integrasi 4 Bidang",
		"desc": "Final dungeon. Semua yang kamu pelajari diuji sekaligus, lalu post-test dikerjakan di sini.",
		"badge": "", "badge_name": "",
		"npc_name": "Guardian", "npc_role": "Penjaga sumber", "npc_sprite": "guardian",
		"npcs": [
			{"id": "guardian", "name": "Guardian", "role": "Pengajar materi akhir", "sprite": "characters_idle/01_penjaga_keamanan", "x": 19, "y": 10, "action": "materi",
				"story": [
					"Aku menjaga inti sumber sejak generasi sebelumnya.",
					"Hanya yang memahami seluruh materi boleh lewat.",
				]},
			{"id": "analis", "name": "Penjaga Sumber", "role": "Analis akhir", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 15, "y": 10, "action": "info",
				"story": [
					"Aku memeriksa data dari semua wilayah, satu per satu.",
					"Polanya sama: kesalahan kecil yang dibiarkan menumpuk.",
				],
				"dialog": [
					"Di sumber ini semua materi bertemu: data, proses, sandi, dan perangkat.",
					"Periksa keempat monumen di sayap pelataran ini sebelum menyegel gerbang sintesis."
				]},
			{"id": "peneliti", "name": "Peneliti Lingkungan", "role": "Peneliti", "sprite": "characters_idle/07_peneliti_lingkungan", "x": 24, "y": 10, "action": "info",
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
			"Selamat datang di jantung The Source, Auditor. Inti pengawas ini terjebak protokol karantina REBIRTH akibat empat kegagalan sistem yang saling mengunci.",
			"Lumpuhkan keempat segel monumen di anjungan sayap — Basis Data, Sistem Operasi, Kriptografi, dan Gerbang Sintesis — sebelum mengambil keputusan terakhir bagi Terra!"
		],
		"boss": {"name": "The Source", "hp": 4},
		"objects": [
			{"id": "source-pilar", "label": "Pilar Basis Data", "x": 7, "y": 6, "challenge": "source-1", "icon": "source_data",
				"text": [
					"Pilar kristal biru di anjungan barat-laut menyimpan tabel rekaman seluruh wilayah.",
					"Susun blok klausa SQL yang tepat pada konsol untuk menyaring dan mengelompokkan data."
				]},
			{"id": "source-inti", "label": "Inti Sistem", "x": 32, "y": 6, "challenge": "source-2", "icon": "source_sistem",
				"text": [
					"Reaktor sistem operasi di anjungan timur-laut mengatur jadwal proses dan memori inti.",
					"Pasangkan objek proses atau memori yang terganggu dengan tindakan kernel yang tepat."
				]},
			{"id": "source-altar", "label": "Altar Sandi", "x": 7, "y": 13, "challenge": "source-3", "icon": "source_sandi",
				"text": [
					"Altar kriptografi di anjungan barat-daya menyegel jalur komunikasi dengan kunci dan protokol.",
					"Hitung parameter angka kuncinya dan pilih mekanisme pengaman yang melindungi pesan."
				]},
			{"id": "source-gerbang", "label": "Gerbang Sintesis", "x": 32, "y": 13, "challenge": "source-4", "icon": "source_gerbang",
				"text": [
					"Gerbang sintesis di anjungan tenggara memadukan perangkat IoT, sandi jaringan, OS, dan basis data.",
					"Temukan simpul sumber masalah pada pipa sistem lalu jalankan modul perbaikannya."
				]},
		],
		"challenges": [
			{
				"id": "source-1", "title": "Pilar Basis Data", "type": "src_sql",
				"pool_id": "source-1", "auto_close": true,
				"prompt": "Susun 3 blok klausa SQL sesuai tabel contoh untuk memulihkan arsip The Source!",
				"lesson": {"text": "WHERE menyaring baris sebelum pengelompokan, GROUP BY mengelompokkan baris, HAVING menyaring hasil fungsi agregat (AVG/COUNT/SUM), dan JOIN menghubungkan tabel lewat kunci relasi."},
				"explain": "Ketepatan urutan dan fungsi klausa SQL memastikan laporan lintas wilayah bebas dari galat agregasi maupun kehilangan relasi."
			},
			{
				"id": "source-2", "title": "Inti Sistem Operasi", "type": "src_os",
				"pool_id": "source-2", "auto_close": true,
				"prompt": "Pilih proses atau blok memori sasaran di kiri beserta tindakan Kernel OS di kanan!",
				"lesson": {"text": "Kernel OS menangani deadlock lewat preemption & urutan kunci seragam, starvation lewat aging, race condition lewat Mutex, context switch lewat PCB, serta thrashing dengan membatasi multiprogramming."},
				"explain": "Manajemen proses, sinkronisasi, dan memori virtual yang disiplin menjaga server pusat tetap responsif mengolah arus data."
			},
			{
				"id": "source-3", "title": "Altar Kriptografi", "type": "src_crypto",
				"pool_id": "source-3", "auto_close": true,
				"prompt": "Setel parameter kunci pada kenop altar dan pilih protokol keamanan yang tepat!",
				"lesson": {"text": "Keamanan modern memadukan perhitungan matematis cipher/hash (RSA, XOR, Vigenere, SHA-256) dengan protokol yang tepat: TLS untuk kanal, HMAC/Signature untuk keaslian, dan slow-hash + Salt untuk password."},
				"explain": "Parameter kunci yang akurat dan protokol kriptografi yang tepat mencegah penyadapan maupun pemalsuan perintah di jaringan Terra."
			},
			{
				"id": "source-4", "title": "Gerbang Sintesis Akhir", "type": "src_nexus",
				"pool_id": "source-4", "auto_close": true, "final": true,
				"prompt": "Diagnosis simpul tahap yang bermasalah pada pipa 4-bidang dan pilih tindakan perbaikannya!",
				"lesson": {"text": "Sistem terintegrasi menghubungkan 4 lapis: akuisisi & kontrol Edge IoT, pengamanan jaringan & MQTT/TLS, eksekusi proses & memori OS server, serta integritas skema & query Basis Data SQL."},
				"explain": "Kemampuan melacak akar masalah lintas perangkat IoT, jaringan bersandi, sistem operasi, hingga basis data menyempurnakan pemulihan The Source."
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
