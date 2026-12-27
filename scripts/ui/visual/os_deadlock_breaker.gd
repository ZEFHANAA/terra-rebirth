class_name OSDeadlockPuzzle
extends VisualPuzzle
## Mini-game 3 Pabrik Limbah (Mesin Utama): Pemutus Kunci Macet (Deadlock Breaker).
## Tiga robot pabrik tampil berdampingan: dua robot saling mengunci alat (MACET /
## roda gigi berhenti + lampu merah) dan satu robot berjalan lancar (roda gigi
## berputar + lampu hijau). Pemain mengeklik Robot MACET berprogres terkecil!

const TEX_LOCK := preload("res://assets/ui/pabrik/icon_deadlock.png")
const TEX_ROBOT := preload("res://assets/ui/pabrik/icon_robot.png")

var title_text := "Pemutus Macet (Deadlock)"
var prompt_text := ""
var robots: Array = []
var expected_idx := 0

var selected_idx := -1
var _hover_idx := -1
var _spin_t := 0.0
var _card_rects: Array[Rect2] = []
var _b_check: Button


func _ready() -> void:
	_b_check = make_button("Lepas Kunci Macet!", _check_answer, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Pemutus Deadlock"))
	prompt_text = String(data.get("prompt", "Klik 1 Robot yang sedang MACET dan progresnya PALING KECIL!"))
	robots = data.get("robots", [])
	expected_idx = int(data.get("answer", 0))
	selected_idx = -1
	_hover_idx = -1
	done = false
	_layout()
	queue_redraw()


func _tick(delta: float) -> bool:
	_spin_t = fmod(_spin_t + delta * 2.4, TAU)
	return true


func _layout() -> void:
	if _b_check == null:
		return
	_b_check.position = Vector2(size.x - 246, size.y - 96)
	_b_check.size = Vector2(220, 44)

	_card_rects.clear()
	var n := robots.size()
	if n == 0:
		return
	var left := 26.0
	var top := 92.0
	var gap := 18.0
	var cw := (size.x - 52.0 - gap * float(n - 1)) / float(n)
	var ch := minf(294.0, size.y - top - 114.0)
	for i in range(n):
		_card_rects.append(Rect2(left + float(i) * (cw + gap), top, cw, ch))


func _card_at(p: Vector2) -> int:
	for i in range(_card_rects.size()):
		if _card_rects[i].has_point(p):
			return i
	return -1


func _check_answer() -> void:
	if done:
		return
	if selected_idx < 0 or selected_idx >= robots.size():
		flash("Klik salah satu kartu Robot di atas terlebih dahulu!", false, 2.2)
		return
	var rb := robots[selected_idx] as Dictionary
	if not bool(rb.get("jammed", false)):
		fail("%s sedang berjalan LANCAR (tidak ikut macet), jadi jangan dihentikan! Pilih robot yang berlampu MERAH (MACET)." % String(rb.get("name", "Robot")))
		return
	if selected_idx == expected_idx:
		win("Deadlock terputus! %s mengalah sebentar sehingga seluruh mesin kembali berputar lancar!" % String(rb.get("name", "Robot")))
		return
	fail("%s sudah hampir selesai (%d%%)! Pilih robot MACET satunya yang angka progresnya jauh lebih kecil." % [
		String(rb.get("name", "Robot")), int(rb.get("prog", 0))
	])


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			var ci := _card_at(mb.position)
			if ci >= 0:
				selected_idx = ci
				queue_redraw()
				accept_event()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var h := _card_at(mm.position)
		if h != _hover_idx:
			_hover_idx = h
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("1b1d24"), Color("6c5b56"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	draw_texture_rect(TEX_LOCK, Rect2(24, 15, 38, 38), false)
	txt(Vector2(72, 36), title_text, 22, accent)
	txt(Vector2(72, 59), prompt_text, 15, Color("fff0c2"))

	for i in range(robots.size()):
		_draw_robot_card(i)

	var ly := size.y - 80.0
	txt(Vector2(26, ly + 10), "Tips: Cari robot bertanda MERAH (MACET) yang persentase progres kerjanya paling kecil!", 14, Color(0.84, 0.88, 0.92))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_robot_card(i: int) -> void:
	var r: Rect2 = _card_rects[i]
	var rb := robots[i] as Dictionary
	var jammed := bool(rb.get("jammed", false)) and not done
	var chosen := selected_idx == i
	var hot := _hover_idx == i

	var bg := Color("302022") if jammed else Color("1d2f27")
	var bd := Color("e06652") if jammed else Color("58b87c")
	if chosen:
		bg = bg.lightened(0.10)
		bd = Color("ffd460")
	elif hot:
		bd = bd.lightened(0.22)

	box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.38), Color(0, 0, 0, 0), 12, 0)
	box(r, bg, bd, 12, 4 if chosen else (3 if hot else 2))

	# Pita status MACET vs LANCAR di puncak kartu
	var st_r := Rect2(r.position.x + 12, r.position.y + 12, r.size.x - 24, 34)
	if jammed:
		box(st_r, Color("5c1e1a"), Color("f07662"), 8, 2)
		txt_center(st_r, "[!] MACET (SALING TUNGGU)", 14, Color("ffd4cc"))
	else:
		box(st_r, Color("1a472a"), Color("6be39a"), 8, 2)
		txt_center(st_r, "✓ LANCAR (AMAN)", 14, Color("c4ffda"))

	# Ikon robot + roda gigi (berputar bila lancar, membeku bila macet!)
	draw_texture_rect(TEX_ROBOT, Rect2(r.position + Vector2(18, 58), Vector2(46, 46)), false)
	txt(r.position + Vector2(74, 88), String(rb.get("name", "Robot")), 20, Color.WHITE)
	var gear_ang := 0.0 if jammed else _spin_t
	_draw_gear(Vector2(r.end.x - 36, r.position.y + 81), 18.0, gear_ang, Color("f07662") if jammed else Color("6be39a"))

	# Kotak alat yang dipegang & ditunggu
	var hold_r := Rect2(r.position.x + 14, r.position.y + 118, r.size.x - 28, 34)
	box(hold_r, Color(0, 0, 0, 0.26), Color(1, 1, 1, 0.12), 7, 1)
	txt(hold_r.position + Vector2(12, 23), "Memegang:  " + String(rb.get("hold", "-")), 14, Color("ffe3a3"))

	var want_r := Rect2(r.position.x + 14, r.position.y + 158, r.size.x - 28, 34)
	box(want_r, Color(0, 0, 0, 0.26), Color(1, 1, 1, 0.12), 7, 1)
	var w_col := Color("ffada0") if jammed else Color(0.75, 0.85, 0.80)
	txt(want_r.position + Vector2(12, 23), "Menunggu:  " + String(rb.get("want", "-")), 14, w_col)

	# Bar Progres Kerja yang besar & jelas
	var prog := int(rb.get("prog", 0))
	txt(Vector2(r.position.x + 16, r.position.y + 216), "Progres Kerja Saat Ini:  %d%%" % prog, 15, Color.WHITE)
	var bar_bg := Rect2(r.position.x + 14, r.position.y + 224, r.size.x - 28, 22)
	box(bar_bg, Color("11151a"), Color(1, 1, 1, 0.2), 6, 1)
	var fill_w := maxf(10.0, (bar_bg.size.x - 4.0) * clampf(float(prog) / 100.0, 0.0, 1.0))
	var p_col := Color("6be39a") if prog >= 50 else Color("f0be46")
	box(Rect2(bar_bg.position + Vector2(2, 2), Vector2(fill_w, bar_bg.size.y - 4)), p_col, Color(0, 0, 0, 0), 5, 0)

	# Label tombol pilih di bawah kartu
	var pick_r := Rect2(r.position.x + 14, r.end.y - 36, r.size.x - 28, 26)
	if chosen:
		box(pick_r, Color("4f3a10"), Color("ffd460"), 6, 1)
		txt_center(pick_r, "● Dipilih untuk Mengalah", 13, Color("ffe89e"))
	else:
		txt_center(pick_r, "Klik untuk pilih robot ini", 12, Color(0.72, 0.76, 0.82))


func _draw_gear(c: Vector2, rad: float, ang: float, col: Color) -> void:
	for k in range(6):
		var a := ang + float(k) * TAU / 6.0
		var p1 := c + Vector2(cos(a), sin(a)) * (rad - 4.0)
		var p2 := c + Vector2(cos(a), sin(a)) * (rad + 4.0)
		draw_line(p1, p2, col, 5.0, true)
	draw_arc(c, rad - 3.0, 0.0, TAU, 24, col, 4.0, true)
	draw_circle(c, 5.0, Color("1b1d24"))
