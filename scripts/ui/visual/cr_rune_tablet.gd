class_name CryptoRuneTabletPuzzle
extends VisualPuzzle
## Puzzle 1 Candi Kuno (Prasasti Tua): Mesin Enkripsi & Dekripsi Bitwise XOR 8-Bit.
## Melatih operasi dasar cipher modern (Stream Cipher, One-Time Pad, AES AddRoundKey):
##   Bit SAMA (0 ⊕ 0, 1 ⊕ 1) -> 0
##   Bit BEDA (0 ⊕ 1, 1 ⊕ 0) -> 1

const TEX_ICON := preload("res://assets/ui/candi/icon_rune.png")

var title_text: String = "Enkripsi Bitwise XOR 8-Bit"
var prompt_text: String = ""
var row_a_label: String = "PLAINTEXT (P)"
var row_b_label: String = "SECRET KEY (K)"
var out_label: String = "CIPHERTEXT (P ⊕ K)"
var bits_a: String = "01000001"
var bits_b: String = "10101100"
var expected: String = "11101101"

var user_bits: Array[String] = []   # "?", "0", atau "1" untuk 8 bit
var _slot_rects: Array[Rect2] = []
var _btn1_rects: Array[Rect2] = []
var _btn0_rects: Array[Rect2] = []
var _hover_col: int = -1

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Bit", _reset_bits, false)
	_b_check = make_button("Proses XOR!", _check_answer, true)
	if user_bits.is_empty():
		_init_bits()
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Enkripsi Bitwise XOR 8-Bit"))
	prompt_text = String(data.get("prompt", "Hitung hasil operasi XOR pada ke-8 bit di bawah!"))
	row_a_label = String(data.get("row_a_label", "INPUT A"))
	row_b_label = String(data.get("row_b_label", "KEY B"))
	out_label = String(data.get("out_label", "HASIL A ⊕ B"))
	bits_a = String(data.get("bits_a", "01000001")).strip_edges()
	bits_b = String(data.get("bits_b", "10101100")).strip_edges()
	expected = String(data.get("answer", "11101101")).strip_edges()
	done = false
	_hover_col = -1
	_init_bits()
	_layout()
	queue_redraw()


func _init_bits() -> void:
	user_bits.clear()
	for _i in range(8):
		user_bits.append("?")


func _reset_bits() -> void:
	if done:
		return
	_init_bits()
	flash("Seluruh sakelar bit direset.", true, 1.4)
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 368, size.y - 96)
	_b_reset.size = Vector2(138, 44)
	_b_check.position = Vector2(size.x - 218, size.y - 96)
	_b_check.size = Vector2(192, 44)

	_slot_rects.clear()
	_btn1_rects.clear()
	_btn0_rects.clear()

	var grid_left: float = 238.0
	var grid_right: float = size.x - 28.0
	var gap: float = 10.0
	var cw: float = (grid_right - grid_left - gap * 7.0) / 8.0
	var out_y: float = 270.0
	var btn_y: float = 330.0
	var half_w: float = (cw - 4.0) * 0.5
	for i in range(8):
		var cx: float = grid_left + float(i) * (cw + gap)
		_slot_rects.append(Rect2(cx, out_y, cw, 52.0))
		_btn1_rects.append(Rect2(cx, btn_y, half_w, 34.0))
		_btn0_rects.append(Rect2(cx + half_w + 4.0, btn_y, half_w, 34.0))


func _bits_to_hex(b: String) -> String:
	if b.length() != 8 or b.contains("?"):
		return "0x??"
	var v: int = 0
	for i in range(8):
		v = (v << 1) | (1 if b.substr(i, 1) == "1" else 0)
	return "0x%02X" % v


func _current_str() -> String:
	var s: String = ""
	for b in user_bits:
		s += b
	return s


