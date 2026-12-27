class_name IoTEdgeActuatorPuzzle
extends VisualPuzzle
## Puzzle 3 Danau Citra (Katup Pipa Otomatis): Edge vs Cloud, Aktuator & Histeresis.
## Menggantikan puzzle mengurutkan langkah Pipa Bocor dengan konsol PLC Pipa Air:
## pemain melihat grafik fluktuasi air di sekitar ambang dan mengonfigurasi
## Lokasi Komputasi (Edge/Cloud), Perangkat Eksekutor (Aktuator/Sensor), dan Histeresis!

const TEX_VALVE := preload("res://assets/ui/danau/icon_valve.png")

var title_text: String = "Kontrol Edge & Histeresis Katup Pipa"
var scenario_text: String = ""
var metric_name: String = "pH Pipa"
var normal_band: String = "Normal: 6,5 – 8,5"
var readings: Array = [7.0, 6.7, 6.4, 6.1, 6.48]

var loc_opts: Array = []
var dev_opts: Array = []
var rule_opts: Array = []
var ans_loc: int = 0
var ans_dev: int = 0
var ans_rule: int = 0

var pick_loc: int = -1
var pick_dev: int = -1
var pick_rule: int = -1

var _loc_rects: Array[Rect2] = []
var _dev_rects: Array[Rect2] = []
var _rule_rects: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset PLC", _reset_plc, false)
	_b_check = make_button("Aktifkan Kontrol Pipa!", _check_plc, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Kontrol Edge & Histeresis Katup Pipa"))
	scenario_text = String(data.get("scenario", ""))
	metric_name = String(data.get("metric", "pH"))
	normal_band = String(data.get("normal_band", ""))
	readings = data.get("readings", [7.0, 6.7, 6.4, 6.1, 6.48])
	loc_opts = data.get("loc_opts", [])
	dev_opts = data.get("dev_opts", [])
	rule_opts = data.get("rule_opts", [])
	ans_loc = int(data.get("ans_loc", 0))
	ans_dev = int(data.get("ans_dev", 0))
	ans_rule = int(data.get("ans_rule", 0))
	pick_loc = -1
	pick_dev = -1
	pick_rule = -1
	done = false
	_layout()
	queue_redraw()


func _reset_plc() -> void:
	if done:
		return
	pick_loc = -1
	pick_dev = -1
	pick_rule = -1
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 404, size.y - 100)
	_b_reset.size = Vector2(146, 42)
	_b_check.position = Vector2(size.x - 246, size.y - 100)
	_b_check.size = Vector2(222, 42)

	_loc_rects.clear()
	_dev_rects.clear()
	_rule_rects.clear()

	var gap: float = 12.0
	var cw: float = (size.x - 44.0 - gap * 2.0) / 3.0
	var top_y: float = 204.0
	for i in range(3):
		var ry: float = top_y + float(i) * 60.0
		_loc_rects.append(Rect2(22.0, ry, cw, 52.0))
		_dev_rects.append(Rect2(22.0 + cw + gap, ry, cw, 52.0))
		_rule_rects.append(Rect2(22.0 + (cw + gap) * 2.0, ry, cw, 52.0))


