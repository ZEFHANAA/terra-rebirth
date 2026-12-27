class_name CryptoVigenereTotemPuzzle
extends VisualPuzzle
## Puzzle 3 Candi Kuno (Relief Sandi): Mesin Enkripsi & Dekripsi Polialfabetik Vigenère.
## Menggunakan kata kunci huruf (A=0 .. Z=25):
##   Mode Enkripsi: C = (P + K) mod 26  (Geser MAJU +K)
##   Mode Dekripsi: P = (C - K) mod 26  (Geser MUNDUR -K)

const TEX_TOTEM := preload("res://assets/ui/candi/icon_totem.png")

var title_text: String = "Mesin Polialfabetik Vigenère"
var mode: String = "encrypt"        # "encrypt" atau "decrypt"
var input_word: String = "DATA"
var key_word: String = "BCDF"
var expected: String = "ECWF"
var note_text: String = ""

var user_deltas: Array[int] = [0, 0, 0, 0]   # offset berarah (-25..+25) dari huruf input
var active_pillar: int = 0

var _pillar_rects: Array[Rect2] = []
var _minus_rects: Array[Rect2] = []
var _plus_rects: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Roda", _reset_pillars, false)
	_b_check = make_button("Proses Vigenère!", _check_totem, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Mesin Polialfabetik Vigenère"))
	mode = String(data.get("mode", "encrypt"))
	input_word = String(data.get("input_word", "DATA")).to_upper()
	key_word = String(data.get("key_word", "BCDF")).to_upper()
	expected = String(data.get("answer", "ECWF")).to_upper()
	note_text = String(data.get("note", ""))
	user_deltas = [0, 0, 0, 0]
	active_pillar = 0
	done = false
	_layout()
	queue_redraw()


func _reset_pillars() -> void:
	if done:
		return
	user_deltas = [0, 0, 0, 0]
	flash("Keempat roda Vigenère dikembalikan ke posisi huruf input.", true, 1.4)
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 388, size.y - 96)
	_b_reset.size = Vector2(142, 44)
	_b_check.position = Vector2(size.x - 234, size.y - 96)
	_b_check.size = Vector2(208, 44)

	_pillar_rects.clear()
	_minus_rects.clear()
	_plus_rects.clear()

	var n: int = 4
	var gap: float = 16.0
	var pw: float = minf(184.0, (size.x - 64.0 - gap * 3.0) / 4.0)
	var total_w: float = pw * float(n) + gap * float(n - 1)
	var start_x: float = (size.x - total_w) * 0.5
	var top_y: float = 140.0
	var ph: float = 236.0
	for i in range(n):
		var pr := Rect2(start_x + float(i) * (pw + gap), top_y, pw, ph)
		_pillar_rects.append(pr)
		_minus_rects.append(Rect2(pr.position.x + 12, pr.position.y + 72, pr.size.x - 24, 34))
		_plus_rects.append(Rect2(pr.position.x + 12, pr.position.y + 190, pr.size.x - 24, 34))


func _char_idx(w: String, i: int) -> int:
	if i >= w.length():
		return 0
	return clampi(w.unicode_at(i) - 65, 0, 25)


func _current_idx(i: int) -> int:
	return posmod(_char_idx(input_word, i) + user_deltas[i], 26)


func _current_letter(i: int) -> String:
	return String.chr(65 + _current_idx(i))


func _decoded_word() -> String:
	var out: String = ""
	for i in range(4):
		out += _current_letter(i)
	return out


