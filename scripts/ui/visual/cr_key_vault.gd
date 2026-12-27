class_name CryptoKeyVaultPuzzle
extends VisualPuzzle
## Puzzle 4 Candi Kuno (Gapura Terkunci): Laboratorium Algoritma RSA & Kriptografi Asimetris.
## Melatih pembangkitan kunci RSA (p, q, n = p*q, phi(n), e, d), rumus enkripsi
## C = M^e mod n, dekripsi M = C^d mod n, Digital Signature RSA, dan Hybrid TLS.

const TEX_VAULT := preload("res://assets/ui/candi/icon_vault.png")
const TEX_PUB := preload("res://assets/ui/candi/icon_pub_key.png")
const TEX_PRIV := preload("res://assets/ui/candi/icon_priv_key.png")
const TEX_HASH := preload("res://assets/ui/candi/icon_hash.png")

var title_text: String = "Laboratorium Algoritma RSA"
var story_text: String = ""
var slot1_label: String = "TAHAP 1"
var slot2_label: String = "TAHAP 2"
var keys: Array = []
var ans_1: String = ""
var ans_2: String = ""

var pick_1: String = ""
var pick_2: String = ""
var _active_slot: int = 1

var _story_rect := Rect2()
var _slot1_rect := Rect2()
var _slot2_rect := Rect2()
var _chest_rect := Rect2()
var _key_rects: Array[Rect2] = []

var _b_clear: Button
var _b_check: Button