func _check_answer() -> void:
	if done:
		return
	var cur: String = _current_str()
	if cur.contains("?"):
		flash("Tentukan nilai 1 atau 0 pada ke-8 kolom bit terlebih dahulu!", false, 2.2)
		return
	if cur == expected:
		win("Tepat! %s (%s) ⊕ %s (%s) = %s (%s)!" % [
			bits_a, _bits_to_hex(bits_a), bits_b, _bits_to_hex(bits_b), cur, _bits_to_hex(cur)
		])
	else:
		var wrong_cols: Array[String] = []
		for i in range(8):
			if cur.substr(i, 1) != expected.substr(i, 1):
				wrong_cols.append("b%d" % (7 - i))
		fail("Hasil XOR belum tepat pada kolom %s. Ingat: bit SAMA -> 0, bit BEDA -> 1!" % ", ".join(wrong_cols))


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			for i in range(8):
				if i < _btn1_rects.size() and _btn1_rects[i].has_point(mb.position):
					user_bits[i] = "1"
					queue_redraw()
					accept_event()
					return
				if i < _btn0_rects.size() and _btn0_rects[i].has_point(mb.position):
					user_bits[i] = "0"
					queue_redraw()
					accept_event()
					return
				if i < _slot_rects.size() and _slot_rects[i].has_point(mb.position):
					user_bits[i] = "0" if user_bits[i] == "1" else "1"
					queue_redraw()
					accept_event()
					return
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var h: int = -1
		for i in range(_slot_rects.size()):
			var col_rect := Rect2(_slot_rects[i].position.x, 128.0, _slot_rects[i].size.x, 242.0)
			if col_rect.has_point(mm.position):
				h = i
				break
		if h != _hover_col:
			_hover_col = h
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("251e16"), Color("785e3a"), 14, 2)

	# Header
	var icon_box := Rect2(off + Vector2(24, 16), Vector2(36, 36))
	box(icon_box, Color("382d1e"), accent, 8, 2)
	if TEX_ICON != null:
		draw_texture_rect(TEX_ICON, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)
	txt(off + Vector2(70, 34), title_text, 20, accent)
	txt(off + Vector2(70, 54), prompt_text, 13, Color("dfd2b8"))

	# Pita Aturan Logika XOR
	var rule_bar := Rect2(off + Vector2(24, 68), Vector2(size.x - 48, 36))
	box(rule_bar, Color("192428"), Color("4fb8d6"), 8, 1)
	txt_center(rule_bar, "ATURAN GERBANG XOR (⊕):   Bit SAMA (0 ⊕ 0 = 0  ·  1 ⊕ 1 = 0)     |     Bit BEDA (0 ⊕ 1 = 1  ·  1 ⊕ 0 = 1)", 14, Color("9ce7ff"))

	# Label Baris di Sisi Kiri
	var lbl_x: float = 24.0
	var lbl_w: float = 202.0
	var r_a := Rect2(off + Vector2(lbl_x, 132), Vector2(lbl_w, 48))
	var r_b := Rect2(off + Vector2(lbl_x, 194), Vector2(lbl_w, 48))
	var r_o := Rect2(off + Vector2(lbl_x, 270), Vector2(lbl_w, 52))
	box(r_a, Color("1b242c"), Color("4a6e82"), 8, 1)
	box(r_b, Color("2b2316"), Color("8e6f3a"), 8, 1)
	box(r_o, Color("1c291e"), accent, 8, 2)
	txt_center(r_a, row_a_label, 14, Color("9fd8ef"))
	txt_center(r_b, "⊕  " + row_b_label, 14, Color("f2cb78"))
	txt_center(Rect2(r_o.position.x, r_o.position.y + 3, r_o.size.x, 24), out_label, 13, accent)
	txt_center(Rect2(r_o.position.x, r_o.position.y + 25, r_o.size.x, 22), "Hex Hasil: " + _bits_to_hex(_current_str()), 13, Color("9ee69a"))

	# Garis pemisah operasi XOR seperti penjumlahan biner bersusun
	draw_line(off + Vector2(24, 256), off + Vector2(size.x - 24, 256), Color("8c7148"), 2.0)

	# 8 Kolom Bit (b7 .. b0)
	for i in range(8):
		if i >= _slot_rects.size():
			break
		var sr := Rect2(_slot_rects[i].position + off, _slot_rects[i].size)
		var cx: float = sr.position.x
		var cw: float = sr.size.x
		var is_hov: bool = (i == _hover_col)

		if is_hov:
			box(Rect2(cx - 3, off.y + 110, cw + 6, 260), Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.14), 8, 1)

		# Header indeks bit b7..b0
		txt_center(Rect2(cx, off.y + 110, cw, 18), "b%d" % (7 - i), 12, Color("a99a7e"))

		# Sel Bit Baris A
		var ba: String = bits_a.substr(i, 1) if i < bits_a.length() else "0"
		var ra_cell := Rect2(cx, off.y + 132, cw, 48)
		box(ra_cell, Color("203442") if ba == "1" else Color("171d22"), Color("58b4d8") if ba == "1" else Color("3a4752"), 8, 1)
		txt_center(ra_cell, ba, 22, Color("b8eeff") if ba == "1" else Color("7d8c99"))

		# Sel Bit Baris B
		var bb: String = bits_b.substr(i, 1) if i < bits_b.length() else "0"
		var rb_cell := Rect2(cx, off.y + 194, cw, 48)
		box(rb_cell, Color("3b2e18") if bb == "1" else Color("1e1a15"), Color("e8b84a") if bb == "1" else Color("534532"), 8, 1)
		txt_center(rb_cell, bb, 22, Color("ffe08c") if bb == "1" else Color("8c7d65"))

		# Sel Output XOR Pemain
		var u: String = user_bits[i] if i < user_bits.size() else "?"
		var out_fill := Color("181410")
		var out_border := Color("6e5a3c")
		var out_col := Color("8d7a5e")
		if u == "1":
			out_fill = Color("243b1e")
			out_border = Color("7fda69")
			out_col = Color("c5ffad")
		elif u == "0":
			out_fill = Color("1b2a34")
			out_border = Color("5bc4e8")
			out_col = Color("b5ecff")
		box(sr, out_fill, out_border, 9, 2)
		txt_center(sr, u, 24, out_col)

		# Tombol cepat [1] dan [0] di bawah tiap kolom
		var b1r := Rect2(_btn1_rects[i].position + off, _btn1_rects[i].size)
		var b0r := Rect2(_btn0_rects[i].position + off, _btn0_rects[i].size)
		box(b1r, Color("3d5e2a") if u == "1" else Color("33291e"), Color("8de374") if u == "1" else Color("6a563c"), 6, 1)
		box(b0r, Color("244a5e") if u == "0" else Color("33291e"), Color("6bd1f2") if u == "0" else Color("6a563c"), 6, 1)
		txt_center(b1r, "1", 15, Color.WHITE if u == "1" else Color("d9ccb4"))
		txt_center(b0r, "0", 15, Color.WHITE if u == "0" else Color("d9ccb4"))

	# Petunjuk interaksi di kiri bawah
	txt(off + Vector2(24, size.y - 70), "Klik tombol [1] atau [0] di bawah tiap kolom bit untuk menyusun byte hasil XOR.", 13, Color("cbbba0"))

	draw_feedback_bar()
