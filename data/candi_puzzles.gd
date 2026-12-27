class_name CandiPuzzles
extends RefCounted
## Bank 40 soal visual interaktif Kriptografi untuk Map 4 (Candi Kuno).
## Seluruh skenario murni materi ilmu Kriptografi (Enkripsi Bitwise XOR,
## Enkripsi/Dekripsi Polialfabetik Vigenère, Matematika & Arsitektur RSA,
## serta Audit SHA-256, HMAC, Password Salting, AES-GCM & Sertifikat TLS).
## Meja Sandi (candi-2, Cakram Caesar) tetap memakai CipherWheelPuzzle asli.

const POOLS := {
	# =========================================================================
	# 1. PRASASTI TUA (10 soal) — Enkripsi & Dekripsi Bitwise XOR 8-Bit (⊕)
	# Aturan XOR: Bit SAMA (0⊕0, 1⊕1) = 0  |  Bit BEDA (0⊕1, 1⊕0) = 1
	# =========================================================================
	"candi-1": [
		{
			"id": "cr1-01",
			"title": "Enkripsi XOR 8-Bit · Menyandikan Karakter ASCII 'A'",
			"prompt": "Enkripsikan byte Plaintext 'A' (0x41) dengan Secret Key (0xAC) memakai operasi XOR (P ⊕ K)!",
			"row_a_label": "PLAINTEXT P (0x41)",
			"row_b_label": "SECRET KEY K (0xAC)",
			"out_label": "CIPHERTEXT C = P ⊕ K",
			"bits_a": "01000001",
			"bits_b": "10101100",
			"answer": "11101101",
			"explain": "Pada operasi XOR, bit yang sama menghasilkan 0 dan bit berbeda menghasilkan 1, sehingga 01000001 ⊕ 10101100 = 11101101 (0xED)."
		},
		{
			"id": "cr1-02",
			"title": "Enkripsi XOR 8-Bit · Tahap AddRoundKey pada AES",
			"prompt": "Pada cipher blok AES, byte data digabung dengan Round Key memakai XOR. Hitung hasil State ⊕ RoundKey!",
			"row_a_label": "DATA STATE (0xCA)",
			"row_b_label": "ROUND KEY (0x5C)",
			"out_label": "CIPHER STATE = S ⊕ K",
			"bits_a": "11001010",
			"bits_b": "01011100",
			"answer": "10010110",
			"explain": "AddRoundKey mengenkripsi tiap bit dengan XOR: 11001010 ⊕ 01011100 menghasilkan 10010110 (0x96)."
		},
		{
			"id": "cr1-03",
			"title": "Dekripsi Simetris XOR · Memulihkan Plaintext dari Ciphertext",
			"prompt": "Sifat simetris XOR: meng-XOR Ciphertext dengan Kunci yang sama akan mengembalikan Plaintext (P = C ⊕ K)!",
			"row_a_label": "CIPHERTEXT C (0xED)",
			"row_b_label": "SECRET KEY K (0xAC)",
			"out_label": "PLAINTEXT P = C ⊕ K",
			"bits_a": "11101101",
			"bits_b": "10101100",
			"answer": "01000001",
			"explain": "Karena (P ⊕ K) ⊕ K = P, meng-XOR ciphertext 11101101 dengan kunci 10101100 mengembalikan plaintext asli 01000001 ('A')."
		},
		{
			"id": "cr1-04",
			"title": "Enkripsi One-Time Pad · Menyandikan Byte Pesan 'S'",
			"prompt": "Enkripsikan Plaintext 'S' (0x53) menggunakan kunci acak One-Time Pad (0xF0) lewat gerbang XOR!",
			"row_a_label": "PLAINTEXT P (0x53)",
			"row_b_label": "OTP KEY K (0xF0)",
			"out_label": "CIPHERTEXT C = P ⊕ K",
			"bits_a": "01010011",
			"bits_b": "11110000",
			"answer": "10100011",
			"explain": "Empat bit kiri dibalik oleh kunci 1111 dan empat bit kanan tetap oleh 0000, menghasilkan ciphertext 10100011 (0xA3)."
		},
		{
			"id": "cr1-05",
			"title": "Dekripsi Stream Cipher (Mode CTR) · Membuka Blok Sensor",
			"prompt": "Dekripsikan byte Ciphertext (0x9E) menggunakan aliran kunci Keystream (0x35) dengan operasi C ⊕ K!",
			"row_a_label": "CIPHERTEXT C (0x9E)",
			"row_b_label": "KEYSTREAM K (0x35)",
			"out_label": "PLAINTEXT P = C ⊕ K",
			"bits_a": "10011110",
			"bits_b": "00110101",
			"answer": "10101011",
			"explain": "Pada stream cipher dan AES-CTR, dekripsi identik dengan enkripsi: C ⊕ Keystream = 10101011 (0xAB)."
		},
		{
			"id": "cr1-06",
			"title": "Known-Plaintext Attack · Membongkar Keystream dari Pasangan P & C",
			"prompt": "Penyerang mengetahui Plaintext (0x4B) beserta Ciphertext-nya (0xD2). Hitung P ⊕ C untuk mengekstrak Keystream!",
			"row_a_label": "KNOWN PLAINTEXT (0x4B)",
			"row_b_label": "CIPHERTEXT (0xD2)",
			"out_label": "BOCORAN KEY = P ⊕ C",
			"bits_a": "01001011",
			"bits_b": "11010010",
			"answer": "10011001",
			"explain": "Karena C = P ⊕ K maka K = P ⊕ C = 10011001 (0x99). Inilah alasan keystream/IV tidak boleh dipakai ulang pada pesan lain!"
		},
		{
			"id": "cr1-07",
			"title": "Enkripsi XOR 8-Bit · Menyandikan Paket Telemetri Air",
			"prompt": "Lakukan enkripsi simetris XOR antara byte Plaintext (0x39) dan kunci sesi (0xA7)!",
			"row_a_label": "PLAINTEXT P (0x39)",
			"row_b_label": "SESSION KEY K (0xA7)",
			"out_label": "CIPHERTEXT C = P ⊕ K",
			"bits_a": "00111001",
			"bits_b": "10100111",
			"answer": "10011110",
			"explain": "Perbandingan bit demi bit 00111001 ⊕ 10100111 menghasilkan ciphertext 10011110 (0x9E)."
		},
		{
			"id": "cr1-08",
			"title": "Dekripsi Simetris XOR · Membaca Karakter Header 'H'",
			"prompt": "Gunakan kunci simetris bersama (0x2D) untuk mendekripsi Ciphertext (0x65) menjadi byte karakter asli!",
			"row_a_label": "CIPHERTEXT C (0x65)",
			"row_b_label": "SHARED KEY K (0x2D)",
			"out_label": "PLAINTEXT P = C ⊕ K",
			"bits_a": "01100101",
			"bits_b": "00101101",
			"answer": "01001000",
			"explain": "Hasil 01100101 ⊕ 00101101 adalah 01001000 (0x48), yaitu kode ASCII huruf 'H'."
		},
		{
			"id": "cr1-09",
			"title": "Analisis Bahaya Reuse IV · Ekstraksi Aliran Kunci (P ⊕ C)",
			"prompt": "Operator salah memakai ulang IV yang sama! Dari Plaintext (0xF4) dan Ciphertext (0x57), temukan Keystream-nya!",
			"row_a_label": "PLAINTEXT P (0xF4)",
			"row_b_label": "CIPHERTEXT C (0x57)",
			"out_label": "KEYSTREAM K = P ⊕ C",
			"bits_a": "11110100",
			"bits_b": "01010111",
			"answer": "10100011",
			"explain": "Pengulangan IV pada stream/CTR membuat penyerang dapat mengekstrak keystream K = P ⊕ C = 10100011 untuk membuka pesan berikutnya."
		},
		{
			"id": "cr1-10",
			"title": "Dekripsi XOR Bitmask · Kunci Inversi Penuh (0xFF)",
			"prompt": "Dekripsikan Ciphertext (0xB4) dengan kunci 11111111 (0xFF). Perhatikan efek XOR terhadap bit bernilai 1!",
			"row_a_label": "CIPHERTEXT C (0xB4)",
			"row_b_label": "KEY MASK K (0xFF)",
			"out_label": "PLAINTEXT P = C ⊕ K",
			"bits_a": "10110100",
			"bits_b": "11111111",
			"answer": "01001011",
			"explain": "Meng-XOR bit apa pun dengan 1 selalu membalik nilainya (inversi NOT), sehingga 10110100 ⊕ 11111111 = 01001011 (0x4B)."
		},
	],

	# =========================================================================
	# 3. RELIEF SANDI (10 soal) — Enkripsi & Dekripsi Polialfabetik Vigenère
	# A=0, B=1, ..., Z=25. Enkripsi: C=(P+K) mod 26 | Dekripsi: P=(C-K) mod 26
	# =========================================================================
	"candi-3": [
		{
			"id": "cr3-01",
			"title": "Enkripsi Vigenère · Plaintext 'DATA' dengan Key 'BCDF'",
			"mode": "encrypt",
			"input_word": "DATA",
			"key_word": "BCDF",
			"answer": "ECWF",
			"note": "Perhatikan: dua huruf 'A' pada DATA berubah menjadi dua huruf ciphertext berbeda ('C' dan 'F')!",
			"explain": "Dengan A=0: D(3)+B(1)=E(4), A(0)+C(2)=C(2), T(19)+D(3)=W(22), A(0)+F(5)=F(5) sehingga menghasilkan ciphertext ECWF."
		},
		{
			"id": "cr3-02",
			"title": "Dekripsi Vigenère · Ciphertext 'ECWF' dengan Key 'BCDF'",
			"mode": "decrypt",
			"input_word": "ECWF",
			"key_word": "BCDF",
			"answer": "DATA",
			"note": "Dekripsi Vigenère mengurangi indeks tiap huruf ciphertext dengan indeks huruf Key: P = (C − K) mod 26.",
			"explain": "Geser mundur sesuai Key BCDF (-1,-2,-3,-5): E→D, C→A, W→T, F→A sehingga kembali terbaca plaintext DATA."
		},
		{
			"id": "cr3-03",
			"title": "Enkripsi Vigenère · Plaintext 'KODE' dengan Key 'CBDC'",
			"mode": "encrypt",
			"input_word": "KODE",
			"key_word": "CBDC",
			"answer": "MPGG",
			"note": "Dua huruf plaintext berbeda ('D' dan 'E') bisa berubah menjadi huruf ciphertext yang sama ('G')!",
			"explain": "K(10)+C(2)=M(12), O(14)+B(1)=P(15), D(3)+D(3)=G(6), dan E(4)+C(2)=G(6), menghasilkan ciphertext MPGG."
		},
		{
			"id": "cr3-04",
			"title": "Dekripsi Vigenère · Ciphertext 'MPGG' dengan Key 'CBDC'",
			"mode": "decrypt",
			"input_word": "MPGG",
			"key_word": "CBDC",
			"answer": "KODE",
			"note": "Walaupun pilar 3 dan 4 sama-sama berhuruf 'G', kunci berbeda mengubahnya kembali ke dua huruf berbeda!",
			"explain": "M(12)-2=K(10), P(15)-1=O(14), G(6)-3=D(3), G(6)-2=E(4) sehingga terdekripsi menjadi KODE."
		},
		{
			"id": "cr3-05",
			"title": "Enkripsi Vigenère · Plaintext 'AMAN' dengan Key 'DCFE'",
			"mode": "encrypt",
			"input_word": "AMAN",
			"key_word": "DCFE",
			"answer": "DOFR",
			"note": "Enkripsi polialfabetik menyamarkan frekuensi huruf vokal 'A' menggunakan pergeseran tiap posisi.",
			"explain": "A(0)+D(3)=D(3), M(12)+C(2)=O(14), A(0)+F(5)=F(5), N(13)+E(4)=R(17) menghasilkan ciphertext DOFR."
		},
		{
			"id": "cr3-06",
			"title": "Dekripsi Vigenère · Ciphertext 'ICVL' dengan Key 'BCDE'",
			"mode": "decrypt",
			"input_word": "ICVL",
			"key_word": "BCDE",
			"answer": "HASH",
			"note": "Kurangi posisi huruf sandi dengan nilai kunci B=1, C=2, D=3, E=4 secara berurutan.",
			"explain": "I(8)-1=H(7), C(2)-2=A(0), V(21)-3=S(18), L(11)-4=H(7) mengembalikan istilah kriptografi HASH."
		},
		{
			"id": "cr3-07",
			"title": "Enkripsi Vigenère Modulo 26 · Plaintext 'BYTE' + Key 'CDCD'",
			"mode": "encrypt",
			"input_word": "BYTE",
			"key_word": "CDCD",
			"answer": "DBVH",
			"note": "Kunci 'CD' diulang menjadi 'CDCD'. Ingat sifat modulo 26: melewati huruf Z akan memutar kembali ke A!",
			"explain": "B(1)+2=D(3), Y(24)+3 = 27 mod 26 = 1 (B), T(19)+2=V(21), dan E(4)+3=H(7) sehingga diperoleh DBVH."
		},
		{
			"id": "cr3-08",
			"title": "Dekripsi Vigenère Modulo 26 · Ciphertext 'DBVH' − Key 'CDCD'",
			"mode": "decrypt",
			"input_word": "DBVH",
			"key_word": "CDCD",
			"answer": "BYTE",
			"note": "Saat mundur melewati huruf A(0), perhitungan modulo 26 memutar balik ke huruf Z(25) lalu Y(24)!",
			"explain": "D(3)-2=B(1), B(1)-3 = -2 mod 26 = 24 (Y), V(21)-2=T(19), H(7)-3=E(4) mengembalikan plaintext BYTE."
		},
		{
			"id": "cr3-09",
			"title": "Enkripsi Vigenère · Plaintext 'SALT' dengan Key 'CEBD'",
			"mode": "encrypt",
			"input_word": "SALT",
			"key_word": "CEBD",
			"answer": "UEMW",
			"note": "Gunakan rumus C = (P + K) mod 26 dengan penggaris indeks A=0 sampai Z=25 di atas.",
			"explain": "S(18)+C(2)=U(20), A(0)+E(4)=E(4), L(11)+B(1)=M(12), T(19)+D(3)=W(22) menghasilkan ciphertext UEMW."
		},
		{
			"id": "cr3-10",
			"title": "Dekripsi Vigenère · Ciphertext Kembar 'QQII' − Key 'DCFE'",
			"mode": "decrypt",
			"input_word": "QQII",
			"key_word": "DCFE",
			"answer": "NODE",
			"note": "Ciphertext tampak berulang ('QQII'), padahal setelah didekripsi keempat huruf aslinya berbeda semua!",
			"explain": "Q(16)-3=N(13), Q(16)-2=O(14), I(8)-5=D(3), I(8)-4=E(4) menghasilkan plaintext NODE."
		},
	],

	# =========================================================================
	# 4. GAPURA TERKUNCI (10 soal) — Laboratorium Algoritma RSA & Asimetris
	# Meliputi p, q, n = p*q, phi(n) = (p-1)(q-1), e, d, C = M^e mod n,
	# M = C^d mod n, Digital Signature RSA, dan Enkripsi Hibrida TLS (RSA+AES).
	# =========================================================================
	"candi-4": [
		{
			"id": "cr4-01",
			"title": "RSA Key Generation · Menghitung Modulus n & Totient φ(n)",
			"story": "Pembangkitan kunci RSA dimulai dari dua bilangan prima rahasia: p = 3 dan q = 11. Tentukan Modulus Publik (n) serta Totient Euler φ(n)!",
			"slot1_label": "TAHAP 1 · Modulus Publik  n = p × q",
			"slot2_label": "TAHAP 2 · Totient Euler  φ(n) = (p−1)(q−1)",
			"keys": [
				{"id": "n_33", "name": "n = 3 × 11 = 33", "kind": "pub"},
				{"id": "phi_20", "name": "φ(n) = 2 × 10 = 20", "kind": "priv"},
				{"id": "n_14", "name": "n = 3 + 11 = 14", "kind": "pub"},
				{"id": "phi_32", "name": "φ(n) = 33 − 1 = 32", "kind": "priv"},
			],
			"ans_1": "n_33",
			"ans_2": "phi_20",
			"explain": "Pada RSA dengan p=3 dan q=11, modulus publik adalah n = p×q = 33, sedangkan φ(n) = (3−1)(11−1) = 20 dipakai menghitung kunci privat."
		},
		{
			"id": "cr4-02",
			"title": "RSA Key Generation · Mencari Eksponen Kunci Privat (d)",
			"story": "Diketahui parameter RSA: p = 3, q = 11, n = 33, φ(n) = 20, dan Eksponen Publik e = 3. Pilih syarat kongruensi RSA lalu tentukan nilai Kunci Privat d!",
			"slot1_label": "TAHAP 1 · Syarat Matematis Kunci Privat d",
			"slot2_label": "TAHAP 2 · Nilai Eksponen Privat d",
			"keys": [
				{"id": "eq_ok", "name": "(e × d) mod φ(n) = 1  →  (3 × d) mod 20 = 1", "kind": "pub"},
				{"id": "d_7", "name": "d = 7   (sebab 3 × 7 = 21, sisa bagi 20 = 1)", "kind": "priv"},
				{"id": "eq_bad", "name": "(e + d) mod n = 0  →  (3 + d) mod 33 = 0", "kind": "pub"},
				{"id": "d_5", "name": "d = 5   (sebab 3 × 5 = 15, sisa bagi 20 = 15)", "kind": "priv"},
			],
			"ans_1": "eq_ok",
			"ans_2": "d_7",
			"explain": "Kunci privat d adalah invers perkalian e terhadap modulo φ(n): karena 3 × 7 = 21 ≡ 1 (mod 20), maka d = 7."
		},
		{
			"id": "cr4-03",
			"title": "Enkripsi RSA · Menyandikan Pesan M = 2 dengan Kunci Publik (e=3, n=33)",
			"story": "Enkripsikan nilai Plaintext M = 2 memakai Kunci Publik RSA penerima (e = 3, n = 33). Pasang rumus enkripsi RSA yang benar beserta hasil Ciphertext C!",
			"slot1_label": "TAHAP 1 · Rumus Enkripsi RSA",
			"slot2_label": "TAHAP 2 · Nilai Ciphertext C",
			"keys": [
				{"id": "f_enc", "name": "C = M^e mod n  =  2³ mod 33", "kind": "pub"},
				{"id": "c_8", "name": "C = 8   (2³ = 8, sisa bagi 33 = 8)", "kind": "hash"},
				{"id": "f_bad", "name": "C = (M × e) mod n  =  (2 × 3) mod 33", "kind": "pub"},
				{"id": "c_6", "name": "C = 6   (2 × 3 = 6, sisa bagi 33 = 6)", "kind": "priv"},
			],
			"ans_1": "f_enc",
			"ans_2": "c_8",
			"explain": "Enkripsi RSA memangkatkan pesan M dengan eksponen publik e modulo n: C = 2³ mod 33 = 8."
		},
		{
			"id": "cr4-04",
			"title": "Dekripsi RSA · Membuka Ciphertext C = 2 dengan Kunci Privat (d=3, n=15)",
			"story": "Pada RSA (p=3, q=5, n=15, φ=8, e=3, d=3), diterima Ciphertext C = 2. Pasang rumus dekripsi RSA lalu hitung nilai Plaintext M!",
			"slot1_label": "TAHAP 1 · Rumus Dekripsi RSA",
			"slot2_label": "TAHAP 2 · Nilai Plaintext M",
			"keys": [
				{"id": "f_dec", "name": "M = C^d mod n  =  2³ mod 15", "kind": "priv"},
				{"id": "m_8", "name": "M = 8   (2³ = 8, sisa bagi 15 = 8)", "kind": "hash"},
				{"id": "f_bad", "name": "M = (C + d) mod n  =  (2 + 3) mod 15", "kind": "pub"},
				{"id": "m_5", "name": "M = 5   (2 + 3 = 5, sisa bagi 15 = 5)", "kind": "priv"},
			],
			"ans_1": "f_dec",
			"ans_2": "m_8",
			"explain": "Dekripsi RSA menghitung M = C^d mod n = 2³ mod 15 = 8. Bila diuji balik, 8³ = 512 ≡ 2 (mod 15)."
		},
		{
			"id": "cr4-05",
			"title": "Enkripsi RSA Modulo · Pesan M = 4 dengan Kunci Publik (e=3, n=33)",
			"story": "Enkripsikan pesan M = 4 memakai Kunci Publik RSA (e = 3, n = 33). Hitung hasil perpangkatan M^e terlebih dahulu, lalu ambil sisa baginya terhadap n = 33!",
			"slot1_label": "TAHAP 1 · Perpangkatan M^e",
			"slot2_label": "TAHAP 2 · Sisa Bagi  C = M^e mod 33",
			"keys": [
				{"id": "pow_64", "name": "M^e = 4³ = 64", "kind": "pub"},
				{"id": "mod_31", "name": "C = 31   (64 = 1 × 33 + 31)", "kind": "hash"},
				{"id": "pow_12", "name": "M × e = 4 × 3 = 12", "kind": "pub"},
				{"id": "mod_1", "name": "C = 1   (64 ÷ 33 = 1 bulat)", "kind": "priv"},
			],
			"ans_1": "pow_64",
			"ans_2": "mod_31",
			"explain": "4³ = 64, kemudian 64 dibagi 33 bersisa 31, sehingga Ciphertext RSA yang dikirim adalah C = 31."
		},
		{
			"id": "cr4-06",
			"title": "RSA Key Generation · Bilangan Prima p = 5 dan q = 7",
			"story": "Server membuat pasangan kunci RSA baru dengan memilih prima p = 5 dan q = 7. Tentukan nilai Modulus Publik n dan nilai Totient φ(n)!",
			"slot1_label": "TAHAP 1 · Modulus Publik  n = p × q",
			"slot2_label": "TAHAP 2 · Totient Euler  φ(n) = (p−1)(q−1)",
			"keys": [
				{"id": "n_35", "name": "n = 5 × 7 = 35", "kind": "pub"},
				{"id": "phi_24", "name": "φ(n) = 4 × 6 = 24", "kind": "priv"},
				{"id": "n_12", "name": "n = 5 + 7 = 12", "kind": "pub"},
				{"id": "phi_34", "name": "φ(n) = 35 − 1 = 34", "kind": "priv"},
			],
			"ans_1": "n_35",
			"ans_2": "phi_24",
			"explain": "Modulus n = 5 × 7 = 35 diumumkan sebagai bagian kunci publik, sedangkan φ(35) = (5−1)(7−1) = 24 dirahasiakan untuk menghitung d."
		},
		{
			"id": "cr4-07",
			"title": "Kerahasiaan RSA · Mengirim Kunci Sesi Rahasia dari Alice ke Bob",
			"story": "Alice ingin mengirim pesan terenkripsi RSA kepada Bob agar HANYA Bob yang sanggup mendekripsinya. Pilih pasangan kunci pada sisi Alice dan sisi Bob!",
			"slot1_label": "TAHAP 1 · Enkripsi Pesan (oleh Alice)",
			"slot2_label": "TAHAP 2 · Dekripsi Pesan (oleh Bob)",
			"keys": [
				{"id": "pub_bob", "name": "Kunci Publik Bob  (e_Bob, n_Bob)", "kind": "pub"},
				{"id": "priv_bob", "name": "Kunci Privat Bob  (d_Bob, n_Bob)", "kind": "priv"},
				{"id": "pub_alice", "name": "Kunci Publik Alice  (e_Alice, n_Alice)", "kind": "pub"},
				{"id": "priv_alice", "name": "Kunci Privat Alice  (d_Alice, n_Alice)", "kind": "priv"},
			],
			"ans_1": "pub_bob",
			"ans_2": "priv_bob",
			"explain": "Kerahasiaan asimetris dicapai dengan mengenkripsi memakai Kunci Publik penerima (Bob) sehingga hanya Kunci Privat Bob yang dapat membukanya."
		},
		{
			"id": "cr4-08",
			"title": "Tanda Tangan Digital RSA · Pembuktian Keaslian & Integritas",
			"story": "Server pusat menandatangani hash SHA-256 dokumen resmi menggunakan RSA agar semua klien dapat membuktikan dokumen itu asli dari Server!",
			"slot1_label": "TAHAP 1 · Penandatanganan Hash (oleh Server)",
			"slot2_label": "TAHAP 2 · Verifikasi Signature (oleh Klien)",
			"keys": [
				{"id": "sig_priv", "name": "S = H(M)^d mod n  (Kunci Privat Server)", "kind": "priv"},
				{"id": "sig_pub", "name": "H'(M) = S^e mod n  (Kunci Publik Server)", "kind": "pub"},
				{"id": "bad_pub", "name": "Enkripsi memakai Kunci Publik Klien", "kind": "pub"},
				{"id": "bad_priv", "name": "Verifikasi memakai Kunci Privat Klien", "kind": "priv"},
			],
			"ans_1": "sig_priv",
			"ans_2": "sig_pub",
			"explain": "Pada Digital Signature RSA, penanda menghitung signature atas hash pesan dengan Kunci Privatnya, lalu publik memverifikasi memakai Kunci Publik penanda."
		},
		{
			"id": "cr4-09",
			"title": "Enkripsi Hibrida TLS / HTTPS · Menggabungkan Asimetris & Simetris",
			"story": "Kriptografi asimetris (RSA/ECDHE) relatif lambat untuk data besar, sedangkan cipher simetris (AES) sangat cepat. Bagaimana protokol TLS/HTTPS membagi peran keduanya?",
			"slot1_label": "TAHAP 1 · Handshake Awal Koneksi TLS",
			"slot2_label": "TAHAP 2 · Enkripsi Aliran Data Aplikasi",
			"keys": [
				{"id": "tls_asym", "name": "Asimetris (RSA/ECDHE): Autentikasi & Sepakati Session Key", "kind": "pub"},
				{"id": "tls_sym", "name": "Simetris (AES-256-GCM): Enkripsi Cepat Seluruh Data Sesi", "kind": "hash"},
				{"id": "tls_md5", "name": "Fungsi Hash MD5: Mengenkripsi halaman web bolak-balik", "kind": "priv"},
				{"id": "tls_rsa_all", "name": "RSA Murni: Mengenkripsi video berukuran gigabyte tiap blok", "kind": "pub"},
			],
			"ans_1": "tls_asym",
			"ans_2": "tls_sym",
			"explain": "TLS menggunakan kriptografi asimetris pada saat handshake untuk menyepakati kunci sesi secara aman, lalu memakai cipher simetris AES/ChaCha20 untuk data utama."
		},
		{
			"id": "cr4-10",
			"title": "Skalabilitas Distribusi Kunci · Simetris vs Asimetris RSA (10 Pengguna)",
			"story": "Jika 10 peneliti perlu berkomunikasi aman satu sama lain secara berpasangan, bandingkan kebutuhan kunci pada sistem Simetris murni vs Asimetris RSA!",
			"slot1_label": "SKEMA 1 · Enkripsi Simetris  n(n−1)/2",
			"slot2_label": "SKEMA 2 · Kriptografi Kunci Publik RSA",
			"keys": [
				{"id": "sym_45", "name": "45 Kunci Rahasia Bersama  (10 × 9 ÷ 2 pasangan)", "kind": "priv"},
				{"id": "asym_10", "name": "10 Pasang Kunci  (tiap orang 1 Publik + 1 Privat)", "kind": "pub"},
				{"id": "sym_1", "name": "1 Kunci Publik terbuka untuk mendekripsi semua pesan", "kind": "pub"},
				{"id": "asym_0", "name": "Tanpa kunci sama sekali menggunakan Base64", "kind": "hash"},
			],
			"ans_1": "sym_45",
			"ans_2": "asym_10",
			"explain": "Enkripsi simetris membutuhkan n(n−1)/2 = 45 kunci rahasia untuk 10 orang, sedangkan pada RSA tiap orang cukup memiliki 1 pasang kunci (Publik & Privat)."
		},
	],

	# =========================================================================
	# 5. SUMUR PESAN (10 soal) — Konsol Audit Paket & Protokol Kriptografi
	# SHA-256 vs MD5 Collision, Avalanche Effect, Argon2 + Salt, AES-GCM Nonce,
	# HMAC-SHA256, PKI Certificate Authority, Base64 vs Encryption.
	# =========================================================================
	"candi-5": [
		{
			"id": "cr5-01",
			"title": "Audit Integritas Firmware · SHA-256 & Efek Avalanche",
			"brief": "Pilih 1 paket firmware yang terbukti UTUH terhadap digest acuan dan memakai fungsi hash TAHAN KOLISI!",
			"req_1": "FUNGSI HASH TAHAN KOLISI: Minimal 256-bit (64 digit hex)",
			"req_2": "DIGEST ACUAN SERVER: 9f86d081884c...a3b7",
			"packets": [
				{"name": "Paket A", "algo": "MD5 (128-bit)", "param": "RSA-2048 Signed", "detail": "Digest: 9f86d081884c...a3b7  (Output: 32 digit hex)"},
				{"name": "Paket B", "algo": "SHA-256 (256-bit)", "param": "RSA-2048 Signed", "detail": "Digest: 4c12e90a771b...f019  (Output: 64 digit hex)"},
				{"name": "Paket C", "algo": "SHA-256 (256-bit)", "param": "RSA-2048 Signed", "detail": "Digest: 9f86d081884c...a3b7  (Output: 64 digit hex)"},
				{"name": "Paket D", "algo": "Base64 (RFC 4648)", "param": "Tanpa Kunci", "detail": "Output: OWY4NmQwODE4...YTNiNw==  (Teks ASCII)"},
			],
			"answer": 2,
			"explain": "Paket C memakai SHA-256 (256-bit, bebas kolisi praktis MD5) dan digest 64-hex-nya persis sama dengan acuan server."
		},
		{
			"id": "cr5-02",
			"title": "Audit Penyimpanan Password · Salt Unik & Slow Hashing",
			"brief": "Pilih 1 skema penyimpanan password database yang tahan terhadap serangan Rainbow Table & Brute-Force!",
			"req_1": "ALGORITMA PASSWORD: Hash Satu-Arah Lambat (Memory-Hard)",
			"req_2": "GARAM KRIPTOGRAFI: Random Salt Unik per Akun Pengguna",
			"packets": [
				{"name": "Skema A", "algo": "Argon2id (t=3, 64MB)", "param": "Salt: 16B Acak / Akun", "detail": "Record: $argon2id$v=19$m=65536$c2FsdF85...$8f2a..."},
				{"name": "Skema B", "algo": "SHA-256 Cepat", "param": "Salt: Konstanta 'terra'", "detail": "Record: sha256('terra' + password) untuk semua user"},
				{"name": "Skema C", "algo": "AES-256-CBC", "param": "Key: File Konfig Server", "detail": "Record: Encrypt(Key, password) dua-arah di tabel user"},
				{"name": "Skema D", "algo": "MD5 Satu-Arah", "param": "Salt: Tanpa Salt", "detail": "Record: md5(password) -> 32 digit heksadesimal"},
			],
			"answer": 0,
			"explain": "Password wajib disimpan memakai fungsi hash lambat seperti Argon2/bcrypt ditambah Salt acak unik per pengguna."
		},
		{
			"id": "cr5-03",
			"title": "Audit Enkripsi Blok & Stream · Aturan Keunikan Nonce / IV",
			"brief": "Pilih 1 konfigurasi enkripsi telemetri yang menyembunyikan pola blok dan aman dari kebocoran aliran kunci!",
			"req_1": "MODE ENKRIPSI: Authenticated Encryption (AEAD) 256-Bit",
			"req_2": "ATURAN NONCE / IV: Nilai Acak Baru pada Setiap Pengiriman",
			"packets": [
				{"name": "Konfig A", "algo": "AES-256-ECB", "param": "IV: Tidak Ada", "detail": "Tiap blok 16-byte dienkripsi terpisah memakai kunci K"},
				{"name": "Konfig B", "algo": "AES-256-GCM", "param": "Nonce: Tetap 0x000000", "detail": "Seluruh paket memakai nilai Nonce konstan yang sama"},
				{"name": "Konfig C", "algo": "AES-128-CTR", "param": "IV: Reset ke 0 Tiap Sesi", "detail": "Mode stream tanpa tag MAC; counter mulai dari 0 terus"},
				{"name": "Konfig D", "algo": "AES-256-GCM", "param": "Nonce: 96-Bit Acak Baru", "detail": "Ciphertext + Tag GMAC 128-bit dengan Nonce unik/pesan"},
			],
			"answer": 3,
			"explain": "AES-256-GCM menyediakan kerahasiaan + tag integritas, dan Nonce unik tiap pesan mencegah pengulangan keystream."
		},
		{
			"id": "cr5-04",
			"title": "Audit Autentikasi Pesan · Verifikasi Tag HMAC-SHA256",
			"brief": "Pilih 1 pesan perintah sensor yang terbukti otentik dari pemilik kunci bersama dan utuh tanpa modifikasi!",
			"req_1": "MEKANISME: Message Authentication Code Berkunci Bersama",
			"req_2": "TAG ACUAN PENGIRIM: 7a41c9e205d4...88b1",
			"packets": [
				{"name": "Pesan A", "algo": "SHA-256(Pesan)", "param": "Tanpa Kunci Rahasia", "detail": "Digest: 7a41c9e205d4...88b1  (Hash murni atas pesan)"},
				{"name": "Pesan B", "algo": "HMAC-SHA256(K, M)", "param": "Shared Secret Key K", "detail": "Tag MAC: 7a41c9e205d4...88b1  (Keyed-Hash 256-bit)"},
				{"name": "Pesan C", "algo": "HMAC-SHA256(K, M)", "param": "Shared Secret Key K", "detail": "Tag MAC: 10ff3b09c8a1...cc42  (Keyed-Hash 256-bit)"},
				{"name": "Pesan D", "algo": "CRC-32(Pesan)", "param": "Polinomial IEEE 802.3", "detail": "Checksum: 0x7A41C9E2  (Deteksi noise transmisi 32-bit)"},
			],
			"answer": 1,
			"explain": "Hanya HMAC-SHA256 dengan kunci rahasia bersama K dan tag yang cocok (Pesan B) yang menjamin integritas sekaligus autentikasi asal pesan."
		},
		{
			"id": "cr5-05",
			"title": "Audit Infrastruktur Kunci Publik · Validasi Sertifikat HTTPS",
			"brief": "Pilih 1 sertifikat server untuk `https://sensor.terra.id` pada tahun 2026 yang lulus verifikasi browser!",
			"req_1": "TARGET & WAKTU: Domain sensor.terra.id  (Tahun Aktif: 2026)",
			"req_2": "OTORITAS PENERBIT: Ditandatangani Root CA Publik Tepercaya",
			"packets": [
				{"name": "Sertifikat A", "algo": "TLS 1.3 · RSA-2048", "param": "CA: DigiTerra Root CA", "detail": "Subject CN: auth.terra-portal.net · Berlaku: 2025–2027"},
				{"name": "Sertifikat B", "algo": "TLS 1.3 · ECDSA-P256", "param": "CA: DigiTerra Root CA", "detail": "Subject CN: sensor.terra.id · Berlaku: 2025–2028"},
				{"name": "Sertifikat C", "algo": "TLS 1.3 · RSA-2048", "param": "CA: Self-Signed Host", "detail": "Subject CN: sensor.terra.id · Berlaku: 2025–2029"},
				{"name": "Sertifikat D", "algo": "TLS 1.3 · ECDSA-P256", "param": "CA: DigiTerra Root CA", "detail": "Subject CN: sensor.terra.id · Berlaku: 2021–2024"},
			],
			"answer": 1,
			"explain": "Sertifikat B cocok dengan domain sensor.terra.id, masih dalam masa berlaku di tahun 2026, dan diterbitkan oleh Root CA tepercaya."
		},
		{
			"id": "cr5-06",
			"title": "Audit Kekuatan Kunci · Ketahanan Brute-Force & Prinsip Kerckhoffs",
			"brief": "Pilih 1 standar enkripsi arsip yang aman menurut Prinsip Kerckhoffs dan tahan serangan pencarian kunci!",
			"req_1": "RUANG KUNCI: Minimal 128-Bit Acak (2^128 kemungkinan)",
			"req_2": "DESAIN ALGORITMA: Cipher Modern Terbuka yang Teruji Publik",
			"packets": [
				{"name": "Arsip A", "algo": "AES-128-GCM", "param": "Key: 128-Bit CSPRNG", "detail": "Standar publik FIPS 197 · Ruang kunci 2^128 kombinasi"},
				{"name": "Arsip B", "algo": "DES Standar Lama", "param": "Key: 56-Bit Efektif", "detail": "Cipher blok Feistel 64-bit · Ruang kunci 2^56 kombinasi"},
				{"name": "Arsip C", "algo": "Substitusi Abjad", "param": "Key: Pemetaan 26 Huruf", "detail": " Tiap huruf plaintext selalu dipetakan ke 1 huruf tetap"},
				{"name": "Arsip D", "algo": "Cipher Internal Tertutup", "param": "Key: PIN 16-Bit", "detail": "Algoritma dirahasiakan · Ruang kunci 2^16 (65.536)"},
			],
			"answer": 0,
			"explain": "Menurut Prinsip Kerckhoffs, keamanan bertumpu pada kekuatan kunci (seperti AES 128-bit acak), bukan pada merahasiakan algoritma."
		},
		{
			"id": "cr5-07",
			"title": "Audit Tanda Tangan Digital · Skema Signing & Verifikasi RSA",
			"brief": "Pilih 1 alur tanda tangan digital dokumen resmi yang membuktikan keaslian identitas penanda!",
			"req_1": "TAHAP SIGNING: Digest Bebas Kolisi + Kunci Rahasia Penanda",
			"req_2": "TAHAP VERIFY: Dapat Diuji Publik Tanpa Membagi Kunci Privat",
			"packets": [
				{"name": "Dokumen A", "algo": "Digest: MD5 (128-bit)", "param": "Sign: Private Key Penanda", "detail": "Publik memverifikasi memakai Public Key Penanda"},
				{"name": "Dokumen B", "algo": "Digest: SHA-256", "param": "Sign: Public Key Penanda", "detail": "Publik memverifikasi memakai Private Key Penanda"},
				{"name": "Dokumen C", "algo": "Digest: SHA-256", "param": "Sign: Private Key Penanda", "detail": "Publik memverifikasi memakai Public Key Penanda"},
				{"name": "Dokumen D", "algo": "Digest: SHA-256", "param": "Sign: Tanpa Kunci RSA", "detail": "Nilai hash SHA-256 dilampirkan langsung di kaki dokumen"},
			],
			"answer": 2,
			"explain": "Digital Signature RSA menyegel digest SHA-256 memakai Private Key penanda dan diverifikasi siapa saja dengan Public Key penanda."
		},
		{
			"id": "cr5-08",
			"title": "Audit Tujuan Kriptografi · Kerahasiaan Isi + Integritas Pesan",
			"brief": "Pilih 1 mekanisme yang menyembunyikan isi pesan (dan dapat dibuka penerima) sekaligus mendeteksi modifikasi!",
			"req_1": "KERAHASIAAN: Enkripsi Reversibel Berkunci (Bukan Encoding/Hash)",
			"req_2": "INTEGRITAS: Dilengkapi Tag Autentikasi Kriptografis (MAC)",
			"packets": [
				{"name": "Metode A", "algo": "Base64 + Deflate", "param": "Tanpa Kunci Rahasia", "detail": "Mengompresi byte biner lalu memetakannya ke 64 karakter teks"},
				{"name": "Metode B", "algo": "ChaCha20-Poly1305", "param": "Key 256-Bit + Nonce 96-Bit", "detail": "Enkripsi stream ChaCha20 disertai tag MAC Poly1305 128-bit"},
				{"name": "Metode C", "algo": "Steganografi LSB", "param": "Citra Sampul 24-Bit RGB", "detail": "Menyisipkan bit pesan ke bit terakhir warna piksel gambar"},
				{"name": "Metode D", "algo": "SHA-512 Murni", "param": "Fungsi Satu-Arah", "detail": "Memampatkan pesan menjadi digest tetap 512-bit tanpa kunci"},
			],
			"answer": 1,
			"explain": "ChaCha20-Poly1305 mengenkripsi pesan agar rahasia (dapat didekripsi penerima) sekaligus mengautentikasi keutuhannya dengan Poly1305 MAC."
		},
		{
			"id": "cr5-09",
			"title": "Audit Manajemen Kunci · Penyimpanan, Rotasi & Pencabutan",
			"brief": "Pilih 1 tata kelola kunci kriptografi produksi yang melindungi kunci dari kebocoran jangka panjang!",
			"req_1": "ISOLASI KUNCI: Tidak Disimpan di Repositori Kode atau Email",
			"req_2": "SIKLUS HIDUP: Rotasi Terjadwal & Pencabutan (Revocation) Aktif",
			"packets": [
				{"name": "Kebijakan A", "algo": "Variabel Konstanta", "param": "Simpan di Git Repository", "detail": "Kunci ditulis di file config.gd dan diganti saat rilis baru"},
				{"name": "Kebijakan B", "algo": "File Kunci .pem", "param": "Kirim via Email Internal", "detail": "Satu kunci berlaku permanen tanpa mekanisme pencabutan"},
				{"name": "Kebijakan C", "algo": "HSM / Key Vault", "param": "Rotasi 90 Hari + CRL/OCSP", "detail": "Kunci terisolasi perangkat keras & dicabut otomatis bila bocor"},
				{"name": "Kebijakan D", "algo": "Kunci Deterministik", "param": "Key = SHA256(nama_user)", "detail": "Kunci dibuat langsung dari identitas publik akun pengguna"},
			],
			"answer": 2,
			"explain": "Standar manajemen kunci mengharuskan penyimpanan aman (Vault/HSM), penggantian berkala (rotasi), dan pencabutan segera jika terkompromi."
		},
		{
			"id": "cr5-10",
			"title": "Audit Keamanan Transmisi Web · Protokol HTTPS / TLS Modern",
			"brief": "Pilih 1 konfigurasi pengiriman form login yang melindungi kredensial dari penyadapan paket jaringan!",
			"req_1": "TEROWONGAN AMAN: Mengenkripsi Payload, Header & Cookie HTTP",
			"req_2": "STANDAR SUITE: TLS Modern + Pertukaran Kunci Ephemeral + AEAD",
			"packets": [
				{"name": "Jalur A", "algo": "HTTP/1.1 (Port 80)", "param": "TCP Tanpa TLS", "detail": "Paket POST login dikirim langsung melalui soket TCP biasa"},
				{"name": "Jalur B", "algo": "HTTPS (SSL 3.0)", "param": "RSA + RC4-128-MD5", "detail": "Koneksi memakai protokol SSLv3 dengan stream cipher RC4"},
				{"name": "Jalur C", "algo": "HTTP + Basic Auth", "param": "Header Base64(user:pass)", "detail": "String kredensial diubah ke Base64 di atas koneksi HTTP"},
				{"name": "Jalur D", "algo": "HTTPS (TLS 1.3)", "param": "ECDHE + AES-256-GCM", "detail": "HTTP dienkripsi TLS 1.3 dengan kunci sesi ephemeral & AEAD"},
			],
			"answer": 3,
			"explain": "HTTPS dengan TLS 1.3 (ECDHE + AES-256-GCM) melindungi kerahasiaan dan integritas seluruh lalu lintas HTTP dengan forward secrecy."
		},
	],
}


static func pool_of(challenge_id: String) -> Array:
	return POOLS.get(challenge_id, [])