func _ready() -> void:
	_b_clear = make_button("Reset Tahap", _clear_slots, false)
	_b_check = make_button("Verifikasi RSA!", _check_vault, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Laboratorium RSA"))
	story_text = String(data.get("story", ""))
	slot1_label = String(data.get("slot1_label", "TAHAP 1"))
	slot2_label = String(data.get("slot2_label", "TAHAP 2"))
	keys = data.get("keys", [])
	ans_1 = String(data.get("ans_1", ""))
	ans_2 = String(data.get("ans_2", ""))
	pick_1 = ""
	pick_2 = ""
	_active_slot = 1
	done = false
	_layout()
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_clear.position = Vector2(size.x - 404, size.y - 96)
	_b_clear.size = Vector2(158, 44)
	_b_check.position = Vector2(size.x - 234, size.y - 96)
	_b_check.size = Vector2(208, 44)

	_story_rect = Rect2(24, 58, size.x - 48, 64)

	var mid_y: float = 136.0
	var center_w: float = 104.0
	var sw: float = (size.x - 48.0 - center_w - 24.0) * 0.5
	_slot1_rect = Rect2(24, mid_y, sw, 106)
	_chest_rect = Rect2(_slot1_rect.end.x + 12, mid_y + 14, center_w, 78)
	_slot2_rect = Rect2(_chest_rect.end.x + 12, mid_y, sw, 106)

	_key_rects.clear()
	var n: int = keys.size()
	if n == 0:
		return
	var gap_x: float = 14.0
	var gap_y: float = 10.0
	var kw: float = (size.x - 48.0 - gap_x) * 0.5
	var kh: float = 56.0
	for i in range(n):
		var c: int = i % 2
		var r: int = i / 2
		_key_rects.append(Rect2(24.0 + float(c) * (kw + gap_x), 274.0 + float(r) * (kh + gap_y), kw, kh))


func _clear_slots() -> void:
	if done:
		return
	pick_1 = ""
	pick_2 = ""
	_active_slot = 1
	queue_redraw()


func _key_by_id(kid: String) -> Dictionary:
	for k in keys:
		if String((k as Dictionary).get("id", "")) == kid:
			return k
	return {}


func _tex_for_kind(kind: String) -> Texture2D:
	match kind:
		"priv":
			return TEX_PRIV
		"hash":
			return TEX_HASH
		_:
			return TEX_PUB


func _check_vault() -> void:
	if done:
		return
	if pick_1 == "" or pick_2 == "":
		flash("Pasang kartu parameter/kunci pada TAHAP 1 dan TAHAP 2 terlebih dahulu!", false, 2.2)
		return
	if pick_1 == ans_1 and pick_2 == ans_2:
		win("Verifikasi RSA Berhasil! Kedua tahap perhitungan & pasangan kunci sudah tepat.")
		return
	if pick_1 == ans_1 and pick_2 != ans_2:
		fail("TAHAP 1 sudah tepat, tetapi nilai/kunci pada TAHAP 2 belum sesuai perhitungan RSA!")
	elif pick_1 != ans_1 and pick_2 == ans_2:
		fail("TAHAP 2 sudah tepat, tetapi rumus/kunci pada TAHAP 1 masih keliru!")
	else:
		fail("Pasangan TAHAP 1 dan TAHAP 2 belum tepat. Periksa kembali rumus RSA dan operasi modulo-nya!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if not mb.pressed:
			return
		if _slot1_rect.has_point(mb.position):
			if _active_slot == 1 and pick_1 != "":
				pick_1 = ""
			_active_slot = 1
			queue_redraw()
			accept_event()
			return
		if _slot2_rect.has_point(mb.position):
			if _active_slot == 2 and pick_2 != "":
				pick_2 = ""
			_active_slot = 2
			queue_redraw()
			accept_event()
			return
		for i in range(_key_rects.size()):
			if _key_rects[i].has_point(mb.position):
				var kid := String((keys[i] as Dictionary).get("id", ""))
				if _active_slot == 1:
					if pick_2 == kid:
						pick_2 = ""
					pick_1 = kid
					_active_slot = 2 if pick_2 == "" else 1
				else:
					if pick_1 == kid:
						pick_1 = ""
					pick_2 = kid
					_active_slot = 1 if pick_1 == "" else 2
				queue_redraw()
				accept_event()
				return


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(off + Vector2(8, 4), size - Vector2(16, 56)), Color("241c15"), Color("8d6e3f"), 14, 2)
	draw_set_transform(off, 0.0, Vector2.ONE)

	var icon_box := Rect2(24, 14, 36, 36)
	box(icon_box, Color("382d1e"), accent, 8, 2)
	draw_texture_rect(TEX_VAULT, Rect2(28, 18, 28, 28), false)
	txt(Vector2(70, 38), title_text, 19, accent)

	box(_story_rect, Color("302519"), Color("c99b42"), 9, 1)
	wrap_txt(_story_rect.position + Vector2(14, 22), story_text, 14, Color("fff3d4"), _story_rect.size.x - 28)

	var y_beam: float = _chest_rect.get_center().y
	draw_line(Vector2(_slot1_rect.end.x, y_beam), Vector2(_chest_rect.position.x, y_beam), Color("e8b84a"), 3.0)
	draw_line(Vector2(_chest_rect.end.x, y_beam), Vector2(_slot2_rect.position.x, y_beam), Color("6bd8f2"), 3.0)

	_draw_keyhole_slot(_slot1_rect, 1, slot1_label, pick_1)
	box(_chest_rect, Color("382b1a"), Color("e8b84a"), 11, 2)
	draw_texture_rect(TEX_VAULT, Rect2(_chest_rect.position + Vector2((_chest_rect.size.x - 34.0) * 0.5, 8), Vector2(34, 34)), false)
	txt_center(Rect2(_chest_rect.position.x, _chest_rect.position.y + 46, _chest_rect.size.x, 24), "INTI RSA", 13, Color("ffe18c"))
	_draw_keyhole_slot(_slot2_rect, 2, slot2_label, pick_2)

	txt(Vector2(26, 262), "PILIH KARTU RUMUS / PARAMETER / KUNCI RSA UNTUK MENGISI TAHAP 1 & TAHAP 2:", 12, Color("e6c884"))
	for i in range(_key_rects.size()):
		_draw_key_card(i)

	txt(Vector2(26, size.y - 70), "Klik kartu di bawah untuk mengisi Tahap 1 lalu Tahap 2. Klik kotak Tahap di atas untuk mengganti.", 13, Color(0.85, 0.79, 0.68))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_keyhole_slot(r: Rect2, idx: int, lbl: String, picked_id: String) -> void:
	var active: bool = (_active_slot == idx)
	var bg := Color("382c1d") if active else Color("292016")
	var bd := Color("ffd666") if active else Color("6e5635")
	box(r, bg, bd, 11, 3 if active else 2)

	txt(r.position + Vector2(12, 22), lbl, 13, Color("ffd97d") if active else Color("d8c39e"))
	var inner := Rect2(r.position.x + 10, r.position.y + 32, r.size.x - 20, 62)
	if picked_id != "":
		var kd := _key_by_id(picked_id)
		var kind := String(kd.get("kind", "pub"))
		var kcol := Color("f08c6b") if kind == "priv" else (Color("c496f4") if kind == "hash" else Color("6bd8f2"))
		box(inner, Color("1a1510"), kcol, 8, 2)
		draw_texture_rect(_tex_for_kind(kind), Rect2(inner.position + Vector2(8, 15), Vector2(30, 30)), false)
		var nm := String(kd.get("name", ""))
		var fsz: int = 13 if nm.length() > 34 else 15
		var y_off: float = 23.0 if nm.length() > 38 else 36.0
		wrap_txt(inner.position + Vector2(46, y_off), nm, fsz, Color.WHITE, inner.size.x - 54.0)
	else:
		box(inner, Color(0, 0, 0, 0.24), Color(1, 1, 1, 0.16), 8, 1)
		txt_center(inner, "● Pilih Kartu untuk Tahap Ini" if active else "Kosong (klik untuk pilih)", 13, Color(0.80, 0.75, 0.65))


func _draw_key_card(i: int) -> void:
	var r: Rect2 = _key_rects[i]
	var kd := keys[i] as Dictionary
	var kid := String(kd.get("id", ""))
	var kind := String(kd.get("kind", "pub"))
	var used_in: int = 1 if pick_1 == kid else (2 if pick_2 == kid else 0)

	var kcol := Color("f08c6b") if kind == "priv" else (Color("c496f4") if kind == "hash" else Color("6bd8f2"))
	var bg := Color("1d2a30") if kind == "pub" else (Color("311f20") if kind == "priv" else Color("271f34"))
	if used_in > 0:
		bg = bg.darkened(0.28)

	box(r, bg, kcol if used_in == 0 else kcol.darkened(0.35), 9, 2)
	draw_texture_rect(_tex_for_kind(kind), Rect2(r.position + Vector2(10, 12), Vector2(32, 32)), false)
	var nm := String(kd.get("name", ""))
	var avail_w: float = r.size.x - (142.0 if used_in > 0 else 56.0)
	var fsz: int = 13 if nm.length() > 38 else 14
	var y_off: float = 22.0 if nm.length() > 44 else 33.0
	wrap_txt(r.position + Vector2(50, y_off), nm, fsz, Color.WHITE if used_in == 0 else Color(0.70, 0.72, 0.74), avail_w)
	if used_in > 0:
		var tag_r := Rect2(r.end.x - 84, r.position.y + 14, 74, 28)
		box(tag_r, Color("4a3814"), Color("ffd666"), 6, 1)
		txt_center(tag_r, "Tahap %d" % used_in, 12, Color("ffe28a"))
