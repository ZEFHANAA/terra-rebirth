class_name DBValveFilterPuzzle
extends VisualPuzzle
## Puzzle Pompa Rusak (Hutan Pengetahuan) — Saringan Air 2 Tombol Simpel.
## Desain ramah pemula: hanya ada 2 tombol besar di atas pipa air dan 4 botol
## sampel visual di bawahnya. Pemain cukup mengeklik kedua tombol pada pipa
## agar sesuai permintaan soal, lalu menekan "Nyalakan Pompa!".

const TEX_VALVE := preload("res://assets/ui/hutan/pump_valve.png")
const TEX_OK := preload("res://assets/ui/hutan/scan_ok.png")

var title_text := "Saringan Pompa Air"
var prompt_text := ""
var label_1 := "Lokasi"
var opts_1: Array = []
var label_2 := "Syarat pH"
var opts_2: Array = []
var ans_1 := ""
var ans_2 := ""
var bottles: Array = []

var _idx_1 := 0
var _idx_2 := 0
var _flow_t := 0.0
var _ang_1 := 0.0
var _ang_2 := 0.0
var _target_ang_1 := 0.0
var _target_ang_2 := 0.0

var _btn1_rect := Rect2()
var _btn2_rect := Rect2()
var _bottle_rects: Array[Rect2] = []

var _b_pump: Button


