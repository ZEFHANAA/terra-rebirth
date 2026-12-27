class_name IoTCalibrationADCPuzzle
extends VisualPuzzle
## Puzzle 2 Danau Citra (Dermaga Sensor): Kalibrasi Offset Sensor, Resolusi ADC & Nyquist.
## Pemain menyetel kenop Offset Kalibrasi presisi agar pembacaan sensor selaras
## dengan Larutan Acuan, sekaligus memilih parameter konversi ADC / Sampling Nyquist!

const TEX_CALIB := preload("res://assets/ui/danau/icon_calib.png")

var title_text: String = "Kalibrasi Sensor & Akuisisi ADC"
var unit_str: String = "pH"
var ref_label: String = "Larutan Buffer Acuan"
var ref_val: float = 7.0
var raw_val: float = 7.4
var step_val: float = 0.1
var min_off: float = -1.0
var max_off: float = 1.0
var ans_offset: float = -0.4

var adc_question: String = ""
var adc_choices: Array = []
var ans_adc: int = 0

var cur_offset: float = 0.0
var offset_touched: bool = false
var selected_adc: int = -1

var _minus_rect := Rect2()
var _plus_rect := Rect2()
var _choice_rects: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Alat", _reset_calib, false)
	_b_check = make_button("Simpan Kalibrasi!", _check_calib, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Kalibrasi Sensor & Akuisisi ADC"))
	unit_str = String(data.get("unit", "pH"))
	ref_label = String(data.get("ref_label", "Larutan Buffer Acuan"))
	ref_val = float(data.get("ref_val", 7.0))
	raw_val = float(data.get("raw_val", 7.4))
	step_val = float(data.get("step", 0.1))
	min_off = float(data.get("min_off", -1.0))
	max_off = float(data.get("max_off", 1.0))
	ans_offset = float(data.get("ans_offset", -0.4))
	adc_question = String(data.get("adc_question", ""))
	adc_choices = data.get("adc_choices", [])
	ans_adc = int(data.get("ans_adc", 0))
	cur_offset = 0.0
	offset_touched = false
	selected_adc = -1
	done = false
	_layout()
	queue_redraw()


func _reset_calib() -> void:
	if done:
		return
	cur_offset = 0.0
	offset_touched = false
	selected_adc = -1
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 398, size.y - 100)
	_b_reset.size = Vector2(148, 42)
	_b_check.position = Vector2(size.x - 238, size.y - 100)
	_b_check.size = Vector2(214, 42)

	_minus_rect = Rect2(40, 290, 62, 46)
	_plus_rect = Rect2(290, 290, 62, 46)

	_choice_rects.clear()
	var rx: float = 390.0
	var rw: float = size.x - rx - 24.0
	for i in range(adc_choices.size()):
		_choice_rects.append(Rect2(rx + 12.0, 152.0 + float(i) * 56.0, rw - 24.0, 48.0))


func _fmt(v: float) -> String:
	return "%.1f %s" % [v, unit_str]


func _fmt_signed(v: float) -> String:
	if absf(v) < 0.001:
		return "0.0 %s" % unit_str
	return ("%+.1f %s" % [v, unit_str])


