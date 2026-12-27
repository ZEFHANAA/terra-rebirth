class_name OSMemoryFitPuzzle
extends VisualPuzzle
## Mini-game 2 Pabrik Limbah (Ruang Kendali): Motherboard Slot Memori RAM.
## Pemain melihat ukuran Kartrid Program (MB) di atas, lalu mengeklik 1 dari 4
## Slot RAM pada motherboard yang KOSONG, CUKUP MUAT, dan sesuai aturan soal.

const TEX_RAM := preload("res://assets/ui/pabrik/icon_ram.png")

var title_text := "Alokasi Slot Memori RAM"
var prog_name := "Program Filter"
var prog_mb := 45
var rule_text := ""
var slots: Array = []
var expected_idx := 0

var selected_idx := -1
var _hover_idx := -1
var _slot_rects: Array[Rect2] = []
var _cart_rect := Rect2()
var _b_check: Button


func _ready() -> void:
	_b_check = make_button("Pasang ke RAM!", _check_answer, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Slot Memori RAM"))
	prog_name = String(data.get("prog_name", "Program Mesin"))
	prog_mb = int(data.get("prog_mb", 40))
	rule_text = String(data.get("rule", "Klik slot RAM kosong yang cukup muat!"))
	slots = data.get("slots", [])
	expected_idx = int(data.get("answer", 0))
	selected_idx = -1
	_hover_idx = -1
	done = false
	_layout()
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_check.position = Vector2(size.x - 234, size.y - 96)
	_b_check.size = Vector2(208, 44)

	_cart_rect = Rect2(26, 68, size.x - 52, 66)
	_slot_rects.clear()
	var n := slots.size()
	if n == 0:
		return
	var left := 26.0
	var top := 152.0
	var gap := 14.0
	var sw := (size.x - 52.0 - gap * float(n - 1)) / float(n)
	var sh := minf(236.0, size.y - top - 116.0)
	for i in range(n):
		_slot_rects.append(Rect2(left + float(i) * (sw + gap), top, sw, sh))


func _slot_at(p: Vector2) -> int:
	for i in range(_slot_rects.size()):
		if _slot_rects[i].has_point(p):
			return i
	return -1


func _check_answer() -> void:
	if done:
		return
	if selected_idx < 0 or selected_idx >= slots.size():
		flash("Klik salah satu Slot RAM di bawah terlebih dahulu!", false, 2.2)
		return
	var sl := slots[selected_idx] as Dictionary
	if bool(sl.get("used", false)):
		fail("%s sedang DIPAKAI sistem! Pilih slot RAM yang berstatus KOSONG." % String(sl.get("label", "Slot")))
		return
	var cap := int(sl.get("mb", 0))
	if cap < prog_mb:
		fail("%s (%d MB) terlalu kecil untuk program %d MB! Cari slot yang lebih besar." % [String(sl.get("label", "Slot")), cap, prog_mb])
		return
	if selected_idx == expected_idx:
		win("Kartrid RAM terpasang sempurna di %s (%d MB)!" % [String(sl.get("label", "Slot")), cap])
		return
	fail("%s memang muat, tetapi belum sesuai aturan yang diminta di atas (perhatikan sisa ruang / posisi kiri)!" % String(sl.get("label", "Slot")))


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			var si := _slot_at(mb.position)
			if si >= 0:
				selected_idx = si
				queue_redraw()
				accept_event()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var h := _slot_at(mm.position)
		if h != _hover_idx:
			_hover_idx = h
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("16201e"), Color("4d7a68"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	draw_texture_rect(TEX_RAM, Rect2(24, 15, 38, 38), false)
	txt(Vector2(72, 36), title_text, 22, accent)
	txt(Vector2(72, 58), rule_text, 15, Color("fff2c2"))

	# Kartrid Program yang akan dipasang
	box(_cart_rect, Color("22362f"), Color("6be3a4"), 11, 2)
	draw_texture_rect(TEX_RAM, Rect2(_cart_rect.position + Vector2(14, 13), Vector2(40, 40)), false)
	txt(_cart_rect.position + Vector2(66, 28), "KARTRID PROGRAM BARU:  " + prog_name, 16, Color("9affc6"))
	txt(_cart_rect.position + Vector2(66, 51), "Ukuran Memori yang Dibutuhkan:   %d MB" % prog_mb, 16, Color.WHITE)

	# 4 Slot Motherboard RAM
	var max_mb := 100
	for s in slots:
		max_mb = maxi(max_mb, int((s as Dictionary).get("mb", 0)))

	for i in range(slots.size()):
		_draw_ram_slot(i, max_mb)

	var ly := size.y - 80.0
	txt(Vector2(26, ly + 10), "Klik slot RAM yang kosong dan ukurannya mencukupi sesuai petunjuk di atas!", 14, Color(0.82, 0.90, 0.86))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_ram_slot(i: int, max_mb: int) -> void:
	var r: Rect2 = _slot_rects[i]
	var sl := slots[i] as Dictionary
	var used := bool(sl.get("used", false))
	var cap := int(sl.get("mb", 0))
	var chosen := selected_idx == i
	var hot := _hover_idx == i
	var fits := (not used) and (cap >= prog_mb)

	var bg := Color("262a30") if used else Color("1d2e29")
	var bd := Color("59606a") if used else Color("4d7c6a")
	if chosen:
		bg = Color("233f33") if fits else Color("422322")
		bd = Color("6be3a4") if fits else Color("e8705c")
	elif hot:
		bd = accent

	box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 12, 0)
	box(r, bg, bd, 12, 4 if chosen else (3 if hot else 2))

	# Judul slot & kapasitas
	txt_center(Rect2(r.position.x, r.position.y + 8, r.size.x, 24), String(sl.get("label", "Slot")), 17, Color.WHITE)
	var cap_col := Color("a6b0ba") if used else Color("ffd86b")
	txt_center(Rect2(r.position.x, r.position.y + 32, r.size.x, 26), "Kapasitas: %d MB" % cap, 16, cap_col)

	# Tabung visual tinggi kapasitas RAM
	var well := Rect2(r.position.x + 18, r.position.y + 66, r.size.x - 36, r.size.y - 122)
	box(well, Color("101816"), Color(1, 1, 1, 0.16), 8, 1)

	var cap_h := clampf(float(cap) / float(max_mb), 0.20, 1.0) * (well.size.y - 8.0)
	var cap_rect := Rect2(well.position.x + 4, well.end.y - 4 - cap_h, well.size.x - 8, cap_h)

	if used:
		box(cap_rect, Color("454c56"), Color("6c7582"), 6, 1)
		txt_center(cap_rect, "[TERPAKAI SISTEM]", 13, Color("d4dce6"))
	else:
		box(cap_rect, Color("244a3d"), Color("54a889"), 6, 1)
		if chosen and fits:
			var used_h := clampf(float(prog_mb) / float(cap), 0.15, 1.0) * cap_rect.size.y
			var plug_r := Rect2(cap_rect.position.x + 2, cap_rect.end.y - used_h, cap_rect.size.x - 4, used_h)
			box(plug_r, Color("e58a2e"), Color("ffd494"), 5, 2)
			txt_center(plug_r, "%d MB" % prog_mb, 14, Color("241506"))
		else:
			txt_center(cap_rect, "KOSONG · %d MB" % cap, 14, Color("9fe8cb"))

	# Pin konektor emas di kaki slot
	for p_i in range(6):
		var px := r.position.x + 26.0 + float(p_i) * ((r.size.x - 52.0) / 5.0)
		draw_rect(Rect2(px - 4, r.end.y - 12, 8, 8), Color("d8a948"), true)

	# Keterangan sisa / muat di bawah tabung
	var info_r := Rect2(r.position.x + 10, r.end.y - 46, r.size.x - 20, 28)
	if used:
		txt_center(info_r, "Tidak bisa diisi", 13, Color("9aa3ad"))
	elif cap < prog_mb:
		txt_center(info_r, "Kekecilan (kurang %d MB)" % (prog_mb - cap), 13, Color("f08c7a"))
	else:
		var rem := cap - prog_mb
		box(info_r, Color("1f4734") if chosen else Color(0, 0, 0, 0.2), Color(0, 0, 0, 0), 6, 0)
		txt_center(info_r, "✓ Muat! (Sisa %d MB)" % rem, 13, Color("9affc4"))