func _ready() -> void:
	_b_pump = make_button("Nyalakan Pompa!", _activate_pump, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Saringan Pompa Air"))
	prompt_text = String(data.get("prompt", "Klik 2 tombol pada pipa agar sesuai dengan air yang diminta!"))
	label_1 = String(data.get("label_1", "Lokasi"))
	opts_1 = data.get("opts_1", ["Hulu", "Rawa", "Hilir"])
	label_2 = String(data.get("label_2", "Syarat"))
	opts_2 = data.get("opts_2", ["pH < 6", "pH = 7", "pH > 7"])
	ans_1 = String(data.get("ans_1", ""))
	ans_2 = String(data.get("ans_2", ""))
	bottles = data.get("bottles", [])

	# Mulai dari posisi katup yang belum langsung benar
	_idx_1 = 0
	if opts_1.size() > 1 and String(opts_1[0]) == ans_1:
		_idx_1 = 1
	_idx_2 = 0
	if opts_2.size() > 1 and String(opts_2[0]) == ans_2:
		_idx_2 = 1

	_ang_1 = 0.0
	_ang_2 = 0.0
	_target_ang_1 = 0.0
	_target_ang_2 = 0.0
	done = false
	_layout()
	queue_redraw()


func _tick(delta: float) -> bool:
	_flow_t = fmod(_flow_t + delta * 80.0, 28.0)
	_ang_1 = lerpf(_ang_1, _target_ang_1, minf(1.0, delta * 12.0))
	_ang_2 = lerpf(_ang_2, _target_ang_2, minf(1.0, delta * 12.0))
	return true


func _layout() -> void:
	if _b_pump == null:
		return
	_b_pump.position = Vector2(size.x - 230, size.y - 96)
	_b_pump.size = Vector2(204, 44)

	var cx := size.x * 0.5
	var pipe_y := 102.0
	_btn1_rect = Rect2(cx - 356, pipe_y, 310, 88)
	_btn2_rect = Rect2(cx + 46, pipe_y, 310, 88)

	_bottle_rects.clear()
	var n := bottles.size()
	if n == 0:
		return
	var left := 26.0
	var total_w := size.x - 52.0
	var gap := 14.0
	var bw := (total_w - gap * float(n - 1)) / float(n)
	var btop := 222.0
	var bh := minf(152.0, size.y - 332.0)
	for i in range(n):
		_bottle_rects.append(Rect2(left + float(i) * (bw + gap), btop, bw, bh))


func _cur_1() -> String:
	return String(opts_1[_idx_1]) if not opts_1.is_empty() else ""


func _cur_2() -> String:
	return String(opts_2[_idx_2]) if not opts_2.is_empty() else ""


func _bottle_matches(b: Dictionary) -> bool:
	return String(b.get("c1", "")) == _cur_1() and String(b.get("c2", "")) == _cur_2()


func _activate_pump() -> void:
	if done:
		return
	if _cur_1() == ans_1 and _cur_2() == ans_2:
		win("Pompa menyala! Saringan %s = %s dan %s sudah tepat." % [label_1, ans_1, ans_2])
		return
	if _cur_1() != ans_1 and _cur_2() == ans_2:
		fail("Tombol kanan sudah benar, tetapi tombol kiri (%s) masih '%s'. Klik tombol kiri untuk mengubahnya!" % [label_1, _cur_1()])
	elif _cur_1() == ans_1 and _cur_2() != ans_2:
		fail("Tombol kiri sudah benar, tetapi tombol kanan (%s) masih '%s'. Klik tombol kanan untuk mengubahnya!" % [label_2, _cur_2()])
	else:
		fail("Kedua tombol katup belum cocok dengan permintaan di atas. Klik masing-masing tombol pada pipa untuk menggantinya!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if not mb.pressed:
			return
		if _btn1_rect.has_point(mb.position):
			_idx_1 = (_idx_1 + 1) % maxi(1, opts_1.size())
			_target_ang_1 += PI * 0.5
			queue_redraw()
			accept_event()
		elif _btn2_rect.has_point(mb.position):
			_idx_2 = (_idx_2 + 1) % maxi(1, opts_2.size())
			_target_ang_2 += PI * 0.5
			queue_redraw()
			accept_event()


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("14241e"), Color("4c7858"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	# Satu header jelas di atas
	draw_texture_rect(TEX_VALVE, Rect2(24, 15, 38, 38), false)
	txt(Vector2(72, 36), title_text, 22, accent)
	txt(Vector2(72, 60), prompt_text, 16, Color("fff3c4"))

	# Pipa air horizontal besar di tengah atas
	var py := _btn1_rect.get_center().y
	_draw_pipe(Vector2(28, py), Vector2(size.x - 28, py))

	# Sambungan kata "DAN" di tengah antara 2 katup
	var and_r := Rect2(size.x * 0.5 - 38, py - 20, 76, 40)
	box(and_r, Color("3c2d14"), Color("f0be46"), 10, 2)
	txt_center(and_r, "DAN", 16, Color("ffe07d"))

	# Dua tombol katup besar yang sangat jelas untuk diklik
	_draw_valve_card(_btn1_rect, "KATUP 1 · " + label_1.to_upper(), label_1 + " = " + _cur_1(), _ang_1, Color("9cd670"), Color("223920"))
	_draw_valve_card(_btn2_rect, "KATUP 2 · " + label_2.to_upper(), _cur_2(), _ang_2, Color("72d8e8"), Color("1b353f"))

	# Empat botol sampel air di bawah untuk memperlihatkan hasil saringan secara langsung
	txt(Vector2(28, 212), "Pratinjau Botol Air yang Lolos Saringan Saat Ini:", 14, Color(0.80, 0.92, 0.86))
	for i in range(bottles.size()):
		_draw_bottle_card(i)

	var ly := size.y - 80.0
	txt(Vector2(26, ly + 10), "Cara main: Klik kotak KATUP 1 dan KATUP 2 di atas sampai sama dengan permintaan soal, lalu tekan Nyalakan Pompa!", 14, Color(0.86, 0.93, 0.84))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_pipe(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, Color(0, 0, 0, 0.45), 26.0, true)
	draw_line(a, b, Color("294852"), 20.0, true)
	var len := a.distance_to(b)
	var dir := (b - a) / maxf(1.0, len)
	var d := _flow_t
	while d < len - 6.0:
		draw_circle(a + dir * d, 4.5, Color("5cd3f4"))
		d += 28.0


func _draw_valve_card(r: Rect2, header_str: String, value_str: String, ang: float, border_c: Color, bg_c: Color) -> void:
	box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 12, 0)
	box(r, bg_c, border_c, 12, 3)

	# Roda katup berputar di sisi kiri kartu
	var wc := r.position + Vector2(38, r.size.y * 0.5)
	draw_circle(wc, 24.0, Color(0, 0, 0, 0.35))
	draw_arc(wc, 22.0, 0.0, TAU, 24, Color("e88a68"), 4.0, true)
	for i in range(3):
		var a := ang + float(i) * PI / 3.0
		var v := Vector2(cos(a), sin(a)) * 19.0
		draw_line(wc - v, wc + v, Color("e88a68"), 2.8, true)
	draw_circle(wc, 6.0, Color("ffd86b"))

	txt(r.position + Vector2(74, 26), header_str, 13, border_c.lightened(0.25))
	txt(r.position + Vector2(74, 54), value_str, 20, Color.WHITE)
	txt(r.position + Vector2(74, 75), "<> Klik untuk ganti pilihan", 12, Color(0.84, 0.90, 0.86))


func _draw_bottle_card(i: int) -> void:
	var r: Rect2 = _bottle_rects[i]
	var b := bottles[i] as Dictionary
	var ok_pass := _bottle_matches(b)

	var bg := Color("1f4236") if ok_pass else Color("1a2623")
	var bd := Color("6be39a") if ok_pass else Color(1, 1, 1, 0.14)
	box(r, bg, bd, 12, 3 if ok_pass else 1)

	# Gambar botol kaca sederhana di kiri kartu
	var bx := r.position.x + 16.0
	var by := r.position.y + 24.0
	box(Rect2(bx + 10, by - 8, 16, 10), Color("c49a5b"), Color("3e2b14"), 3, 1)
	box(Rect2(bx, by, 36, r.size.y - 44), Color("163038"), Color("8ad6ea") if ok_pass else Color("4d646b"), 8, 2)
	box(Rect2(bx + 4, by + 18, 28, r.size.y - 66), Color("4fc8f0") if ok_pass else Color("334c54"), Color(0, 0, 0, 0), 5, 0)

	txt(Vector2(bx + 50, r.position.y + 36), String(b.get("id", "Botol")), 17, Color.WHITE if ok_pass else Color(0.75, 0.80, 0.78))
	txt(Vector2(bx + 50, r.position.y + 64), String(b.get("info", "")), 15, Color("d8f6ea") if ok_pass else Color(0.66, 0.72, 0.70))

	var pill := Rect2(bx + 48, r.end.y - 42, r.size.x - 76, 28)
	if ok_pass:
		box(pill, Color("29633c"), Color("7ff0a8"), 7, 1)
		txt_center(pill, "✓ LOLOS SARINGAN", 13, Color.WHITE)
	else:
		box(pill, Color(0, 0, 0, 0.25), Color(0, 0, 0, 0), 7, 0)
		txt_center(pill, "Tertahan", 12, Color(0.62, 0.68, 0.66))
