class_name CryptoHashWellPuzzle
extends VisualPuzzle
## Puzzle 5 Candi Kuno (Sumur Pesan): Konsol Audit Paket & Protokol Kriptografi.
## Menguji analisis teknis kriptografi nyata: SHA-256 vs MD5 Collision, Avalanche Effect,
## Argon2 + Random Salt, AES-256-GCM Unique Nonce/IV, HMAC-SHA256, Sertifikat CA, & TLS 1.3.

const TEX_HASH := preload("res://assets/ui/candi/icon_hash.png")

var title_text: String = "Konsol Audit Kriptografi"
var brief_text: String = ""
var req_1: String = ""
var req_2: String = ""
var packets: Array = []         # [{name, algo, param, detail}]
var expected_idx: int = 0

var selected_idx: int = -1
var _hover_idx: int = -1
var _card_rects: Array[Rect2] = []
var _b_check: Button


func _ready() -> void:
	_b_check = make_button("Verifikasi Konfigurasi!", _check_packet, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Konsol Audit Kriptografi"))
	brief_text = String(data.get("brief", "Pilih 1 paket/konfigurasi yang memenuhi seluruh standar keamanan kriptografi!"))
	req_1 = String(data.get("req_1", ""))
	req_2 = String(data.get("req_2", ""))
	packets = data.get("packets", [])
	expected_idx = int(data.get("answer", 0))
	selected_idx = -1
	_hover_idx = -1
	done = false
	_layout()
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_check.position = Vector2(size.x - 262, size.y - 96)
	_b_check.size = Vector2(236, 44)

	_card_rects.clear()
	var left: float = 24.0
	var top: float = 166.0
	var gap_x: float = 16.0
	var gap_y: float = 12.0
	var cw: float = (size.x - 48.0 - gap_x) * 0.5
	var ch: float = 108.0
	for i in range(packets.size()):
		var c: int = i % 2
		var r: int = i / 2
		_card_rects.append(Rect2(left + float(c) * (cw + gap_x), top + float(r) * (ch + gap_y), cw, ch))


func _check_packet() -> void:
	if done:
		return
	if selected_idx < 0 or selected_idx >= packets.size():
		flash("Klik salah satu dari 4 kartu paket/skema kriptografi terlebih dahulu!", false, 2.2)
		return
	var pk := packets[selected_idx] as Dictionary
	if selected_idx == expected_idx:
		win("Audit Lulus! %s (%s · %s) memenuhi standar keamanan kriptografi." % [
			String(pk.get("name", "Paket")), String(pk.get("algo", "")), String(pk.get("param", ""))
		])
	else:
		fail("%s ditolak audit: %s — %s" % [
			String(pk.get("name", "Paket")), String(pk.get("algo", "")), String(pk.get("detail", ""))
		])


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			for i in range(_card_rects.size()):
				if _card_rects[i].has_point(mb.position):
					selected_idx = i
					queue_redraw()
					accept_event()
					return
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var h: int = -1
		for i in range(_card_rects.size()):
			if _card_rects[i].has_point(mm.position):
				h = i
				break
		if h != _hover_idx:
			_hover_idx = h
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("191926"), Color("6c63a6"), 14, 2)

	# Header
	var icon_box := Rect2(off + Vector2(24, 14), Vector2(36, 36))
	box(icon_box, Color("292640"), Color("b794f6"), 8, 2)
	if TEX_HASH != null:
		draw_texture_rect(TEX_HASH, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)
	txt(off + Vector2(70, 32), title_text, 19, accent)
	txt(off + Vector2(70, 52), brief_text, 13, Color("dad6f0"))

	# 2 Banner Syarat Keamanan Kriptografi
	var half_w: float = (size.x - 60.0) * 0.5
	var r1 := Rect2(off + Vector2(24, 66), Vector2(half_w, 38))
	var r2 := Rect2(off + Vector2(36 + half_w, 66), Vector2(half_w, 38))
	box(r1, Color("302615"), Color("e8b84a"), 8, 1)
	box(r2, Color("162b36"), Color("55c5e8"), 8, 1)
	txt_center(r1, req_1, 12, Color("ffe294"))
	txt_center(r2, req_2, 12, Color("9ce9ff"))

	# Pita Pemindai Forensik Interaktif
	var scan_r := Rect2(off + Vector2(24, 112), Vector2(size.x - 48, 42))
	var focus_i: int = selected_idx if selected_idx >= 0 else _hover_idx
	if focus_i >= 0 and focus_i < packets.size():
		var fp := packets[focus_i] as Dictionary
		box(scan_r, Color("20283a"), Color("82d8f7"), 8, 1)
		var line_s: String = "[INSPEKTOR] %s  |  Algoritma: %s  |  Parameter: %s" % [
			String(fp.get("name", "")), String(fp.get("algo", "")), String(fp.get("param", ""))
		]
		txt_center(scan_r, line_s, 13, Color("d8f4ff"))
	else:
		box(scan_r, Color("141420"), Color("48436b"), 8, 1)
		txt_center(scan_r, "[INSPEKTOR KRIPTOGRAFI] Arahkan atau klik salah satu kandidat di bawah untuk memeriksa detail algoritma & kuncinya.", 12, Color("aaa4cc"))

	# 4 Kartu Kandidat Paket / Konfigurasi (2x2)
	for i in range(_card_rects.size()):
		var cr := Rect2(_card_rects[i].position + off, _card_rects[i].size)
		var pk := packets[i] as Dictionary
		var is_sel: bool = (i == selected_idx)
		var is_hov: bool = (i == _hover_idx)

		var fill := Color("282640") if is_sel else (Color("232238") if is_hov else Color("1e1d30"))
		var bcol := accent if is_sel else (Color("958ad1") if is_hov else Color("524c7a"))
		box(cr, fill, bcol, 10, 3 if is_sel else 1)

		# Baris Atas Kartu: Nama Paket + Indikator Pilih
		var nm_str: String = ("● " if is_sel else "○ ") + String(pk.get("name", "Paket"))
		txt(cr.position + Vector2(14, 24), nm_str, 15, accent if is_sel else Color.WHITE)

		# Dua Badge Teknis: [Algoritma] dan [Parameter Kunci/IV/Salt]
		var pill_w1: float = (cr.size.x - 36.0) * 0.48
		var pill_w2: float = (cr.size.x - 36.0) * 0.52
		var p1 := Rect2(cr.position.x + 12, cr.position.y + 34, pill_w1, 28)
		var p2 := Rect2(p1.end.x + 12, cr.position.y + 34, pill_w2, 28)
		box(p1, Color("152936"), Color("4fb8d6"), 6, 1)
		box(p2, Color("2e2516"), Color("d9a74a"), 6, 1)
		txt_center(p1, String(pk.get("algo", "")), 12, Color("a6ecff"))
		txt_center(p2, String(pk.get("param", "")), 12, Color("ffe094"))

		# Baris Bawah Kartu: Detail Digest / Analisis
		txt(cr.position + Vector2(14, 86), String(pk.get("detail", "")), 12, Color("dcd8f2"))

	# Catatan bawah
	txt(off + Vector2(24, size.y - 70), "Pilih 1 paket/konfigurasi yang memenuhi Syarat 1 dan Syarat 2 secara bersamaan.", 13, Color("c4bede"))

	draw_feedback_bar()