func _check_calib() -> void:
	if done:
		return
	if not offset_touched or absf(cur_offset) < 0.001:
		flash("Atur kenop Offset Kalibrasi [ - ] / [ + ] di panel kiri terlebih dahulu!", false, 2.2)
		return
	if selected_adc < 0:
		flash("Pilih salah satu konfigurasi ADC / Sampling Nyquist di panel kanan terlebih dahulu!", false, 2.2)
		return
	var off_ok: bool = absf(cur_offset - ans_offset) < 0.02
	var adc_ok: bool = (selected_adc == ans_adc)
	if off_ok and adc_ok:
		win("Kalibrasi Presisi! Offset %s menyelaraskan sensor ke %s & parameter ADC valid." % [
			_fmt_signed(cur_offset), _fmt(ref_val)
		])
	elif not off_ok and adc_ok:
		fail("Parameter ADC sudah tepat, tetapi Offset %s menghasilkan %.1f (seharusnya sama dengan Acuan %.1f %s)!" % [
			_fmt_signed(cur_offset), raw_val + cur_offset, ref_val, unit_str
		])
	elif off_ok and not adc_ok:
		fail("Offset Kalibrasi sudah tepat (%s), tetapi pilihan perhitungan ADC / Sampling Nyquist di kanan belum benar!" % _fmt_signed(cur_offset))
	else:
		fail("Offset kalibrasi maupun pilihan ADC belum tepat. Ingat: Terkalibrasi = Pembacaan Mentah + Offset!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	if _minus_rect.has_point(mb.position):
		cur_offset = clampf(snappedf(cur_offset - step_val, 0.01), min_off, max_off)
		offset_touched = true
		queue_redraw()
		accept_event()
		return
	if _plus_rect.has_point(mb.position):
		cur_offset = clampf(snappedf(cur_offset + step_val, 0.01), min_off, max_off)
		offset_touched = true
		queue_redraw()
		accept_event()
		return
	for i in range(_choice_rects.size()):
		if _choice_rects[i].has_point(mb.position):
			selected_adc = i
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("101e24"), Color("3e7e8c"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 14), Vector2(36, 36))
	box(icon_box, Color("17353d"), accent, 8, 2)
	if TEX_CALIB != null:
		draw_texture_rect(TEX_CALIB, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)
	txt(off + Vector2(68, 34), title_text, 19, accent)
	txt(off + Vector2(68, 52), "Setel koreksi Offset satu-titik di kiri DAN pilih konfigurasi ADC / Sampling di kanan!", 12, Color("c4e3ec"))

	# Panel Kiri: Kalibrasi Offset Satu-Titik
	var lp := Rect2(off + Vector2(22, 64), Vector2(352, 322))
	box(lp, Color("142730"), Color("4aa3ba"), 11, 1)
	txt(lp.position + Vector2(14, 24), "1. KALIBRASI OFFSET SENSOR", 13, Color("9ce9ff"))
	txt(lp.position + Vector2(14, 44), ref_label, 12, Color("b9d6e0"))

	# Kotak pembanding Acuan vs Mentah
	var ref_box := Rect2(lp.position + Vector2(14, 56), Vector2(156, 74))
	var raw_box := Rect2(lp.position + Vector2(182, 56), Vector2(156, 74))
	box(ref_box, Color("12332a"), Color("5cd69a"), 9, 1)
	box(raw_box, Color("332318"), Color("e8a34f"), 9, 1)
	txt_center(Rect2(ref_box.position.x, ref_box.position.y + 6, ref_box.size.x, 20), "NILAI ACUAN", 11, Color("9af2c4"))
	txt_center(Rect2(ref_box.position.x, ref_box.position.y + 28, ref_box.size.x, 38), _fmt(ref_val), 22, Color.WHITE)
	txt_center(Rect2(raw_box.position.x, raw_box.position.y + 6, raw_box.size.x, 20), "BACAAN MENTAH", 11, Color("ffd194"))
	txt_center(Rect2(raw_box.position.x, raw_box.position.y + 28, raw_box.size.x, 38), _fmt(raw_val), 22, Color.WHITE)

	# Rumus Kalibrasi tanpa membocorkan hasil penjumlahan otomatis
	var eq_box := Rect2(lp.position + Vector2(14, 144), Vector2(324, 58))
	box(eq_box, Color("0d181e"), Color("345a68"), 8, 1)
	txt_center(Rect2(eq_box.position.x, eq_box.position.y + 6, eq_box.size.x, 22),
		"Rumus Koreksi:  Terkalibrasi = Mentah + Offset", 12, Color("b7d8e3"))
	txt_center(Rect2(eq_box.position.x, eq_box.position.y + 28, eq_box.size.x, 24),
		"Target:  %.1f + (Offset)  =  %.1f %s" % [raw_val, ref_val, unit_str], 14, Color("ffe082"))

	# Kenop Stepper [-] [ Offset ] [+]
	txt_center(Rect2(lp.position.x, lp.position.y + 206, lp.size.x, 20), "ATUR NILAI OFFSET KOREKSI:", 11, Color("9ad9ec"))
	var mr := Rect2(_minus_rect.position + off, _minus_rect.size)
	var pr := Rect2(_plus_rect.position + off, _plus_rect.size)
	var disp_r := Rect2(mr.end.x + 10, mr.position.y, pr.position.x - mr.end.x - 20, 46)
	box(mr, Color("274452"), Color("6bc8e0"), 8, 1)
	box(pr, Color("274452"), Color("6bc8e0"), 8, 1)
	txt_center(mr, "− %.1f" % step_val, 15, Color.WHITE)
	txt_center(pr, "+ %.1f" % step_val, 15, Color.WHITE)
	box(disp_r, Color("0b1418"), accent, 9, 2)
	txt_center(disp_r, _fmt_signed(cur_offset), 20, accent if offset_touched else Color("8aa4b0"))

	txt_center(Rect2(lp.position.x + 10, lp.position.y + 284, lp.size.x - 20, 24),
		"Kurangi (-) bila sensor terlalu tinggi, tambah (+) bila terlalu rendah.", 11, Color("9bbcc7"))

	# Panel Kanan: Sakelar Konversi ADC & Sampling Nyquist
	var rp := Rect2(off + Vector2(388, 64), Vector2(size.x - 410, 322))
	box(rp, Color("142730"), Color("4aa3ba"), 11, 1)
	txt(rp.position + Vector2(14, 24), "2. KONVERSI ADC & LAJU SAMPLING NYQUIST", 13, Color("ffe082"))

	var q_box := Rect2(rp.position + Vector2(12, 34), Vector2(rp.size.x - 24, 50))
	box(q_box, Color("0d181e"), Color("3c6878"), 8, 1)
	wrap_txt(q_box.position + Vector2(10, 18), adc_question, 12, Color("e6f6fa"), q_box.size.x - 20.0)

	for i in range(_choice_rects.size()):
		var cr := Rect2(_choice_rects[i].position + off, _choice_rects[i].size)
		var is_sel: bool = (i == selected_adc)
		box(cr, Color("203f4d") if is_sel else Color("172c36"), accent if is_sel else Color("3b6475"), 8, 2 if is_sel else 1)
		draw_circle(cr.position + Vector2(18, cr.size.y * 0.5), 6.0, accent if is_sel else Color("324f5c"))
		wrap_txt(cr.position + Vector2(34, 19), String(adc_choices[i]), 13, Color.WHITE if is_sel else Color("d2e9f0"), cr.size.x - 44.0)

	txt(off + Vector2(24, size.y - 72), "Pastikan Offset Kalibrasi dan parameter ADC/Sampling sudah disetel sebelum menyimpan.", 12, Color("9cd6e6"))

	draw_feedback_bar()
