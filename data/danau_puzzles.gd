class_name DanauPuzzles
extends RefCounted
## Bank 50 soal visual interaktif Internet of Things untuk Map 5 (Danau Citra):
##   - danau-1 (10 soal): Stasiun Perakitan PCB & Jalur Pin IoT (wajib selesai dulu!)
##   - danau-2 (10 soal): Kalibrasi Offset Sensor, Resolusi ADC & Sampling Nyquist
##   - danau-3 (10 soal): Kontrol Edge vs Cloud, Sensor vs Aktuator & Histeresis Pipa
##   - danau-4 (10 soal): Router Nirkabel (LoRa/Zigbee/WiFi), Gateway & Topik Broker MQTT
##   - danau-5 (10 soal): Dasbor Time-Series, Kalkulasi Daya/Bitrate & Keamanan OTA

const POOLS := {
	# =========================================================================
	# 1. STASIUN PERAKITAN IOT (10 soal) — Perakitan Perangkat 2-Tahap Bersih:
	#    Langkah 1: Pilih 4 komponen inti dari 6 barang bengkel (abaikan 2 pengecoh)
	#               dan pasang ke 4 ruang rangka sesuai fungsinya.
	#    Langkah 2: Tarik 4 kabel jumper langsung antar-pin modul di papan tengah!
	# =========================================================================
	"danau-1": [
		{
			"id": "iot1-01",
			"title": "Perakitan Perangkat #1 · Rangkaian Dasar Pemantau pH Air",
			"step1_hint": "Pilih 4 komponen inti pemantau air (abaikan 2 komponen pengecoh) ke ruang yang sesuai!",
			"decoys": ["kipas", "buzzer"],
			"slots": [
				{"ans": "daya", "tag": "RUANG 1", "clue": "Pemasok listrik utama alat"},
				{"ans": "papan", "tag": "RUANG 2", "clue": "Papan pembagi jalur kabel"},
				{"ans": "sensor", "tag": "RUANG 3", "clue": "Pengukur pH air danau"},
				{"ans": "mcu", "tag": "RUANG 4", "clue": "Otak pengolah & pengirim WiFi"}
			],
			"wire_goal": "Sambung 4 kabel: Daya (+) ke Rel (+) Papan, Rel (+) ke Daya MCU, Sinyal Sensor ke Pin ADC, dan GND Daya ke GND MCU!",
			"pins": [
				{"id": "d_plus", "mod": "daya", "label": "Daya (+3.3V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "Ground (GND)", "kind": "gnd"},
				{"id": "p_plus", "mod": "papan", "label": "Rel Daya (+)", "kind": "pwr"},
				{"id": "p_gnd", "mod": "papan", "label": "Rel Ground (-)", "kind": "gnd"},
				{"id": "s_sig", "mod": "sensor", "label": "Sinyal pH", "kind": "sig"},
				{"id": "s_gnd", "mod": "sensor", "label": "GND Sensor", "kind": "gnd"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"},
				{"id": "m_out", "mod": "mcu", "label": "Pin Lampu LED", "kind": "decoy"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["d_plus", "p_plus"], ["p_plus", "m_vcc"], ["s_sig", "m_adc"], ["d_gnd", "m_gnd"]],
			"explain": "Listrik (+) disalurkan lewat rel papan ke MCU, ground disatukan, dan sinyal analog Sensor pH wajib masuk ke Pin Input ADC (bukan Pin Lampu)."
		},
		{
			"id": "iot1-02",
			"title": "Perakitan Perangkat #2 · Penurun Tegangan 5V ke 3.3V",
			"step1_hint": "Pasang 4 komponen pemantau air ke ruang yang tepat (abaikan komponen pengecoh)!",
			"decoys": ["layar_tv", "motor"],
			"slots": [
				{"ans": "sensor", "tag": "RUANG 1", "clue": "Probe pembaca keasaman air"},
				{"ans": "papan", "tag": "RUANG 2", "clue": "Papan penurun tegangan 5V->3.3V"},
				{"ans": "mcu", "tag": "RUANG 3", "clue": "Chip pemroses ber-WiFi (3.3V)"},
				{"ans": "daya", "tag": "RUANG 4", "clue": "Sumber listrik USB 5V"}
			],
			"wire_goal": "Awas: MCU hanya tahan 3.3V! Hubungkan USB 5V ke Input 5V Papan, Output 3.3V Papan ke MCU, Sinyal pH ke ADC, dan GND ke GND!",
			"pins": [
				{"id": "d_5v", "mod": "daya", "label": "USB (+5V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "Ground (GND)", "kind": "gnd"},
				{"id": "p_in5", "mod": "papan", "label": "Input 5V Papan", "kind": "pwr"},
				{"id": "p_out3", "mod": "papan", "label": "Regulator 3.3V", "kind": "pwr"},
				{"id": "s_sig", "mod": "sensor", "label": "Sinyal Analog", "kind": "sig"},
				{"id": "m_3v3", "mod": "mcu", "label": "Daya 3.3V MCU", "kind": "pwr"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"},
				{"id": "m_rst", "mod": "mcu", "label": "Pin Reset", "kind": "decoy"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["d_5v", "p_in5"], ["p_out3", "m_3v3"], ["s_sig", "m_adc"], ["d_gnd", "m_gnd"]],
			"explain": "Tegangan 5V tidak boleh langsung ke pin 3.3V MCU; ia harus diturunkan dulu lewat regulator di papan, lalu sinyal sensor masuk ke ADC."
		},
		{
			"id": "iot1-03",
			"title": "Perakitan Perangkat #3 · Penyaring Derau Sinyal Sensor",
			"step1_hint": "Pilih 4 komponen inti IoT dan pasang ke ruang rangka sesuai keterangannya!",
			"decoys": ["pemanas", "led_hias"],
			"slots": [
				{"ans": "papan", "tag": "RUANG 1", "clue": "Papan rangkaian penyaring sinyal"},
				{"ans": "daya", "tag": "RUANG 2", "clue": "Baterai pemasok daya alat"},
				{"ans": "sensor", "tag": "RUANG 3", "clue": "Sensor pembaca kondisi air"},
				{"ans": "mcu", "tag": "RUANG 4", "clue": "Mikrokontroler pengirim WiFi"}
			],
			"wire_goal": "Bersihkan sinyal dulu! Hubungkan Sinyal Sensor ke Filter In Papan, Filter Out Papan ke ADC MCU, Daya (+) ke MCU, dan GND ke GND!",
			"pins": [
				{"id": "d_vcc", "mod": "daya", "label": "Baterai (+3.3V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "Ground (GND)", "kind": "gnd"},
				{"id": "p_fin", "mod": "papan", "label": "Filter Masuk", "kind": "sig"},
				{"id": "p_fout", "mod": "papan", "label": "Filter Bersih", "kind": "sig"},
				{"id": "s_raw", "mod": "sensor", "label": "Sinyal Mentah", "kind": "sig"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"},
				{"id": "m_spk", "mod": "mcu", "label": "Pin Audio Out", "kind": "decoy"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["s_raw", "p_fin"], ["p_fout", "m_adc"], ["d_vcc", "m_vcc"], ["d_gnd", "m_gnd"]],
			"explain": "Sinyal mentah sensor dilewatkan ke rangkaian filter di papan lebih dulu agar gangguan listrik hilang sebelum dibaca Pin ADC."
		},
		{
			"id": "iot1-04",
			"title": "Perakitan Perangkat #4 · Pembagian Daya Sensor & Mikrokontroler",
			"step1_hint": "Singkirkan 2 barang pengecoh, lalu pasang 4 komponen IoT ke ruang yang tepat!",
			"decoys": ["kipas", "layar_tv"],
			"slots": [
				{"ans": "mcu", "tag": "RUANG 1", "clue": "Unit pemroses & modul WiFi"},
				{"ans": "sensor", "tag": "RUANG 2", "clue": "Komponen input pengukur pH"},
				{"ans": "papan", "tag": "RUANG 3", "clue": "Papan pembagi arus ke 2 komponen"},
				{"ans": "daya", "tag": "RUANG 4", "clue": "Sumber tenaga listrik perangkat"}
			],
			"wire_goal": "Cabangkan listrik dari papan! Hubungkan Daya (+) ke Rel (+) Papan, lalu Rel (+) Papan ke Daya Sensor DAN Daya MCU, serta Sinyal pH ke ADC!",
			"pins": [
				{"id": "d_plus", "mod": "daya", "label": "Sumber (+3.3V)", "kind": "pwr"},
				{"id": "p_rail", "mod": "papan", "label": "Rel Cabang (+)", "kind": "pwr"},
				{"id": "p_nc", "mod": "papan", "label": "Jalur Kosong", "kind": "decoy"},
				{"id": "s_vcc", "mod": "sensor", "label": "Daya Sensor (+)", "kind": "pwr"},
				{"id": "s_sig", "mod": "sensor", "label": "Sinyal pH", "kind": "sig"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"},
				{"id": "m_tx", "mod": "mcu", "label": "Pin Serial TX", "kind": "decoy"}
			],
			"wires": [["d_plus", "p_rail"], ["p_rail", "s_vcc"], ["p_rail", "m_vcc"], ["s_sig", "m_adc"]],
			"explain": "Rel daya pada papan rangkaian memudahkan satu sumber listrik menghidupi Sensor pH sekaligus Mikrokontroler WiFi."
		},
		{
			"id": "iot1-05",
			"title": "Perakitan Perangkat #5 · Jalur Komunikasi Digital Dua-Kawat (I2C)",
			"step1_hint": "Pasang 4 komponen pemantau air ke dalam rangka sebelum menyambung jalur data!",
			"decoys": ["motor", "buzzer"],
			"slots": [
				{"ans": "daya", "tag": "RUANG 1", "clue": "Catu daya baterai perangkat"},
				{"ans": "sensor", "tag": "RUANG 2", "clue": "Modul sensor pH digital"},
				{"ans": "papan", "tag": "RUANG 3", "clue": "Papan jumper jalur data"},
				{"ans": "mcu", "tag": "RUANG 4", "clue": "Mikrokontroler WiFi utama"}
			],
			"wire_goal": "Modul digital memakai 2 kabel data! Hubungkan Daya (+3.3V) ke MCU, GND ke GND, Pin Data (SDA) ke SDA MCU, dan Clock (SCL) ke SCL MCU!",
			"pins": [
				{"id": "d_3v3", "mod": "daya", "label": "Daya (+3.3V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "Ground (GND)", "kind": "gnd"},
				{"id": "p_pull", "mod": "papan", "label": "Pin Cadangan", "kind": "decoy"},
				{"id": "s_sda", "mod": "sensor", "label": "Pin Data (SDA)", "kind": "sig"},
				{"id": "s_scl", "mod": "sensor", "label": "Pin Clock (SCL)", "kind": "sig"},
				{"id": "m_3v3", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_sda", "mod": "mcu", "label": "MCU Pin SDA", "kind": "sig"},
				{"id": "m_scl", "mod": "mcu", "label": "MCU Pin SCL", "kind": "sig"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["d_3v3", "m_3v3"], ["d_gnd", "m_gnd"], ["s_sda", "m_sda"], ["s_scl", "m_scl"]],
			"explain": "Pada komunikasi digital I2C, pin Data (SDA) bertemu SDA dan pin detak Clock (SCL) bertemu SCL."
		},
		{
			"id": "iot1-06",
			"title": "Perakitan Perangkat #6 · Jalur Serial Silang (TX ke RX)",
			"step1_hint": "Tempatkan keempat komponen dari toko Kota Unggul pada ruang rangka yang sesuai!",
			"decoys": ["pemanas", "kipas"],
			"slots": [
				{"ans": "sensor", "tag": "RUANG 1", "clue": "Sensor pengirim data serial"},
				{"ans": "mcu", "tag": "RUANG 2", "clue": "Mikrokontroler penerima & WiFi"},
				{"ans": "daya", "tag": "RUANG 3", "clue": "Penyuplai energi listrik"},
				{"ans": "papan", "tag": "RUANG 4", "clue": "Papan dasar penghubung"}
			],
			"wire_goal": "Aturan serial: Pengirim (TX) harus masuk ke Penerima (RX)! Sambungkan Daya (+) lewat Rel Papan ke MCU, GND ke GND, dan TX Sensor ke RX MCU!",
			"pins": [
				{"id": "d_plus", "mod": "daya", "label": "Daya (+5V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "Ground (GND)", "kind": "gnd"},
				{"id": "p_reg", "mod": "papan", "label": "Rel Daya Papan", "kind": "pwr"},
				{"id": "s_tx", "mod": "sensor", "label": "Kirim (Pin TX)", "kind": "sig"},
				{"id": "m_vin", "mod": "mcu", "label": "Daya VIN MCU", "kind": "pwr"},
				{"id": "m_rx", "mod": "mcu", "label": "Terima (Pin RX)", "kind": "sig"},
				{"id": "m_tx", "mod": "mcu", "label": "Kirim (Pin TX)", "kind": "decoy"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["d_plus", "p_reg"], ["p_reg", "m_vin"], ["s_tx", "m_rx"], ["d_gnd", "m_gnd"]],
			"explain": "Jalur kirim (TX) dari sensor harus masuk ke jalur terima (RX) pada mikrokontroler, bukan sesama TX."
		},
		{
			"id": "iot1-07",
			"title": "Perakitan Perangkat #7 · Sakelar Hemat Baterai (Mode Tidur)",
			"step1_hint": "Pasang 4 komponen utama ke dalam rangka alat pelampung danau!",
			"decoys": ["led_hias", "layar_tv"],
			"slots": [
				{"ans": "papan", "tag": "RUANG 1", "clue": "Papan sakelar daya sensor"},
				{"ans": "mcu", "tag": "RUANG 2", "clue": "Otak pengatur jadwal tidur"},
				{"ans": "sensor", "tag": "RUANG 3", "clue": "Sensor pembaca pH air"},
				{"ans": "daya", "tag": "RUANG 4", "clue": "Baterai pelampung danau"}
			],
			"wire_goal": "Hemat baterai! Sambungkan Baterai (+) ke MCU (+), Pin Kontrol MCU ke Sakelar Papan, Sakelar Papan ke Daya Sensor, dan Sinyal pH ke ADC!",
			"pins": [
				{"id": "d_bat", "mod": "daya", "label": "Baterai (+3.3V)", "kind": "pwr"},
				{"id": "p_sw", "mod": "papan", "label": "Sakelar Papan", "kind": "pwr"},
				{"id": "p_dummy", "mod": "papan", "label": "Pin Tanpa Jalur", "kind": "decoy"},
				{"id": "s_pwr", "mod": "sensor", "label": "Daya Sensor (+)", "kind": "pwr"},
				{"id": "s_sig", "mod": "sensor", "label": "Sinyal pH", "kind": "sig"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_ctrl", "mod": "mcu", "label": "Pin Kontrol Daya", "kind": "sig"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"}
			],
			"wires": [["d_bat", "m_vcc"], ["m_ctrl", "p_sw"], ["p_sw", "s_pwr"], ["s_sig", "m_adc"]],
			"explain": "Lewat sakelar di papan, mikrokontroler hanya menyalakan daya sensor saat membaca air lalu mematikannya saat mode tidur."
		},
		{
			"id": "iot1-08",
			"title": "Perakitan Perangkat #8 · Penyatuan Ground Bersama (Common GND)",
			"step1_hint": "Pilih 4 komponen yang benar untuk merakit stasiun pemantau tepian danau!",
			"decoys": ["buzzer", "motor"],
			"slots": [
				{"ans": "daya", "tag": "RUANG 1", "clue": "Pemasok tegangan & ground"},
				{"ans": "mcu", "tag": "RUANG 2", "clue": "Mikrokontroler pengolah WiFi"},
				{"ans": "papan", "tag": "RUANG 3", "clue": "Papan penyatu jalur ground"},
				{"ans": "sensor", "tag": "RUANG 4", "clue": "Sensor elektrode pH air"}
			],
			"wire_goal": "Tanpa Ground bersama, sinyal kacau! Sambung GND Daya ke Rel GND Papan, Rel GND Papan ke GND MCU, Daya (+) ke MCU (+), dan Sinyal pH ke ADC!",
			"pins": [
				{"id": "d_vcc", "mod": "daya", "label": "Daya (+3.3V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "GND Sumber", "kind": "gnd"},
				{"id": "p_gnd", "mod": "papan", "label": "Rel GND Bersama", "kind": "gnd"},
				{"id": "s_sig", "mod": "sensor", "label": "Sinyal pH", "kind": "sig"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"},
				{"id": "m_pwm", "mod": "mcu", "label": "Pin Motor PWM", "kind": "decoy"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["d_gnd", "p_gnd"], ["p_gnd", "m_gnd"], ["d_vcc", "m_vcc"], ["s_sig", "m_adc"]],
			"explain": "Seluruh modul dalam satu rangkaian IoT wajib berbagi titik referensi 0V (Common Ground) agar pembacaan tegangan ADC akurat."
		},
		{
			"id": "iot1-09",
			"title": "Perakitan Perangkat #9 · Pemantau Ganda pH Air & Baterai",
			"step1_hint": "Pasang 4 komponen pemantau air (abaikan 2 komponen pengecoh di bengkel)!",
			"decoys": ["pemanas", "buzzer"],
			"slots": [
				{"ans": "mcu", "tag": "RUANG 1", "clue": "Chip WiFi dengan 2 kanal ADC"},
				{"ans": "daya", "tag": "RUANG 2", "clue": "Baterai dengan jalur cek sisa daya"},
				{"ans": "sensor", "tag": "RUANG 3", "clue": "Sensor pengukur pH air"},
				{"ans": "papan", "tag": "RUANG 4", "clue": "Papan penghubung jalur daya"}
			],
			"wire_goal": "Pantau air sekaligus sisa baterai! Sambung Baterai (+) lewat Rel Papan ke Daya MCU, Cek Baterai ke ADC-2, dan Sinyal pH ke ADC-1!",
			"pins": [
				{"id": "d_plus", "mod": "daya", "label": "Baterai (+)", "kind": "pwr"},
				{"id": "d_sense", "mod": "daya", "label": "Cek Sisa Baterai", "kind": "sig"},
				{"id": "p_plus", "mod": "papan", "label": "Rel Daya (+)", "kind": "pwr"},
				{"id": "s_ph", "mod": "sensor", "label": "Sinyal pH Air", "kind": "sig"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_adc1", "mod": "mcu", "label": "Pin ADC-1 (pH)", "kind": "sig"},
				{"id": "m_adc2", "mod": "mcu", "label": "Pin ADC-2 (Bat)", "kind": "sig"},
				{"id": "m_rst", "mod": "mcu", "label": "Pin Reset", "kind": "decoy"}
			],
			"wires": [["d_plus", "p_plus"], ["p_plus", "m_vcc"], ["d_sense", "m_adc2"], ["s_ph", "m_adc1"]],
			"explain": "Mikrokontroler membaca dua kanal analog sekaligus: kanal ADC-1 untuk keasaman air dan kanal ADC-2 untuk memantau sisa tegangan baterai."
		},
		{
			"id": "iot1-10",
			"title": "Perakitan Perangkat #10 · Proteksi Penggerak Papan & Sensor Air",
			"step1_hint": "Lengkapi keempat ruang rangka alat pemantau menggunakan 4 komponen yang tepat!",
			"decoys": ["led_hias", "motor"],
			"slots": [
				{"ans": "papan", "tag": "RUANG 1", "clue": "Papan proteksi transistor & kabel"},
				{"ans": "sensor", "tag": "RUANG 2", "clue": "Sensor pembaca kualitas pH air"},
				{"ans": "daya", "tag": "RUANG 3", "clue": "Sumber daya listrik perangkat"},
				{"ans": "mcu", "tag": "RUANG 4", "clue": "Mikrokontroler pengirim data WiFi"}
			],
			"wire_goal": "Sambung 4 kabel: Daya (+) ke MCU (+), GND Daya ke GND MCU, Sinyal pH ke Pin ADC MCU, dan Pin GPIO MCU ke Pengaman Transistor Papan!",
			"pins": [
				{"id": "d_vcc", "mod": "daya", "label": "Daya (+3.3V)", "kind": "pwr"},
				{"id": "d_gnd", "mod": "daya", "label": "Ground (GND)", "kind": "gnd"},
				{"id": "p_drv", "mod": "papan", "label": "Driver Transistor", "kind": "sig"},
				{"id": "p_raw12", "mod": "papan", "label": "Beban 12V Langsung", "kind": "decoy"},
				{"id": "s_sig", "mod": "sensor", "label": "Sinyal pH Air", "kind": "sig"},
				{"id": "m_vcc", "mod": "mcu", "label": "Daya MCU (+)", "kind": "pwr"},
				{"id": "m_adc", "mod": "mcu", "label": "Pin Input ADC", "kind": "sig"},
				{"id": "m_gpio", "mod": "mcu", "label": "Pin Kontrol GPIO", "kind": "sig"},
				{"id": "m_gnd", "mod": "mcu", "label": "GND MCU", "kind": "gnd"}
			],
			"wires": [["d_vcc", "m_vcc"], ["d_gnd", "m_gnd"], ["s_sig", "m_adc"], ["m_gpio", "p_drv"]],
			"explain": "Pin GPIO 3.3V dihubungkan ke pengaman transistor di papan (bukan langsung ke beban 12V), sementara sinyal pH dibaca oleh Pin Input ADC."
		},
	],

	# =========================================================================
	# 2. DERMAGA SENSOR (10 soal) — Kalibrasi Offset, Resolusi ADC & Nyquist
	# =========================================================================
	"danau-2": [
		{
			"id": "iot2-01",
			"title": "Kalibrasi pH & Resolusi ADC 10-Bit (Vref = 5,0 V)",
			"unit": "pH",
			"ref_label": "Larutan Buffer Acuan Netral",
			"ref_val": 7.0,
			"raw_val": 7.4,
			"step": 0.1,
			"min_off": -1.0,
			"max_off": 1.0,
			"ans_offset": -0.4,
			"adc_question": "ADC 10-bit membagi rentang 0–5 V menjadi 1024 tingkat. Berapa resolusi tegangan per 1 tingkat?",
			"adc_choices": [
				"4,88 mV per tingkat",
				"9,77 mV per tingkat",
				"19,53 mV per tingkat",
				"48,80 mV per tingkat"
			],
			"ans_adc": 0,
			"explain": "Pembacaan 7,4 pada buffer 7,0 membutuhkan offset −0,4 pH, sedangkan resolusi ADC 10-bit pada 5 V adalah 5 ÷ 1024 ≈ 4,88 mV."
		},
		{
			"id": "iot2-02",
			"title": "Kalibrasi Buffer Asam & Konversi Kode Digital ADC 10-Bit",
			"unit": "pH",
			"ref_label": "Larutan Buffer Standar Asam",
			"ref_val": 4.0,
			"raw_val": 3.5,
			"step": 0.1,
			"min_off": -1.0,
			"max_off": 1.0,
			"ans_offset": 0.5,
			"adc_question": "Jika sinyal sensor tepat 2,50 V masuk ke ADC 10-bit (rentang 0–5,00 V, 0..1023), berapa nilai digitalnya?",
			"adc_choices": [
				"Kode digital 128",
				"Kode digital 256",
				"Kode digital 512",
				"Kode digital 1023"
			],
			"ans_adc": 2,
			"explain": "Sensor membaca 3,5 pada acuan 4,0 sehingga perlu ditambah +0,5 pH. Tegangan 2,50 V adalah separuh dari 5,00 V, yaitu kode sekitar 512."
		},
		{
			"id": "iot2-03",
			"title": "Kalibrasi Sensor Suhu Air & Teorema Sampling Nyquist (50 Hz)",
			"unit": "°C",
			"ref_label": "Termometer Acuan Laboratorium",
			"ref_val": 25.0,
			"raw_val": 25.8,
			"step": 0.2,
			"min_off": -1.6,
			"max_off": 1.6,
			"ans_offset": -0.8,
			"adc_question": "Getaran riak pompa di dermaga mencapai frekuensi maksimum 50 Hz. Berapa laju sampling minimum agar bebas aliasing?",
			"adc_choices": [
				"25 sampel/detik (25 Hz)",
				"50 sampel/detik (50 Hz)",
				"100 sampel/detik (100 Hz)",
				"10 sampel/detik (10 Hz)"
			],
			"ans_adc": 2,
			"explain": "Koreksi suhu membutuhkan offset −0,8 °C, dan teorema Nyquist mewajibkan frekuensi sampling minimal 2 × f_max = 100 Hz."
		},
		{
			"id": "iot2-04",
			"title": "Kalibrasi Buffer Basa & Resolusi ADC 12-Bit ESP32 (3,3 V)",
			"unit": "pH",
			"ref_label": "Larutan Buffer Acuan Basa",
			"ref_val": 9.0,
			"raw_val": 9.6,
			"step": 0.2,
			"min_off": -1.6,
			"max_off": 1.6,
			"ans_offset": -0.6,
			"adc_question": "ADC 12-bit pada ESP32 memiliki 2^12 tingkat kuantisasi. Berapa jumlah total tingkat diskret yang dihasilkannya?",
			"adc_choices": [
				"256 tingkat (0 sampai 255)",
				"1024 tingkat (0 sampai 1023)",
				"2048 tingkat (0 sampai 2047)",
				"4096 tingkat (0 sampai 4095)"
			],
			"ans_adc": 3,
			"explain": "Pembacaan 9,6 dikoreksi dengan offset −0,6 pH, dan ADC 12-bit menyediakan 2^12 = 4096 tingkat nilai digital."
		},
		{
			"id": "iot2-05",
			"title": "Kalibrasi Oksigen Terlarut (DO) & Efek Aliasing Sampling",
			"unit": "mg/L",
			"ref_label": "Sampel Air Jenuh Oksigen Acuan",
			"ref_val": 8.0,
			"raw_val": 7.4,
			"step": 0.2,
			"min_off": -1.6,
			"max_off": 1.6,
			"ans_offset": 0.6,
			"adc_question": "Apa yang terjadi pada data sinyal gelombang cepat apabila mikrokontroler mengambil sampel terlalu jarang (di bawah batas Nyquist)?",
			"adc_choices": [
				"Aliasing: frekuensi tinggi menyamar menjadi gelombang frekuensi rendah palsu",
				"Resolusi bit ADC otomatis naik dua kali lipat",
				"Jangkauan antena WiFi meluas ke seluruh danau",
				"Nilai tegangan analog berubah menjadi arus searah murni"
			],
			"ans_adc": 0,
			"explain": "Sensor DO 7,4 mg/L perlu offset +0,6 mg/L, dan pencuplikan di bawah 2×f_max menyebabkan distorsi aliasing."
		},
		{
			"id": "iot2-06",
			"title": "Kalibrasi Kekeruhan Air & Fungsi Dasar Konverter ADC",
			"unit": "NTU",
			"ref_label": "Cairan Standar Kekeruhan Jernih",
			"ref_val": 5.0,
			"raw_val": 6.5,
			"step": 0.5,
			"min_off": -3.0,
			"max_off": 3.0,
			"ans_offset": -1.5,
			"adc_question": "Mengapa sinyal keluaran fotodioda analog pada sensor kekeruhan wajib melewati modul ADC sebelum diproses CPU?",
			"adc_choices": [
				"Mengubah kode biner menjadi gelombang suara",
				"Mengubah tegangan analog kontinu menjadi angka digital diskret",
				"Menaikkan daya pancar antena menuju cloud",
				"Mengganti fungsi broker MQTT di jaringan"
			],
			"ans_adc": 1,
			"explain": "Offset −1,5 NTU menyelaraskan sensor ke standar 5,0 NTU, kemudian ADC mencacah sinyal analog menjadi angka digital bagi CPU."
		},
		{
			"id": "iot2-07",
			"title": "Kalibrasi pH Air Hujan & Kuantisasi ADC 8-Bit",
			"unit": "pH",
			"ref_label": "Larutan Acuan pH Sedikit Asam",
			"ref_val": 6.0,
			"raw_val": 5.7,
			"step": 0.1,
			"min_off": -1.0,
			"max_off": 1.0,
			"ans_offset": 0.3,
			"adc_question": "Sebuah sensor cadangan memakai ADC 8-bit (256 tingkat) dengan Vref = 3,3 V. Jika input 3,3 V penuh, berapa angka keluarannya?",
			"adc_choices": [
				"8   (0 sampai 7)",
				"127 (0 sampai 127)",
				"255 (0 sampai 255)",
				"1023 (0 sampai 1023)"
			],
			"ans_adc": 2,
			"explain": "Offset +0,3 pH menaikkan 5,7 menjadi 6,0 pH, dan ADC 8-bit memetakan tegangan penuh Vref ke nilai maksimum 2^8 − 1 = 255."
		},
		{
			"id": "iot2-08",
			"title": "Kalibrasi Suhu Permukaan & Laju Sampling Sensor Akustik",
			"unit": "°C",
			"ref_label": "Bak Kalibrasi Suhu Konstan",
			"ref_val": 28.0,
			"raw_val": 27.2,
			"step": 0.2,
			"min_off": -1.6,
			"max_off": 1.6,
			"ans_offset": 0.8,
			"adc_question": "Sensor getaran pipa memantau frekuensi hingga 120 Hz. Berapa laju sampling minimum menurut kriteria Nyquist?",
			"adc_choices": [
				"60 sampel/detik (60 Hz)",
				"120 sampel/detik (120 Hz)",
				"180 sampel/detik (180 Hz)",
				"240 sampel/detik (240 Hz)"
			],
			"ans_adc": 3,
			"explain": "Offset +0,8 °C memperbaiki galat sistematis sensor suhu, sedangkan frekuensi 120 Hz memerlukan minimal 240 sampel/detik."
		},
		{
			"id": "iot2-09",
			"title": "Kalibrasi Elektrode pH & Perhitungan Tegangan Input ADC 12-Bit",
			"unit": "pH",
			"ref_label": "Buffer Standar Kalibrasi Netral",
			"ref_val": 7.0,
			"raw_val": 6.5,
			"step": 0.1,
			"min_off": -1.0,
			"max_off": 1.0,
			"ans_offset": 0.5,
			"adc_question": "Pada ADC 12-bit (4096 tingkat, Vref = 3,30 V), pembacaan kode digital 1024 (seperempat skala) setara dengan tegangan berapa?",
			"adc_choices": [
				"0,825 V",
				"1,650 V",
				"2,475 V",
				"3,300 V"
			],
			"ans_adc": 0,
			"explain": "Offset +0,5 pH menyamakan pembacaan ke 7,0 pH, dan kode 1024 dari 4096 adalah 1/4 × 3,30 V = 0,825 V."
		},
		{
			"id": "iot2-10",
			"title": "Kalibrasi Sensor Konduktivitas & Tujuan Utama Kalibrasi",
			"unit": "mS/cm",
			"ref_label": "Larutan Standar Konduktivitas",
			"ref_val": 1.4,
			"raw_val": 1.9,
			"step": 0.1,
			"min_off": -1.0,
			"max_off": 1.0,
			"ans_offset": -0.5,
			"adc_question": "Secara rekayasa instrumen IoT, apa tujuan utama melakukan kalibrasi berkala terhadap larutan acuan?",
			"adc_choices": [
				"Memperbesar kapasitas memori flash internal mikrokontroler",
				"Menyelaraskan pembacaan dengan acuan agar galat sistematis menyusut",
				"Mengganti protokol transport TCP menjadi UDP",
				"Menghilangkan kebutuhan catu daya baterai di lapangan"
			],
			"ans_adc": 1,
			"explain": "Offset −0,5 mS/cm mengoreksi pergeseran pembacaan sensor sehingga galat sistematis terhadap nilai sebenarnya dapat ditekan."
		},
	],

	# =========================================================================
	# 3. KATUP PIPA OTOMATIS (10 soal) — Edge vs Cloud, Aktuator & Histeresis
	# =========================================================================
	"danau-3": [
		{
			"id": "iot3-01",
			"title": "Proteksi Pipa Limbah Asam · Penutupan Darurat < 1 Detik",
			"scenario": "pH air di pipa masuk turun ke 6,1 (batas normal 6,5–8,5) dan berosilasi tipis! Katup harus menutup <1 detik tanpa berkedip-kedip!",
			"metric": "pH Pipa",
			"normal_band": "Normal: 6,5 – 8,5 pH",
			"readings": [7.0, 6.7, 6.4, 6.1, 6.48],
			"loc_opts": [
				"Edge Node Lokal (<50 ms)",
				"Tunggu Balasan Cloud Jauh",
				"Olah Batch Mingguan"
			],
			"dev_opts": [
				"Katup Solenoid 12V",
				"Sensor Suhu DHT22",
				"Fotodioda Cahaya"
			],
			"rule_opts": [
				"Tutup < 6,5 · Buka kembali > 6,8",
				"Tutup < 6,50 · Buka kembali >= 6,50",
				"Tutup hanya jika pH > 8,5"
			],
			"ans_loc": 0,
			"ans_dev": 0,
			"ans_rule": 0,
			"explain": "Aksi darurat wajib diproses di Edge agar latensi minimal, dieksekusi aktuator Katup Solenoid, dan memakai pita histeresis (6,5 vs 6,8) agar katup tidak berkedip."
		},
		{
			"id": "iot3-02",
			"title": "Aerasi Danau Otomatis · Mengatasi Penurunan Oksigen Terlarut",
			"scenario": "Kadar oksigen (DO) turun ke 3,8 mg/L (minimal aman 5,0 mg/L). Nyalakan penggerak kincir udara secara instan tanpa osilasi relay!",
			"metric": "DO (mg/L)",
			"normal_band": "Aman: >= 5,0 mg/L",
			"readings": [6.2, 5.4, 4.9, 3.8, 5.02],
			"loc_opts": [
				"Server Analitik Lintas Benua",
				"Kontroler Edge Dermaga",
				"Unduh Manual ke Flashdisk"
			],
			"dev_opts": [
				"Termistor NTC",
				"Mikrofon Akustik",
				"Relay Pompa Aerator"
			],
			"rule_opts": [
				"ON < 5,00 · OFF >= 5,00",
				"ON < 5,0 mg/L · OFF > 5,5 mg/L",
				"ON hanya saat DO > 8,0 mg/L"
			],
			"ans_loc": 1,
			"ans_dev": 2,
			"ans_rule": 1,
			"explain": "Kontroler Edge langsung memicu aktuator Relay Pompa Aerator saat DO < 5,0 dan baru mematikannya setelah pulih > 5,5 mg/L (histeresis)."
		},
		{
			"id": "iot3-03",
			"title": "Analitik Musiman 50 Titik Danau · Pelatihan Tren Kualitas Air",
			"scenario": "Peneliti ingin mengolah riwayat pH 2 tahun dari 50 stasiun danau untuk laporan prediksi musiman (tidak butuh aksi milidetik).",
			"metric": "Arsip pH",
			"normal_band": "50 Stasiun · Data 24 Bulan",
			"readings": [7.1, 7.2, 6.9, 7.0, 7.3],
			"loc_opts": [
				"Mikrokontroler 8-Bit RAM 2 KB",
				"Platform Cloud Terpusat",
				"Sakelar Mekanis Tanpa Memori"
			],
			"dev_opts": [
				"Layanan Analitik & Storage Cloud",
				"Motor Servo Lengan Katup",
				"Buzzer Piezo Lokal"
			],
			"rule_opts": [
				"Kirim agregat berkala & simpan historis terpusat",
				"Matikan seluruh sensor setelah 1 sampel",
				"Picu sirine bahaya setiap detik"
			],
			"ans_loc": 1,
			"ans_dev": 0,
			"ans_rule": 0,
			"explain": "Penyimpanan jangka panjang dan analitik lintas banyak lokasi membutuhkan kapasitas komputasi besar sehingga tepat dijalankan di Cloud."
		},
		{
			"id": "iot3-04",
			"title": "Peringatan Limbah Basa · Menggerakkan Lengan Pintu Pengalih",
			"scenario": "Limbah alkali membuat pH melonjak ke 8,9 (batas atas normal 8,5)! Gerakkan pintu pengalih aliran secara lokal dengan histeresis aman!",
			"metric": "pH Saluran",
			"normal_band": "Normal: 6,5 – 8,5 pH",
			"readings": [7.4, 8.1, 8.6, 8.9, 8.49],
			"loc_opts": [
				"Gateway Edge Lokal",
				"Antrean Email Harian",
				"Arsip Kertas Mingguan"
			],
			"dev_opts": [
				"Sensor Kelembapan DHT22",
				"Motor Servo Pintu Air",
				"Probe Elektrode Kaca"
			],
			"rule_opts": [
				"Alihkan jika < 6,5 pH saja",
				"Alihkan > 8,5 · Normal kembali < 8,2",
				"Alihkan > 8,50 · Normal <= 8,50"
			],
			"ans_loc": 0,
			"ans_dev": 1,
			"ans_rule": 1,
			"explain": "Motor servo adalah aktuator pengubah sinyal listrik menjadi gerak mekanis pintu air, dikendalikan di Edge dengan histeresis 8,5 / 8,2."
		},
		{
			"id": "iot3-05",
			"title": "Deteksi Tekanan Pipa Berlebih · Pelepasan Katup Pengaman",
			"scenario": "Tekanan pipa naik ke 4,6 bar (batas aman <= 4,0 bar). Buka katup pelepas tekanan dalam waktu kurang dari 200 milidetik!",
			"metric": "Tekanan (bar)",
			"normal_band": "Aman: <= 4,0 bar",
			"readings": [3.1, 3.6, 4.1, 4.6, 3.98],
			"loc_opts": [
				"Cloud Publik via Satelit Delay Tinggi",
				"Node Edge PLC pada Pipa",
				"Laporan CSV Bulanan"
			],
			"dev_opts": [
				"Katup Pelepas Solenoid",
				"Transduser Tekanan Piezo",
				"Modul Layar E-Ink Pasif"
			],
			"rule_opts": [
				"Buka > 4,0 bar · Tutup kembali < 3,6 bar",
				"Buka > 4,00 bar · Tutup <= 4,00 bar",
				"Tunggu tekanan mencapai 10 bar"
			],
			"ans_loc": 1,
			"ans_dev": 0,
			"ans_rule": 0,
			"explain": "Pemrosesan di Edge memangkas latensi jaringan ke cloud, sementara histeresis 4,0 -> 3,6 bar mencegah katup bergetar cepat."
		},
		{
			"id": "iot3-06",
			"title": "Klasifikasi Lapisan Persepsi · Memilih Komponen Pengukur Suhu",
			"scenario": "Pipa pembuangan butuh perangkat INPUT pada Lapisan Persepsi untuk MENGUKUR suhu air panas (bukan menggerakkan katup)!",
			"metric": "Suhu (°C)",
			"normal_band": "Batas Buang: <= 35 °C",
			"readings": [28.0, 31.5, 35.4, 36.8, 34.9],
			"loc_opts": [
				"Akuisisi Lapisan Persepsi Lokal",
				"Hanya Lapisan Aplikasi Tanpa Alat",
				"Tanpa Mikrokontroler/ADC"
			],
			"dev_opts": [
				"Motor Servo 180 Derajat",
				"Termistor NTC Suhu Air",
				"Relay Kontaktor 4 Kanal"
			],
			"rule_opts": [
				"Alarm > 35,0 °C · Reset < 33,5 °C",
				"Alarm > 35,0 °C · Reset <= 35,0 °C",
				"Abaikan semua suhu di atas 35 °C"
			],
			"ans_loc": 0,
			"ans_dev": 1,
			"ans_rule": 0,
			"explain": "Termistor mengubah besaran fisik suhu menjadi sinyal listrik (sensor), berbeda dari servo dan relay yang merupakan aktuator."
		},
		{
			"id": "iot3-07",
			"title": "Penyaringan Derau Edge · Filter Kekeruhan Air Lumpur",
			"scenario": "Kekeruhan melonjak ke 32 NTU (ambang saring 25 NTU). Saring derau secara lokal lalu aktifkan pompa koagulan tanpa chattering!",
			"metric": "NTU Air",
			"normal_band": "Jernih: < 25 NTU",
			"readings": [12.0, 19.0, 26.0, 32.0, 24.8],
			"loc_opts": [
				"Node Edge Penyaring Sinyal",
				"Kirim Derau Mentah 1000×/dtk ke Cloud",
				"Simpan di Kertas Manual"
			],
			"dev_opts": [
				"Fotodioda Inframerah",
				"Pompa Dosing Peristaltik",
				"Barometer Tekanan Udara"
			],
			"rule_opts": [
				"Aktif > 25 NTU · Berhenti < 20 NTU",
				"Aktif > 25,0 NTU · Berhenti <= 25,0 NTU",
				"Aktif hanya bila 0 NTU"
			],
			"ans_loc": 0,
			"ans_dev": 1,
			"ans_rule": 0,
			"explain": "Menyaring derau dan memicu pompa dosing di Edge menekan beban bandwidth ke cloud sekaligus menjaga respons tetap cepat."
		},
		{
			"id": "iot3-08",
			"title": "Pemilih Komputasi · Kamera Inspeksi Sampah Plastik vs Node 8-Bit",
			"scenario": "Kamera di pintu air harus menjalankan OS Linux dan deteksi citra sampah plastik secara lokal sebelum memicu jaring penahan!",
			"metric": "Beban Citra",
			"normal_band": "HD Frame · Model Visi Lokal",
			"readings": [1.0, 2.0, 5.0, 8.0, 3.0],
			"loc_opts": [
				"Single-Board Mikroprosesor Edge (kelas Raspberry Pi)",
				"ATmega328 8-Bit RAM 2 KB",
				"Kabel Pasif Tanpa Pengolah"
			],
			"dev_opts": [
				"Motor Pengangkat Jaring",
				"Sensor Cahaya LDR",
				"Mikrofon Suara"
			],
			"rule_opts": [
				"Angkat >= 5 objek · Turun <= 2 objek",
				"Angkat >= 5 objek · Turun < 5 objek",
				"Matikan kamera saat sampah ramai"
			],
			"ans_loc": 0,
			"ans_dev": 0,
			"ans_rule": 0,
			"explain": "Menjalankan Linux dan pengolahan citra membutuhkan mikroprosesor ber-RAM besar di sisi Edge, bukan mikrokontroler 8-bit kecil."
		},
		{
			"id": "iot3-09",
			"title": "Kontrol Permukaan Air · Pencegahan Luapan Tanggul Selatan",
			"scenario": "Tinggi muka air mencapai 185 cm (siaga banjir >= 180 cm). Buka pintu pelimpah dalam hitungan detik meski internet ke cloud putus!",
			"metric": "Tinggi (cm)",
			"normal_band": "Normal: < 180 cm",
			"readings": [155.0, 170.0, 181.0, 185.0, 179.5],
			"loc_opts": [
				"Wajib Tunggu Koneksi Cloud Pulih",
				"Otonom di Edge Gateway Tanggul",
				"Hanya Tampilkan di Web Tanpa Kontrol"
			],
			"dev_opts": [
				"Aktuator Linear Pintu Air",
				"Sensor Ultrasonik Jarak",
				"Antena GPS Pasif"
			],
			"rule_opts": [
				"Buka >= 180 cm · Tutup <= 170 cm",
				"Buka >= 180,0 cm · Tutup < 180,0 cm",
				"Buka saat air kering 50 cm"
			],
			"ans_loc": 1,
			"ans_dev": 0,
			"ans_rule": 0,
			"explain": "Keunggulan krusial Edge Computing adalah kendali keselamatan lokal tetap berjalan otonom walau jalur internet ke cloud terputus."
		},
		{
			"id": "iot3-10",
			"title": "Sinkronisasi Riwayat Lintas Wilayah · Agregasi Cloud Harian",
			"scenario": "Data ringkasan rata-rata harian dari Danau, Hutan, dan Pabrik perlu digabung untuk dasbor publik Kementerian Lingkungan.",
			"metric": "Indeks Air",
			"normal_band": "Agregasi 3 Wilayah · Retensi 5 Tahun",
			"readings": [78.0, 81.0, 80.0, 84.0, 85.0],
			"loc_opts": [
				"RAM Volatil Sensor Baterai Koin",
				"Server Cloud & Basis Data Terpusat",
				"Koil Relay Tanpa Jaringan"
			],
			"dev_opts": [
				"Pipeline Agregasi & API Dasbor Cloud",
				"Katup Solenoid Pipa Kecil",
				"Motor Stepper Lokal"
			],
			"rule_opts": [
				"Simpan data mentah terbaru & agregat untuk data lama",
				"Hapus seluruh riwayat setiap 10 detik",
				"Gandakan semua sampel mentah tanpa batas"
			],
			"ans_loc": 1,
			"ans_dev": 0,
			"ans_rule": 0,
			"explain": "Penggabungan data lintas lokasi dan penyimpanan historis berkapasitas besar paling efisien ditempatkan di Cloud dengan kebijakan retensi agregat."
		},
	],

	# =========================================================================
	# 4. MENARA GATEWAY MQTT (10 soal) — Nirkabel, Gateway, Transport & Topik
	# =========================================================================
	"danau-4": [
		{
			"id": "iot4-01",
			"title": "Telemetri Pelampung Hulu · Jarak 5 km Hemat Baterai ke MQTT",
			"node_spec": "Node Pelampung Hulu · Jarak 5 km dari menara · Baterai AA · Mengirim pH dermaga 2 dengan jaminan minimal 1× sampai!",
			"col1_title": "1. LINK NIRKABEL",
			"col1_opts": [
				"LoRa / LoRaWAN Sub-GHz",
				"WiFi 5 GHz (IEEE 802.11ac)",
				"Bluetooth Low Energy (BLE)"
			],
			"col2_title": "2. TRANSPORT & QOS",
			"col2_opts": [
				"MQTT di atas UDP · QoS 0",
				"MQTT di atas TCP · QoS 1",
				"FTP Berkas Besar Tiap Detik"
			],
			"col3_title": "3. TOPIK BROKER MQTT",
			"col3_opts": [
				"danau.dermaga2.ph",
				"danau/dermaga2/ph",
				"danau dermaga2 ph"
			],
			"ans_1": 0,
			"ans_2": 1,
			"ans_3": 1,
			"explain": "LoRa menjangkau 5 km dengan daya rendah, MQTT berjalan di atas TCP dengan QoS 1 untuk pengiriman andal, dan topik MQTT dipisah garis miring (/)."
		},
		{
			"id": "iot4-02",
			"title": "Integrasi PLC Pompa Tua · Jembatan Modbus RTU menuju Semua Topik",
			"node_spec": "PLC Stasiun Pompa memakai serial Modbus RTU, sedangkan dasbor pusat berlangganan SELURUH sub-topik di bawah `danau/`!",
			"col1_title": "1. PERANGKAT PENGHUBUNG",
			"col1_opts": [
				"ADC 8-Bit Polos",
				"Gateway Penerjemah Modbus-ke-MQTT",
				"Kapasitor Kopling"
			],
			"col2_title": "2. POLA KOMUNIKASI",
			"col2_opts": [
				"Publish-Subscribe melalui Broker",
				"Kabel P2P Wajib Satu IP Sama",
				"ICMP Ping Broadcast"
			],
			"col3_title": "3. FILTER WILDCARD SUBSCRIBER",
			"col3_opts": [
				"danau/+",
				"danau/#",
				"danau/*"
			],
			"ans_1": 1,
			"ans_2": 0,
			"ans_3": 1,
			"explain": "Gateway menerjemahkan protokol Modbus RTU ke MQTT lewat Broker, dan wildcard `#` mencocokkan seluruh tingkat topik setelah `danau/`."
		},
		{
			"id": "iot4-03",
			"title": "Jaringan Sensor Taman Danau · Mesh Pendek & Pesan Retained",
			"node_spec": "20 node kelembapan tersebar rapat membentuk relai mesh berdaya rendah, dan subscriber baru wajib langsung mendapat nilai terakhir!",
			"col1_title": "1. STANDAR MESH LOKAL",
			"col1_opts": [
				"Zigbee (IEEE 802.15.4 Mesh)",
				"Kabel HDMI Video",
				"NFC Jarak 2 cm"
			],
			"col2_title": "2. FITUR BROKER MQTT",
			"col2_opts": [
				"Hapus Pesan Tiap 5 Detik",
				"Retained Message = True (Simpan Nilai Terakhir)",
				"Matikan Daftar Langganan"
			],
			"col3_title": "3. TOPIK HIERARKIS VALID",
			"col3_opts": [
				"taman-sektor1-lembap",
				"taman:sektor1:lembap",
				"taman/sektor1/kelembapan"
			],
			"ans_1": 0,
			"ans_2": 1,
			"ans_3": 2,
			"explain": "Zigbee (IEEE 802.15.4) mendukung topologi mesh hemat daya, pesan Retained memberi nilai terakhir ke subscriber baru, dan topik memakai pemisah `/`."
		},
		{
			"id": "iot4-04",
			"title": "Node Sangat Terbatas · Protokol Ringan Berbasis UDP (CoAP)",
			"node_spec": "Sensor mikro di pelampung hanya punya RAM sangat kecil dan ingin mengirim paket ringan berlatensi rendah tanpa overhead koneksi TCP!",
			"col1_title": "1. LAPISAN ARSITEKTUR",
			"col1_opts": [
				"Persepsi -> Jaringan -> Aplikasi",
				"Aplikasi -> Persepsi -> Fisik",
				"Hanya Aplikasi Tanpa Sensor"
			],
			"col2_title": "2. PROTOKOL & TRANSPORT",
			"col2_opts": [
				"HTTP/1.1 Koneksi Baru Tiap Detik",
				"CoAP di atas Transport UDP",
				"SMTP Pengiriman Email"
			],
			"col3_title": "3. ENDPOINT RESOURCE COAP",
			"col3_opts": [
				"coap://gateway.lokal/danau/suhu",
				"ftp://255.255.255.255",
				"mailto:sensor@danau"
			],
			"ans_1": 0,
			"ans_2": 1,
			"ans_3": 0,
			"explain": "Arsitektur 3 lapis berjalan dari Persepsi -> Jaringan -> Aplikasi, dan CoAP memakai UDP agar header sangat ringan bagi node terbatas."
		},
		{
			"id": "iot4-05",
			"title": "Pengalamatan Jaringan Lokal Gateway · Subnet /24 & Kapasitas Host",
			"node_spec": "Gateway menara diberi IP `192.168.10.45` dengan prefix `/24` dan terhubung via WiFi lokal ke broker terenkripsi!",
			"col1_title": "1. AKSES LOKAL & KEAMANAN",
			"col1_opts": [
				"WiFi Lokal + Enkripsi TLS ke Broker",
				"Telnet Teks Polos Port 23",
				"Bluetooth Tanpa Autentikasi"
			],
			"col2_title": "2. ALAMAT JARINGAN (/24)",
			"col2_opts": [
				"192.168.10.0/24",
				"192.168.10.45/32",
				"10.0.0.0/8"
			],
			"col3_title": "3. KAPASITAS HOST AKTIF",
			"col3_opts": [
				"256 alamat host",
				"254 alamat host",
				"126 alamat host"
			],
			"ans_1": 0,
			"ans_2": 0,
			"ans_3": 1,
			"explain": "IP 192.168.10.45/24 berada di jaringan 192.168.10.0/24 yang menyediakan 256 − 2 = 254 alamat host aktif, diamankan dengan TLS."
		},
		{
			"id": "iot4-06",
			"title": "Filter Satu Tingkat MQTT · Memantau pH Seluruh Dermaga",
			"node_spec": "Pos pusat hanya ingin berlangganan metrik `ph` dari `danau/dermaga1/ph`, `danau/dermaga2/ph`, dst. (tepat 1 tingkat di tengah)!",
			"col1_title": "1. PERAN BROKER MQTT",
			"col1_opts": [
				"Menyaring & meneruskan pesan topik ke subscriber",
				"Mengukur keasaman air langsung di sungai",
				"Mengganti baterai semua sensor lapangan"
			],
			"col2_title": "2. ISOLASI PUB-SUB",
			"col2_opts": [
				"Publisher wajib hafal IP tiap subscriber",
				"Publisher & subscriber terpisah lewat Broker",
				"Hanya boleh 1 subscriber di seluruh jaringan"
			],
			"col3_title": "3. POLA WILDCARD 1-TINGKAT",
			"col3_opts": [
				"danau/+/ph",
				"danau/#/ph/semua",
				"danau.+.ph"
			],
			"ans_1": 0,
			"ans_2": 1,
			"ans_3": 0,
			"explain": "Broker memisahkan publisher dari subscriber, dan wildcard satu-tingkat `+` pada `danau/+/ph` mencocokkan nama dermaga mana pun."
		},
		{
			"id": "iot4-07",
			"title": "Interoperabilitas Multi-Vendor · Standar Terbuka & JSON/MQTT",
			"node_spec": "Danau Citra memasang sensor pH merek A, sensor suhu merek B, dan katup merek C agar semuanya bisa saling bekerja tanpa terkunci vendor!",
			"col1_title": "1. PRINSIP INTEROPERABILITAS",
			"col1_opts": [
				"Protokol biner tertutup milik tiap pabrik",
				"Standar protokol & format data terbuka (mis. MQTT/Matter)",
				"Kunci perangkat pada 1 aplikasi eksklusif"
			],
			"col2_title": "2. TRANSPORT MQTT",
			"col2_opts": [
				"TCP Port 8883 (MQTT over TLS)",
				"ICMP Echo Saja",
				"Raw Analog 220V"
			],
			"col3_title": "3. TOPIK TELEMETRI TERSTRUKTUR",
			"col3_opts": [
				"danau/stasiun_utara/kualitas_air",
				"danau\\stasiun_utara\\kualitas_air",
				"danau stasiun utara"
			],
			"ans_1": 1,
			"ans_2": 0,
			"ans_3": 0,
			"explain": "Standar terbuka (seperti MQTT over TLS atau Matter) memungkinkan perangkat lintas merek bertukar data tanpa vendor lock-in."
		},
		{
			"id": "iot4-08",
			"title": "Kamera Pemantau Sampah Dermaga · Bandwidth Tinggi Jarak Dekat",
			"node_spec": "Kamera di atap pos dermaga (jarak 15 meter dari router, catu listrik PLN tetap) mengirim cuplikan citra kompresi ke server lokal!",
			"col1_title": "1. TEKNOLOGI NIRKABEL",
			"col1_opts": [
				"LoRa (laju bit sangat kecil ~kbps)",
				"WiFi (throughput tinggi jarak lokal)",
				"RFID Pasif Tanpa Daya"
			],
			"col2_title": "2. KEAMANAN KONEKSI",
			"col2_opts": [
				"WPA2/WPA3 + TLS untuk lindungi kerahasiaan & keutuhan",
				"WiFi Terbuka + Password Default admin/admin",
				"Tanpa Enkripsi Sama Sekali"
			],
			"col3_title": "3. TOPIK STATUS KAMERA",
			"col3_opts": [
				"danau/dermaga1/kamera/status",
				"danau:dermaga1:kamera",
				"danau-dermaga1-kamera"
			],
			"ans_1": 1,
			"ans_2": 0,
			"ans_3": 0,
			"explain": "Untuk jarak dekat dengan suplai listrik tetap dan laju data tinggi (citra), WiFi berenkripsi TLS jauh lebih sesuai dibanding LoRa."
		},
		{
			"id": "iot4-09",
			"title": "Pengiriman Perintah Katup Penting · Menghindari Kehilangan Paket",
			"node_spec": "Pusat kendali mengirim perintah penutupan katup ke gateway tepi danau; perintah wajib dikonfirmasi penerima minimal satu kali!",
			"col1_title": "1. JEMBATAN JARINGAN",
			"col1_opts": [
				"Gateway IoT Tepi Danau",
				"Termistor Pasif",
				"Baterai Koin Kosong"
			],
			"col2_title": "2. TINGKAT QOS MQTT",
			"col2_opts": [
				"QoS 0 (Fire and Forget, tanpa konfirmasi)",
				"QoS 1 (At Least Once, dikonfirmasi PUBACK)",
				"UDP Broadcast Tanpa Cek"
			],
			"col3_title": "3. TOPIK PERINTAH KATUP",
			"col3_opts": [
				"danau/pipa_selatan/katup/cmd",
				"danau.pipa_selatan.katup.cmd",
				"danau pipa selatan cmd"
			],
			"ans_1": 0,
			"ans_2": 1,
			"ans_3": 0,
			"explain": "QoS 1 pada MQTT menjamin pesan sampai setidaknya satu kali lewat konfirmasi PUBACK (meski penerima harus siap menangani duplikat)."
		},
		{
			"id": "iot4-10",
			"title": "Sensor Cuaca Bukit Jauh · Translasi LoRa ke Broker Cloud",
			"node_spec": "Stasiun curah hujan di bukit 4 km mengirim paket LoRa ke menara tepi danau untuk diteruskan sebagai topik MQTT ke server!",
			"col1_title": "1. FUNGSI MENARA TEPI",
			"col1_opts": [
				"Gateway LoRa-ke-IP/MQTT",
				"Motor Servo Pengaduk",
				"Sensor pH Kaca"
			],
			"col2_title": "2. KEAMANAN TRANSPOR WAN",
			"col2_opts": [
				"MQTT di atas TCP + TLS",
				"HTTP Polos dengan Password Bawaan",
				"FTP Anonim Terbuka"
			],
			"col3_title": "3. TOPIK CURAH HUJAN",
			"col3_opts": [
				"danau/bukit_utara/hujan_mm",
				"danau#bukit_utara#hujan",
				"danau,bukit,hujan"
			],
			"ans_1": 0,
			"ans_2": 0,
			"ans_3": 0,
			"explain": "Gateway menghubungkan jaringan radio non-IP (LoRa) ke jaringan IP dan meneruskan datanya secara aman lewat MQTT over TLS."
		},
	],

	# =========================================================================
	# 5. POS DASBOR TELEMETRI (10 soal) — Time-Series, Daya/Bitrate & OTA
	# Pemain mengklik TITIK WAKTU penting pada grafik Time-Series + memilih solusi!
	# =========================================================================
	"danau-5": [
		{
			"id": "iot5-01",
			"title": "Investigasi Lonjakan Anomali pH & Pemeriksaan Kualitas Data",
			"telemetry_spec": "Rentang normal pH: 6,5–8,5. Klik TITIK WAKTU pada grafik yang mengalami lonjakan tak wajar, lalu pilih langkah teknis pertama!",
			"y_label": "pH Air",
			"y_min": 4.0,
			"y_max": 12.0,
			"points": [
				{"t": "10:00", "v": 7.1},
				{"t": "10:05", "v": 7.2},
				{"t": "10:10", "v": 7.0},
				{"t": "10:15", "v": 11.4},
				{"t": "10:20", "v": 7.1},
				{"t": "10:25", "v": 7.2}
			],
			"ans_point": 3,
			"actions": [
				"Periksa kualitas data & kondisi fisik sensor di lapangan terlebih dahulu",
				"Naikkan batas alarm menjadi pH 14 agar grafik tidak merah",
				"Hapus seluruh basis data time-series selama satu tahun",
				"Ganti protokol TCP menjadi kabel audio analog"
			],
			"ans_action": 0,
			"explain": "Lonjakan sesaat 11,4 di 10:15 kemudian kembali 7,1 mengindikasikan gangguan sensor/derau, sehingga kondisi sensor & kualitas data harus diperiksa dulu."
		},
		{
			"id": "iot5-02",
			"title": "Audit Umur Baterai Pelampung (2000 mAh) & Mode Deep Sleep",
			"telemetry_spec": "Baterai 2000 mAh terkuras 10 mA kontinu (klik titik saat tegangan baterai menyentuh level terendah 3,2 V, lalu hitung umur & solusinya)!",
			"y_label": "V_Bat (V)",
			"y_min": 3.0,
			"y_max": 4.3,
			"points": [
				{"t": "H-1", "v": 4.15},
				{"t": "H-2", "v": 3.95},
				{"t": "H-4", "v": 3.75},
				{"t": "H-6", "v": 3.55},
				{"t": "H-7", "v": 3.40},
				{"t": "H-8", "v": 3.20}
			],
			"ans_point": 5,
			"actions": [
				"Bertahan 20 jam · Nyalakan WiFi terus-menerus tanpa tidur",
				"Bertahan ~200 jam (2000÷10) · Aktifkan Deep Sleep di sela pengukuran",
				"Bertahan 2000 jam · Naikkan kecerahan layar LCD maksimum",
				"Bertahan 50 jam · Kirim data mentah setiap milidetik"
			],
			"ans_action": 1,
			"explain": "Pada arus 10 mA, baterai 2000 mAh hanya bertahan 2000 ÷ 10 = 200 jam (~8 hari di H-8). Mode Deep Sleep mematikan peripheral agar tahan berbulan-bulan."
		},
		{
			"id": "iot5-03",
			"title": "Kalkulasi Laju Bit Telemetri (200 Byte / 5 Detik) & Hemat Bandwidth",
			"telemetry_spec": "Node mengirim paket 200 Byte tiap 5 detik (klik titik puncak trafik 200 B pada grafik, lalu tentukan laju bit bps & cara hematnya)!",
			"y_label": "Paket (B)",
			"y_min": 0.0,
			"y_max": 240.0,
			"points": [
				{"t": "00s", "v": 40.0},
				{"t": "05s", "v": 45.0},
				{"t": "10s", "v": 200.0},
				{"t": "15s", "v": 42.0},
				{"t": "20s", "v": 40.0},
				{"t": "25s", "v": 38.0}
			],
			"ans_point": 2,
			"actions": [
				"Laju = 40 bps · Buka koneksi TCP baru setiap milidetik",
				"Laju = 320 bps ((200×8)÷5) · Kirim hanya saat perubahan melewati ambang",
				"Laju = 1600 bps · Gandakan metadata di setiap paket",
				"Laju = 3200 bps · Kirim seluruh derau mentah tanpa jeda"
			],
			"ans_action": 1,
			"explain": "200 Byte = 1600 bit; dibagi 5 detik menghasilkan 320 bit/detik (bps). Mengirim data hanya saat nilai melewati ambang memangkas pemakaian bandwidth."
		},
		{
			"id": "iot5-04",
			"title": "Deteksi Peringatan Keasaman Danau · Penurunan di Bawah Ambang 6,5",
			"telemetry_spec": "Batas normal pH air danau adalah 6,5–8,5. Klik titik waktu PERTAMA kali pH turun melewati batas bawah 6,5, lalu pilih respons sistem!",
			"y_label": "pH Danau",
			"y_min": 5.5,
			"y_max": 8.8,
			"points": [
				{"t": "08:00", "v": 7.2},
				{"t": "09:00", "v": 6.9},
				{"t": "10:00", "v": 6.6},
				{"t": "11:00", "v": 6.2},
				{"t": "12:00", "v": 6.7},
				{"t": "13:00", "v": 7.0}
			],
			"ans_point": 3,
			"actions": [
				"Anggap normal karena 6,2 masih berada di bawah 8,5",
				"Bunyikan peringatan asam karena 6,2 berada di bawah batas bawah 6,5",
				"Peringatkan bahwa air terlalu basa melewati batas atas",
				"Matikan pencatatan waktu (timestamp) pada database"
			],
			"ans_action": 1,
			"explain": "Pada pukul 11:00 nilai pH 6,2 jatuh di bawah batas bawah 6,5 sehingga sistem monitoring wajib membangkitkan peringatan keasaman."
		},
		{
			"id": "iot5-05",
			"title": "Keamanan Pembaruan Firmware OTA · Kegagalan Boot & Partisi A/B",
			"telemetry_spec": "Setelah update OTA v2.4, detak heartbeat node jatuh ke 0 pada satu titik waktu! Klik titik mati tersebut & pilih pengaman OTA!",
			"y_label": "Heartbeat",
			"y_min": 0.0,
			"y_max": 100.0,
			"points": [
				{"t": "14:00", "v": 98.0},
				{"t": "14:10", "v": 99.0},
				{"t": "14:20", "v": 97.0},
				{"t": "14:30", "v": 98.0},
				{"t": "14:40", "v": 0.0},
				{"t": "14:50", "v": 96.0}
			],
			"ans_point": 4,
			"actions": [
				"Terima berkas firmware anonim tanpa tanda tangan digital",
				"Verifikasi Digital Signature firmware + gunakan Partisi A/B untuk rollback",
				"Hapus bootloader agar perangkat tidak pernah bisa di-update lagi",
				"Simpan satu partisi saja dan timpa langsung saat baterai 1%"
			],
			"ans_action": 1,
			"explain": "Tanda tangan digital memastikan keaslian firmware sebelum dipasang, sedangkan partisi ganda A/B memungkinkan rollback otomatis jika update gagal boot (14:40)."
		},
		{
			"id": "iot5-06",
			"title": "Manajemen Penyimpanan Time-Series · Lonjakan Kapasitas Disk",
			"telemetry_spec": "Pemakaian disk database time-series menyentuh 95% di titik akhir grafik! Klik titik 95% tersebut dan pilih strategi retensi yang efisien!",
			"y_label": "Disk (%)",
			"y_min": 10.0,
			"y_max": 100.0,
			"points": [
				{"t": "Bln-1", "v": 22.0},
				{"t": "Bln-2", "v": 38.0},
				{"t": "Bln-3", "v": 54.0},
				{"t": "Bln-4", "v": 71.0},
				{"t": "Bln-5", "v": 83.0},
				{"t": "Bln-6", "v": 95.0}
			],
			"ans_point": 5,
			"actions": [
				"Simpan data mentah beresolusi penuh terbaru, dan simpan agregat untuk data lama",
				"Hapus seluruh catatan sejarah danau tanpa menyisakan ringkasan",
				"Gandakan seluruh tabel mentah ke tiga server yang sama",
				"Hapus kolom timestamp dari semua rekaman time-series"
			],
			"ans_action": 0,
			"explain": "Ciri time-series adalah pasangan nilai + timestamp; ruang dihemat lewat downsampling/retensi: data terbaru tetap mentah, data lama diringkas menjadi agregat."
		},
		{
			"id": "iot5-07",
			"title": "Audit Keamanan Perangkat Lapangan · Serangan Login Brutal",
			"telemetry_spec": "Grafik mencatat lonjakan 85 percobaan akses asing pada satu jam tertentu! Klik titik serangan itu dan pilih pengamanan perangkat IoT!",
			"y_label": "Login Gagal",
			"y_min": 0.0,
			"y_max": 100.0,
			"points": [
				{"t": "01:00", "v": 2.0},
				{"t": "02:00", "v": 85.0},
				{"t": "03:00", "v": 3.0},
				{"t": "04:00", "v": 1.0},
				{"t": "05:00", "v": 2.0},
				{"t": "06:00", "v": 1.0}
			],
			"ans_point": 1,
			"actions": [
				"Biarkan password bawaan pabrik (admin/1234) agar mudah diingat teknisi",
				"Ganti kredensial bawaan pabrik, aktifkan TLS, dan pisahkan VLAN perangkat",
				"Buka port Telnet 23 ke seluruh internet publik",
				"Kirim password perangkat sebagai teks biasa di topik MQTT publik"
			],
			"ans_action": 1,
			"explain": "Membiarkan password bawaan pabrik adalah celah paling berbahaya pada IoT; wajib diganti saat instalasi disertai TLS dan segmentasi jaringan."
		},
		{
			"id": "iot5-08",
			"title": "Analisis Latensi End-to-End · Keterlambatan Alarm Pipa",
			"telemetry_spec": "Latensi pengiriman melonjak menjadi 3400 ms (melewati batas darurat 2000 ms)! Klik titik lonjakan latensi & pilih arsitektur perbaikannya!",
			"y_label": "Latensi (ms)",
			"y_min": 0.0,
			"y_max": 3800.0,
			"points": [
				{"t": "T1", "v": 120.0},
				{"t": "T2", "v": 140.0},
				{"t": "T3", "v": 135.0},
				{"t": "T4", "v": 150.0},
				{"t": "T5", "v": 3400.0},
				{"t": "T6", "v": 160.0}
			],
			"ans_point": 4,
			"actions": [
				"Pindahkan logika deteksi alarm kritis ke Edge Gateway lokal dekat sensor",
				"Tambahkan 5 perantara server cloud lagi sebelum memicu sirine",
				"Tunda pengiriman data sampai baterai diisi ulang minggu depan",
				"Perbesar ukuran setiap paket dengan lampiran gambar mentah"
			],
			"ans_action": 0,
			"explain": "Latensi adalah waktu tunda sejak data dikirim hingga diproses; memproses alarm kritis di Edge menjaga respons di bawah 2 detik walau WAN padat (T5)."
		},
		{
			"id": "iot5-09",
			"title": "Perhitungan Kapasitas Baterai Surya · Konsumsi Rata-Rata 25 mA",
			"telemetry_spec": "Saat mendung panjang, arus baterai naik ke puncak 25 mA pada satu titik grafik (kapasitas 2500 mAh). Klik titik 25 mA & hitung ketahanannya!",
			"y_label": "Arus (mA)",
			"y_min": 0.0,
			"y_max": 30.0,
			"points": [
				{"t": "Pagi", "v": 8.0},
				{"t": "Siang", "v": 9.0},
				{"t": "Sore", "v": 25.0},
				{"t": "Malam", "v": 10.0},
				{"t": "Dini", "v": 8.0},
				{"t": "Subuh", "v": 7.0}
			],
			"ans_point": 2,
			"actions": [
				"Jika terus 25 mA, baterai 2500 mAh bertahan ~100 jam (2500 ÷ 25)",
				"Jika terus 25 mA, baterai 2500 mAh bertahan 62.500 jam",
				"Jika terus 25 mA, baterai habis dalam 10 menit",
				"Kapasitas mAh tidak memiliki kaitan dengan konsumsi arus mA"
			],
			"ans_action": 0,
			"explain": "Estimasi waktu pakai baterai dihitung dari Kapasitas ÷ Arus = 2500 mAh ÷ 25 mA = 100 jam."
		},
		{
			"id": "iot5-10",
			"title": "Fungsi Dasbor Monitoring IoT & Pemulihan Sensor Offline",
			"telemetry_spec": "Pada satu titik waktu, jumlah node aktif turun dari 12 menjadi 9 node! Klik titik penurunan tersebut & tentukan peran tepat dasbor IoT!",
			"y_label": "Node Aktif",
			"y_min": 6.0,
			"y_max": 13.0,
			"points": [
				{"t": "06:00", "v": 12.0},
				{"t": "07:00", "v": 12.0},
				{"t": "08:00", "v": 9.0},
				{"t": "09:00", "v": 12.0},
				{"t": "10:00", "v": 12.0},
				{"t": "11:00", "v": 12.0}
			],
			"ans_point": 2,
			"actions": [
				"Dasbor menggantikan seluruh database sehingga data lama otomatis dihapus",
				"Dasbor menyajikan metrik & status perangkat visual agar gangguan 08:00 cepat ditindak",
				"Dasbor otomatis mengubah sensor analog menjadi aktuator hidrolik",
				"Dasbor menghapus kebutuhan broker dan jaringan pada seluruh node"
			],
			"ans_action": 1,
			"explain": "Dashboard monitoring menampilkan nilai telemetri dan status kesehatan perangkat secara visual real-time, melengkapi basis data riwayat."
		},
	],
}


static func pool_of(challenge_id: String) -> Array:
	return POOLS.get(challenge_id, [])