func _check_totem() -> void:
	if done:
		return
	var moved: bool = false
	for d in user_deltas:
		if d != 0:
			moved = true
			break
	if not moved:
		flash("Putar keempat roda huruf sesuai nilai Key Vigenère terlebih dahulu!", false, 2.2)
		return
	var got: String = _decoded_word()
	if got == expected:
		var op_lbl: String = "dienkripsi" if mode == "encrypt" else "didekripsi"
		win("Tepat! '%s' dengan Key '%s' berhasil %s menjadi '%s'!" % [input_word, key_word, op_lbl, got])
	else:
		var bad_cols: Array[String] = []
		for i in range(4):
			if _current_letter(i) != expected.substr(i, 1):
				bad_cols.append("Roda %d" % (i + 1))
		var dir_hint: String = "MAJU (+K)" if mode == "encrypt" else "MUNDUR (-K)"
		fail("%s belum tepat (terbaca '%s'). Gunakan arah %s sesuai indeks huruf Key!" % [", ".join(bad_cols), got, dir_hint])


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			for i in range(4):
				if i < _minus_rects.size() and _minus_rects[i].has_point(mb.position):
					active_pillar = i
					user_deltas[i] -= 1
					if user_deltas[i] <= -26:
						user_deltas[i] += 26
					queue_redraw()
					accept_event()
					return
				if i < _plus_rects.size() and _plus_rects[i].has_point(mb.position):
					active_pillar = i
					user_deltas[i] += 1
					if user_deltas[i] >= 26:
						user_deltas[i] -= 26
					queue_redraw()
					accept_event()
					return
				if i < _pillar_rects.size() and _pillar_rects[i].has_point(mb.position):
					active_pillar = i
					queue_redraw()
					accept_event()
					return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("251e16"), Color("785e3a"), 14, 2)

	var is_enc: bool = (mode == "encrypt")
	var icon_box := Rect2(off + Vector2(24, 14), Vector2(36, 36))
	box(icon_box, Color("382d1e"), accent, 8, 2)
	if TEX_TOTEM != null:
		draw_texture_rect(TEX_TOTEM, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)

	txt(off + Vector2(70, 32), title_text, 19, accent)
	var formula_str: String = (
		"RUMUS ENKRIPSI:  C = (P + K) mod 26   ->   Geser MAJU (+K) sesuai indeks huruf Key"
		if is_enc else
		"RUMUS DEKRIPSI:  P = (C - K) mod 26   ->   Geser MUNDUR (-K) sesuai indeks huruf Key"
	)
	txt(off + Vector2(70, 52), formula_str, 13, Color("9ce7ff") if is_enc else Color("f5cb7a"))

	# Penggaris Indeks Alfabet A=0 .. Z=25
	var bar_r := Rect2(off + Vector2(24, 66), Vector2(size.x - 48, 56))
	box(bar_r, Color("1a1510"), Color("634e32"), 9, 1)
	var cell_w: float = (bar_r.size.x - 16.0) / 26.0
	var start_i: int = _char_idx(input_word, active_pillar)
	var cur_i: int = _current_idx(active_pillar)
	for a in range(26):
		var cr := Rect2(bar_r.position.x + 8.0 + float(a) * cell_w, bar_r.position.y + 5.0, cell_w - 2.0, 46.0)
		if a == cur_i:
			box(cr, Color("244a5c"), Color("6ad3f5"), 5, 2)
		elif a == start_i:
			box(cr, Color("473619"), accent, 5, 1)
		var ch_col: Color = Color.WHITE if (a == cur_i or a == start_i) else Color("cbbba0")
		var num_col: Color = Color("9ce7ff") if a == cur_i else (accent if a == start_i else Color("8b7b63"))
		txt_center(Rect2(cr.position.x, cr.position.y + 2, cr.size.x, 22), String.chr(65 + a), 14, ch_col)
		txt_center(Rect2(cr.position.x, cr.position.y + 24, cr.size.x, 18), str(a), 11, num_col)

	# 4 Pilar Roda Vigenère
	for i in range(_pillar_rects.size()):
		var pr := Rect2(_pillar_rects[i].position + off, _pillar_rects[i].size)
		var is_act: bool = (i == active_pillar)
		box(pr, Color("31261a") if is_act else Color("282016"), accent if is_act else Color("6a5438"), 11, 2 if is_act else 1)

		var in_ch: String = input_word.substr(i, 1) if i < input_word.length() else "A"
		var in_v: int = _char_idx(input_word, i)
		var k_ch: String = key_word.substr(i, 1) if i < key_word.length() else "A"
		var k_v: int = _char_idx(key_word, i)
		var role_in: String = "P" if is_enc else "C"
		txt_center(Rect2(pr.position.x, pr.position.y + 6, pr.size.x, 20),
			"RODA %d · %s = %s (%d)" % [i + 1, role_in, in_ch, in_v], 13, Color("dfd2b8"))

		var key_pill := Rect2(pr.position.x + 10, pr.position.y + 30, pr.size.x - 20, 32)
		if is_enc:
			box(key_pill, Color("19323d"), Color("4fb8d6"), 7, 1)
			txt_center(key_pill, "Key '%s' (%d) -> Maju +%d" % [k_ch, k_v, k_v], 13, Color("a6ebff"))
		else:
			box(key_pill, Color("3d2d14"), Color("d4a23e"), 7, 1)
			txt_center(key_pill, "Key '%s' (%d) -> Mundur -%d" % [k_ch, k_v, k_v], 13, Color("ffe18c"))

		# Tombol Mundur (-1)
		var mr := Rect2(_minus_rects[i].position + off, _minus_rects[i].size)
		box(mr, Color("473623"), Color("8d704a"), 7, 1)
		txt_center(mr, "◀  Geser -1", 13, Color.WHITE)

		# Jendela Huruf Hasil
		var win_r := Rect2(pr.position.x + 12, pr.position.y + 114, pr.size.x - 24, 68)
		var target_delta: int = k_v if is_enc else -k_v
		var aligned: bool = (posmod(user_deltas[i], 26) == posmod(target_delta, 26)) and user_deltas[i] != 0
		box(win_r, paper, Color("6bc95b") if aligned else accent, 9, 2)
		txt_center(Rect2(win_r.position.x, win_r.position.y + 4, win_r.size.x, 38),
			"%s  (%d)" % [_current_letter(i), _current_idx(i)], 24, ink)
		var d_sign: String = ("+%d" % user_deltas[i]) if user_deltas[i] > 0 else str(user_deltas[i])
		txt_center(Rect2(win_r.position.x, win_r.position.y + 42, win_r.size.x, 20),
			"Geser sekarang: %s" % d_sign, 12, Color("2e6e24") if aligned else Color("6e5434"))

		# Tombol Maju (+1)
		var plr := Rect2(_plus_rects[i].position + off, _plus_rects[i].size)
		box(plr, Color("473623"), Color("8d704a"), 7, 1)
		txt_center(plr, "Geser +1  ▶", 13, Color.WHITE)

	# Catatan konsep di kiri bawah
	txt(off + Vector2(24, size.y - 84), note_text, 13, accent)
	var out_tag: String = "Ciphertext" if is_enc else "Plaintext"
	txt(off + Vector2(24, size.y - 62), "%s terbaca saat ini:  %s" % [out_tag, _decoded_word()], 14, Color("dfd2b8"))

	draw_feedback_bar()
