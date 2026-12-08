## Bank puzzle (40 soal: 10 per materi) — dipakai quest puzzle di tiap wilayah.
## Dua ragam: "order" (mengurutkan langkah/sintaks) dan "fill" (isi bagian rumpang).
## Pemilihan puzzle dilakukan acak oleh Game.bank_puzzle(), bukan di berkas ini.
const PUZZLES := {
	"Basis Data": [
		{
			"id": "bd-p01",
			"type": "order",
			"prompt": "Urutkan bagian-bagian untuk membuat tabel sumber_air.",
			"steps": [
				"Tentukan nama tabel: sumber_air",
				"Tentukan kolom beserta tipe datanya",
				"Tetapkan PRIMARY KEY pada kolom id_sumber",
				"Tambahkan FOREIGN KEY id_lokasi ke tabel lokasi"
			],
			"explain": "Tabel dibuat dari kerangka (nama dan kolom) sebelum kunci dan relasi ditetapkan."
		},
		{
			"id": "bd-p02",
			"type": "order",
			"prompt": "Urutkan klausa query SQL untuk mengambil data dari sumber_air dan lokasi.",
			"steps": [
				"SELECT kolom yang ingin ditampilkan",
				"FROM sumber_air",
				"JOIN lokasi ON sumber_air.id_lokasi = lokasi.id_lokasi",
				"WHERE kondisi"
			],
			"explain": "Urutan penulisan query adalah SELECT, FROM, JOIN, lalu WHERE."
		},
		{
			"id": "bd-p03",
			"type": "order",
			"prompt": "Urutkan langkah untuk memisahkan data yang berulang ke tabel lain.",
			"steps": [
				"Temukan kelompok data yang berulang",
				"Pisahkan data berulang ke tabel baru",
				"Hubungkan kedua tabel dengan kunci asing",
				"Periksa ulang hasil penggabungan"
			],
			"explain": "Normalisasi memindahkan data berulang ke tabel sendiri lalu menghubungkannya lewat kunci."
		},
		{
			"id": "bd-p04",
			"type": "order",
			"prompt": "Urutkan langkah mencadangkan basis data dan memastikan cadangannya bisa dipakai.",
			"steps": [
				"Hentikan penulisan data sementara",
				"Ekspor seluruh basis data",
				"Simpan salinan di tempat terpisah",
				"Uji pemulihan dari salinan"
			],
			"explain": "Cadangan baru sah bila sudah diuji bisa dipulihkan."
		},
		{
			"id": "bd-p05",
			"type": "order",
			"prompt": "Urutkan klausa query SQL untuk menghitung sumber_air per id_lokasi dan menyaring hasilnya.",
			"steps": [
				"SELECT id_lokasi, COUNT(*)",
				"FROM sumber_air",
				"GROUP BY id_lokasi",
				"HAVING COUNT(*) > 1"
			],
			"explain": "Urutan penulisan query agregat adalah SELECT, FROM, GROUP BY, lalu HAVING."
		},
		{
			"id": "bd-p06",
			"type": "fill",
			"prompt": "Isi bagian kosong agar query memilih baris dengan ph kurang dari 6.5.",
			"code": "SELECT nama FROM sumber_air WHERE ph ___ 6.5",
			"accept": [
				"<"
			],
			"explain": "Tanda < memilih baris dengan pH di bawah 6,5."
		},
		{
			"id": "bd-p07",
			"type": "fill",
			"prompt": "Isi kata kunci JOIN yang hilang pada query ini.",
			"code": "SELECT s.nama, l.nama FROM sumber_air s ___ lokasi l ON s.id_lokasi = l.id",
			"accept": [
				"join",
				"inner join"
			],
			"explain": "JOIN menggabungkan baris dua tabel berdasarkan kunci yang sama."
		},
		{
			"id": "bd-p08",
			"type": "fill",
			"prompt": "Isi jenis kunci untuk membuat id_sumber unik dan tidak boleh kosong.",
			"code": "kolom id_sumber ditetapkan sebagai ___",
			"accept": [
				"primary key",
				"primary_key",
				"pk"
			],
			"explain": "PRIMARY KEY tidak boleh kembar dan tidak boleh kosong."
		},
		{
			"id": "bd-p09",
			"type": "fill",
			"prompt": "Isi klausa untuk mengelompokkan sumber_air berdasarkan id_lokasi.",
			"code": "SELECT id_lokasi, COUNT(*) FROM sumber_air ___ id_lokasi",
			"accept": [
				"group by"
			],
			"explain": "GROUP BY mengelompokkan baris sebelum dihitung."
		},
		{
			"id": "bd-p10",
			"type": "fill",
			"prompt": "Isi perintah SQL untuk menambahkan satu baris ke tabel sumber_air.",
			"code": "___ INTO sumber_air (nama, ph) VALUES ('Mata Air 7', 6.1)",
			"accept": [
				"insert",
				"insert into"
			],
			"explain": "INSERT INTO menambahkan baris baru ke tabel."
		}
	],
	"Sistem Operasi": [
		{
			"id": "so-p01",
			"type": "order",
			"prompt": "Urutkan keadaan proses dari baru dibuat sampai menunggu I/O.",
			"steps": [
				"Proses dibuat dan masuk antrean ready",
				"Dispatcher memilih proses",
				"Proses berjalan di CPU",
				"Proses meminta I/O dan masuk waiting"
			],
			"explain": "Urutan baku: New, Ready, Running, lalu Waiting bila menunggu I/O."
		},
		{
			"id": "so-p02",
			"type": "order",
			"prompt": "Urutkan langkah saat CPU beralih dari satu proses ke proses lain.",
			"steps": [
				"Simpan keadaan proses yang sedang berjalan",
				"Pilih proses berikutnya dari antrean ready",
				"Muat keadaan proses baru",
				"Lanjutkan eksekusi proses baru"
			],
			"explain": "Context switch menyimpan keadaan lama sebelum memuat keadaan baru."
		},
		{
			"id": "so-p03",
			"type": "order",
			"prompt": "Urutkan langkah untuk menangani deadlock dengan menghentikan salah satu proses.",
			"steps": [
				"Deteksi adanya siklus tunggu",
				"Pilih satu proses sebagai korban",
				"Batalkan proses korban",
				"Lepaskan sumber daya yang dipegangnya"
			],
			"explain": "Deadlock dipecah dengan membatalkan satu proses agar sumber daya kembali bebas."
		},
		{
			"id": "so-p04",
			"type": "order",
			"prompt": "Urutkan tahap komputer mulai dinyalakan sampai layanan sistem siap.",
			"steps": [
				"Perangkat dinyalakan",
				"Firmware menjalankan pemeriksaan awal",
				"Kernel dimuat ke memori",
				"Layanan sistem dijalankan"
			],
			"explain": "Firmware berjalan sebelum kernel, lalu layanan sistem menyala terakhir."
		},
		{
			"id": "so-p05",
			"type": "order",
			"prompt": "Urutkan langkah memasang dan menguji driver perangkat.",
			"steps": [
				"Kenali perangkat yang terpasang",
				"Pasang paket driver",
				"Muat driver ke kernel",
				"Uji perangkat bekerja"
			],
			"explain": "Driver harus dikenali, dipasang, dimuat, lalu diuji."
		},
		{
			"id": "so-p06",
			"type": "fill",
			"prompt": "Isi perintah Linux untuk menampilkan daftar proses.",
			"code": "___ aux",
			"accept": [
				"ps"
			],
			"explain": "ps menampilkan daftar proses yang sedang berjalan."
		},
		{
			"id": "so-p07",
			"type": "fill",
			"prompt": "Isi keadaan proses yang sedang menunggu operasi I/O selesai.",
			"code": "Proses yang menunggu I/O berada pada keadaan ___",
			"accept": [
				"waiting",
				"blocked"
			],
			"explain": "Proses di keadaan waiting tidak dapat memakai CPU sampai I/O selesai."
		},
		{
			"id": "so-p08",
			"type": "fill",
			"prompt": "Isi nama antrean tempat proses menunggu giliran CPU.",
			"code": "Dispatcher memilih proses dari antrean ___",
			"accept": [
				"ready"
			],
			"explain": "Hanya proses di antrean ready yang boleh dipilih dispatcher."
		},
		{
			"id": "so-p09",
			"type": "fill",
			"prompt": "Isi perintah untuk mengirim sinyal ke proses dengan PID 1234.",
			"code": "___ 1234",
			"accept": [
				"kill"
			],
			"explain": "kill mengirim sinyal ke proses berdasarkan PID."
		},
		{
			"id": "so-p10",
			"type": "fill",
			"prompt": "Isi istilah untuk program yang sedang dijalankan.",
			"code": "Program yang sedang dieksekusi sistem operasi disebut ___",
			"accept": [
				"proses",
				"process"
			],
			"explain": "Proses adalah program yang sudah dimuat dan sedang dijalankan."
		}
	],
	"Kriptografi": [
		{
			"id": "kr-p01",
			"type": "order",
			"prompt": "Urutkan langkah mengenkripsi teks dengan sandi Caesar.",
			"steps": [
				"Tentukan teks asli",
				"Tentukan besar pergeseran",
				"Geser setiap huruf sebesar pergeseran",
				"Simpan teks sandi"
			],
			"explain": "Sandi Caesar menggeser setiap huruf dengan besar pergeseran yang sama."
		},
		{
			"id": "kr-p02",
			"type": "order",
			"prompt": "Urutkan langkah mengembalikan teks Caesar ke teks aslinya.",
			"steps": [
				"Terima teks sandi",
				"Gunakan besar pergeseran yang sama",
				"Geser huruf ke arah sebaliknya",
				"Baca teks aslinya"
			],
			"explain": "Dekripsi Caesar adalah pergeseran balik dengan besar yang sama."
		},
		{
			"id": "kr-p03",
			"type": "order",
			"prompt": "Urutkan langkah memeriksa apakah isi berkas berubah dengan hash.",
			"steps": [
				"Hitung hash berkas yang diterima",
				"Bandingkan dengan hash resmi",
				"Tolak berkas bila berbeda",
				"Terima berkas bila sama"
			],
			"explain": "Hash yang berbeda menandakan isi berkas berubah."
		},
		{
			"id": "kr-p04",
			"type": "order",
			"prompt": "Urutkan cara pengirim dan penerima bertukar pesan dengan satu kunci bersama.",
			"steps": [
				"Pengirim dan penerima menyepakati satu kunci",
				"Pengirim mengenkripsi pesan",
				"Teks sandi dikirim lewat jaringan",
				"Penerima mendekripsi dengan kunci yang sama"
			],
			"explain": "Kunci simetris dipakai untuk enkripsi sekaligus dekripsi."
		},
		{
			"id": "kr-p05",
			"type": "order",
			"prompt": "Urutkan langkah mencari sandi dengan membandingkan frekuensi huruf.",
			"steps": [
				"Hitung kemunculan setiap huruf",
				"Bandingkan dengan frekuensi huruf bahasa asli",
				"Tebak besar pergeseran",
				"Uji hasil dekripsi"
			],
			"explain": "Huruf yang paling sering muncul biasanya mewakili huruf tersering pada bahasa aslinya."
		},
		{
			"id": "kr-p06",
			"type": "fill",
			"prompt": "Isi huruf hasil menggeser A tiga posisi ke depan.",
			"code": "Huruf A dengan pergeseran 3 menjadi ___",
			"accept": [
				"d"
			],
			"explain": "A bergeser tiga huruf menjadi D."
		},
		{
			"id": "kr-p07",
			"type": "fill",
			"prompt": "Isi nama fungsi hash yang menghasilkan nilai 256 bit.",
			"code": "Fungsi hash 256 bit yang umum dipakai adalah ___",
			"accept": [
				"sha-256",
				"sha256",
				"sha 256"
			],
			"explain": "SHA-256 menghasilkan sidik jari digital sepanjang 256 bit."
		},
		{
			"id": "kr-p08",
			"type": "fill",
			"prompt": "Isi jenis kunci yang sama untuk enkripsi dan dekripsi.",
			"code": "Kunci yang sama dipakai untuk mengenkripsi dan mendekripsi disebut kunci ___",
			"accept": [
				"simetris",
				"simetrik",
				"symmetric"
			],
			"explain": "Pada kunci simetris hanya ada satu kunci yang dibagi ke kedua pihak."
		},
		{
			"id": "kr-p09",
			"type": "fill",
			"prompt": "Isi jumlah posisi pergeseran huruf pada ROT13.",
			"code": "ROT13 menggeser setiap huruf sebanyak ___ posisi",
			"accept": [
				"13",
				"tiga belas"
			],
			"explain": "ROT13 menggeser 13 huruf, sehingga dua kali ROT13 kembali ke teks asli."
		},
		{
			"id": "kr-p10",
			"type": "fill",
			"prompt": "Isi istilah untuk teks yang dihasilkan setelah enkripsi.",
			"code": "Teks hasil enkripsi yang tidak terbaca disebut ___",
			"accept": [
				"ciphertext",
				"teks sandi",
				"sanditeks"
			],
			"explain": "Ciphertext adalah keluaran enkripsi yang hanya bisa dibaca dengan kunci."
		}
	],
	"Internet of Things": [
		{
			"id": "iot-p01",
			"type": "order",
			"prompt": "Urutkan alur data dari sensor sampai diterima server.",
			"steps": [
				"Sensor membaca kondisi lingkungan",
				"ADC mengubah sinyal analog menjadi digital",
				"Mikrokontroler mengolah data",
				"Data dikirim ke server"
			],
			"explain": "Data mengalir dari sensor, diubah ke digital, diolah, lalu dikirim."
		},
		{
			"id": "iot-p02",
			"type": "order",
			"prompt": "Urutkan komponen dasar, sensor, pengolah, dan daya saat merakit perangkat.",
			"steps": [
				"Pasang papan rangkaian sebagai dasar",
				"Pasang sensor pada papan",
				"Pasang mikrokontroler",
				"Hubungkan sumber daya"
			],
			"explain": "Rangkaian disusun dari dasar, sensor, pengolah, lalu daya."
		},
		{
			"id": "iot-p03",
			"type": "order",
			"prompt": "Urutkan langkah mengkalibrasi sensor pH dengan larutan acuan.",
			"steps": [
				"Rendam sensor pada larutan acuan",
				"Catat nilai keluaran sensor",
				"Bandingkan dengan nilai acuan",
				"Simpan faktor koreksi"
			],
			"explain": "Kalibrasi menyamakan bacaan sensor dengan nilai acuan yang diketahui."
		},
		{
			"id": "iot-p04",
			"type": "order",
			"prompt": "Urutkan langkah mengirim data sensor hingga tersimpan di server.",
			"steps": [
				"Baca nilai sensor",
				"Susun paket data",
				"Kirim paket lewat jaringan nirkabel",
				"Server menyimpan data"
			],
			"explain": "Data dibaca, dikemas, dikirim, lalu disimpan server."
		},
		{
			"id": "iot-p05",
			"type": "order",
			"prompt": "Urutkan langkah sistem membaca sensor dan mengirim peringatan jika melewati batas.",
			"steps": [
				"Baca data secara berkala",
				"Bandingkan dengan ambang batas",
				"Kirim peringatan bila melewati ambang",
				"Catat kejadian pada log"
			],
			"explain": "Peringatan muncul setelah data dibandingkan dengan ambang batas."
		},
		{
			"id": "iot-p06",
			"type": "fill",
			"prompt": "Isi jenis sensor untuk mengukur tingkat asam atau basa air.",
			"code": "Keasaman air diukur dengan sensor ___",
			"accept": [
				"ph",
				"ph meter",
				"sensor ph"
			],
			"explain": "Sensor pH mengukur tingkat keasaman atau kebasaan air."
		},
		{
			"id": "iot-p07",
			"type": "fill",
			"prompt": "Isi nama chip yang mengolah data sensor sebelum dikirim.",
			"code": "Data sensor diolah oleh ___ sebelum dikirim",
			"accept": [
				"mikrokontroler",
				"mikrokontroler",
				"mcu",
				"microcontroller"
			],
			"explain": "Mikrokontroler membaca sensor dan menyiapkan data untuk dikirim."
		},
		{
			"id": "iot-p08",
			"type": "fill",
			"prompt": "Isi protokol pesan ringan yang umum digunakan perangkat IoT.",
			"code": "Protokol pesan ringan untuk perangkat IoT adalah ___",
			"accept": [
				"mqtt"
			],
			"explain": "MQTT hemat bandwidth sehingga cocok untuk perangkat kecil."
		},
		{
			"id": "iot-p09",
			"type": "fill",
			"prompt": "Isi komponen yang mengubah sinyal analog menjadi data digital.",
			"code": "Sinyal analog diubah menjadi data digital oleh ___",
			"accept": [
				"adc",
				"analog to digital converter"
			],
			"explain": "ADC mengubah tegangan analog menjadi angka digital."
		},
		{
			"id": "iot-p10",
			"type": "fill",
			"prompt": "Isi nama jaringan nirkabel lokal yang dipakai untuk mengirim data.",
			"code": "Perangkat mengirim data ke server melalui jaringan ___",
			"accept": [
				"wifi",
				"wi-fi",
				"wlan"
			],
			"explain": "WiFi menghubungkan perangkat ke jaringan lokal tanpa kabel."
		}
	]
}