func _check_plc() -> void:
	if done:
		return
	if pick_loc < 0 or pick_dev < 0 or pick_rule < 0:
		flash("Pilih 1 sakelar pada masing-masing dari 3 kolom PLC di bawah terlebih dahulu!", false, 2.2)
		return
	if pick_loc == ans_loc and pick_dev == ans_dev and pick_rule == ans_rule:
		win("Sistem Pipa Stabil! Eksekusi tepat waktu dan bebas gejala berkedip (chattering)!")
		return
	var errs: Array[String] = []
	if pick_loc != ans_loc:
		errs.append("Lokasi Komputasi")
	if pick_dev != ans_dev:
		errs.append("Perangkat Eksekutor")
	if pick_rule != ans_rule:
		errs.append("Aturan Ambang/Histeresis")
	fail("Konfigurasi belum tepat pada: %s. Periksa kebutuhan latensi, fungsi aktuator, dan pita histeresis!" % ", ".join(errs))


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	for i in range(_loc_rects.size()):
		if i < loc_opts.size() and _loc_rects[i].has_point(mb.position):
			pick_loc = i
			queue_redraw()
			accept_event()
			return
	for i in range(_dev_rects.size()):
		if i < dev_opts.size() and _dev_rects[i].has_point(mb.position):
			pick_dev = i
			queue_redraw()
			accept_event()
			return
	for i in range(_rule_rects.size()):
		if i < rule_opts.size() and _rule_rects[i].has_point(mb.position):
			pick_rule = i
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("101e24"), Color("3e7e8c"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 12), Vector2(36, 36))
	box(icon_box, Color("17353d"), accent, 8, 2)
	if TEX_VALVE != null:
		draw_texture_rect(TEX_VALVE, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)
	txt(off + Vector2(68, 29), title_text, 18, accent)
	txt(off + Vector2(68, 47), scenario_text, 12, Color("d4eef5"))

	# Monitor Pipa & Osilasi Sinyal di Atas
	var mon := Rect2(off + Vector2(22, 58), Vector2(size.x - 44, 114))
	box(mon, Color("0c181e"), Color("3c6e80"), 10, 1)

	# Diagram pipa & katup solenoid di sisi kiri monitor
	var pipe_y: float = mon.position.y + 68.0
	box(Rect2(mon.position.x + 16, pipe_y, 210, 22), Color("1e4d68"), Color("62b6db"), 4, 1)
	box(Rect2(mon.position.x + 98, pipe_y - 22, 46, 24), Color("c9963b"), Color("ffe082"), 5, 1)
	box(Rect2(mon.position.x + 90, pipe_y - 44, 62, 22), Color("293845"), Color("f07d62"), 5, 1)
	txt_center(Rect2(mon.position.x + 90, pipe_y - 44, 62, 22), "PLC KATUP", 10, Color("ffd2c4"))
	txt(mon.position + Vector2(16, 20), metric_name + "  ·  " + normal_band, 12, Color("ffe082"))

	# Plot 5 pembacaan sensor di sisi kanan monitor
	var gx: float = mon.position.x + 252.0
	var gw: float = mon.size.x - 270.0
	var gy: float = mon.position.y + 18.0
	var gh: float = 78.0
	box(Rect2(gx, gy, gw, gh), Color("091217"), Color("274754"), 7, 1)
	if readings.size() >= 2:
		var vmin: float = float(readings[0])
		var vmax: float = float(readings[0])
		for rv in readings:
			vmin = minf(vmin, float(rv))
			vmax = maxf(vmax, float(rv))
		var span: float = maxf(0.5, vmax - vmin)
		var pts := PackedVector2Array()
		for k in range(readings.size()):
			var px: float = gx + 34.0 + float(k) * ((gw - 68.0) / float(readings.size() - 1))
			var norm: float = (float(readings[k]) - vmin) / span
			var py: float = gy + gh - 18.0 - norm * (gh - 36.0)
			pts.append(Vector2(px, py))
		draw_polyline(pts, Color("55d6f2"), 2.5)
		for k in range(pts.size()):
			var p: Vector2 = pts[k]
			draw_circle(p, 4.5, Color("ff8a66") if k == 3 else Color("8ff0c6"))
			txt_center(Rect2(p.x - 28, p.y - 20, 56, 16), str(readings[k]), 11, Color.WHITE)

	# Header 3 Kolom Sakelar PLC
	var gap: float = 12.0
	var cw: float = (size.x - 44.0 - gap * 2.0) / 3.0
	var headers := ["1. LOKASI KOMPUTASI", "2. PERANGKAT EKSEKUTOR", "3. AMBANG & HISTERESIS"]
	var hcols := [Color("8ce8ff"), Color("ffd97d"), Color("9ef0b4")]
	for c in range(3):
		var hx: float = off.x + 22.0 + float(c) * (cw + gap)
		txt(Vector2(hx + 4, off.y + 194), headers[c], 12, hcols[c])

	_draw_col(_loc_rects, loc_opts, pick_loc, off, Color("4fb8d6"))
	_draw_col(_dev_rects, dev_opts, pick_dev, off, Color("e8b84a"))
	_draw_col(_rule_rects, rule_opts, pick_rule, off, Color("5cd68d"))

	txt(off + Vector2(22, size.y - 72), "Histeresis memisahkan ambang aktif & ambang reset agar katup tidak rusak berkedip cepat.", 12, Color("9cd6e6"))

	draw_feedback_bar()


func _draw_col(rects: Array[Rect2], opts: Array, picked: int, off: Vector2, hi_col: Color) -> void:
	for i in range(rects.size()):
		if i >= opts.size():
			break
		var r := Rect2(rects[i].position + off, rects[i].size)
		var sel: bool = (i == picked)
		box(r, Color("1f3b47") if sel else Color("152830"), hi_col if sel else Color("385c6b"), 8, 2 if sel else 1)
		draw_circle(r.position + Vector2(14, r.size.y * 0.5), 5.0, hi_col if sel else Color("324d59"))
		var s: String = String(opts[i])
		var y_off: float = 14.0 if s.length() > 30 else 21.0
		wrap_txt(r.position + Vector2(26, y_off), s, 12, Color.WHITE if sel else Color("cde4ec"), r.size.x - 34.0)
