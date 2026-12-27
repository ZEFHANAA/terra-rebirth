class_name IoTDashboardTelemetryPuzzle
extends VisualPuzzle
## Puzzle 5 Danau Citra (Pos Dasbor Telemetri — Tantangan Akhir):
## Konsol Time-Series Interaktif, Kalkulasi Anggaran Daya/Bandwidth & Keamanan OTA.
## Pemain:
##   1) Mengklik TITIK WAKTU sasaran (lonjakan anomali / batas kritis) langsung di grafik Time-Series!
##   2) Memilih kartu kalkulasi & tindakan rekayasa IoT yang tepat di panel bawah!

const TEX_DASH := preload("res://assets/ui/danau/icon_calib.png")

var title_text: String = "Dasbor Telemetri Time-Series Danau Citra"
var telemetry_spec: String = ""
var y_label: String = "pH"
var y_min: float = 4.0
var y_max: float = 12.0
var points: Array = []          # [{t, v}]
var ans_point: int = 0
var actions: Array = []
var ans_action: int = 0

var picked_point: int = -1
var picked_action: int = -1

var _pt_centers: Array[Vector2] = []
var _act_rects: Array[Rect2] = []
var _b_check: Button


func _ready() -> void:
	_b_check = make_button("Verifikasi Analisis Dasbor!", _check_dash, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Dasbor Telemetri Time-Series"))
	telemetry_spec = String(data.get("telemetry_spec", ""))
	y_label = String(data.get("y_label", "Nilai"))
	y_min = float(data.get("y_min", 0.0))
	y_max = float(data.get("y_max", 100.0))
	points = data.get("points", [])
	ans_point = int(data.get("ans_point", 0))
	actions = data.get("actions", [])
	ans_action = int(data.get("ans_action", 0))
	picked_point = -1
	picked_action = -1
	done = false
	_layout()
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_check.position = Vector2(size.x - 270, size.y - 100)
	_b_check.size = Vector2(246, 42)

	_pt_centers.clear()
	var gx: float = 96.0
	var gw: float = size.x - 134.0
	var gy: float = 82.0
	var gh: float = 124.0
	var span: float = maxf(0.1, y_max - y_min)
	var n: int = points.size()
	for i in range(n):
		var d := points[i] as Dictionary
		var px: float = gx + 36.0 + (float(i) * (gw - 72.0) / float(maxi(1, n - 1)))
		var norm: float = clampf((float(d.get("v", 0.0)) - y_min) / span, 0.0, 1.0)
		var py: float = gy + gh - 26.0 - norm * (gh - 50.0)
		_pt_centers.append(Vector2(px, py))

	_act_rects.clear()
	var gap_x: float = 14.0
	var gap_y: float = 10.0
	var cw: float = (size.x - 44.0 - gap_x) * 0.5
	var ch: float = 64.0
	for j in range(actions.size()):
		var col: int = j % 2
		var row: int = j / 2
		_act_rects.append(Rect2(22.0 + float(col) * (cw + gap_x), 248.0 + float(row) * (ch + gap_y), cw, ch))


func _check_dash() -> void:
	if done:
		return
	if picked_point < 0:
		flash("Klik titik waktu yang menjadi fokus kejadian pada grafik Time-Series di atas terlebih dahulu!", false, 2.2)
		return
	if picked_action < 0:
		flash("Pilih salah satu dari 4 kartu analisis & solusi teknis di bawah grafik terlebih dahulu!", false, 2.2)
		return
	if picked_point == ans_point and picked_action == ans_action:
		var pd := points[picked_point] as Dictionary
		win("Analisis Dasbor Tepat! Titik [%s = %s] teridentifikasi beserta langkah mitigasinya." % [
			String(pd.get("t", "")), str(pd.get("v", ""))
		])
	elif picked_point != ans_point and picked_action == ans_action:
		fail("Langkah solusinya sudah benar, tetapi titik waktu yang kamu tandai pada grafik Time-Series belum tepat!")
	elif picked_point == ans_point and picked_action != ans_action:
		fail("Titik waktu pada grafik sudah tepat, tetapi perhitungan atau tindakan teknis yang dipilih belum benar!")
	else:
		fail("Titik waktu pada grafik maupun tindakan teknis yang dipilih belum tepat. Periksa nilai & waktu pencatatannya!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	for i in range(_pt_centers.size()):
		if _pt_centers[i].distance_to(mb.position) <= 26.0:
			picked_point = i
			queue_redraw()
			accept_event()
			return
	for j in range(_act_rects.size()):
		if _act_rects[j].has_point(mb.position):
			picked_action = j
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("101e24"), Color("3e7e8c"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 12), Vector2(36, 36))
	box(icon_box, Color("17353d"), accent, 8, 2)
	if TEX_DASH != null:
		draw_texture_rect(TEX_DASH, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)
	txt(off + Vector2(68, 29), title_text, 18, accent)
	txt(off + Vector2(68, 47), telemetry_spec, 12, Color("d2ecf5"))

	# Layar Grafik Time-Series Interaktif
	var chart_r := Rect2(off + Vector2(22, 58), Vector2(size.x - 44, 162))
	box(chart_r, Color("0a1419"), Color("3d7385"), 10, 1)
	txt(chart_r.position + Vector2(12, 20), y_label, 12, Color("9ce9ff"))
	txt(chart_r.position + Vector2(12, 42), "%.1f" % y_max, 11, Color("6e92a1"))
	txt(chart_r.position + Vector2(12, 134), "%.1f" % y_min, 11, Color("6e92a1"))

	var plot_r := Rect2(off + Vector2(96, 70), Vector2(size.x - 134, 136))
	box(plot_r, Color("0d1a21"), Color("234452"), 7, 1)
	# Garis bantu horizontal
	for g in range(1, 3):
		var gy_l: float = plot_r.position.y + float(g) * (plot_r.size.y / 3.0)
		draw_line(Vector2(plot_r.position.x + 6, gy_l), Vector2(plot_r.end.x - 6, gy_l), Color(1, 1, 1, 0.06), 1.0)

	if _pt_centers.size() >= 2:
		var poly := PackedVector2Array()
		for p in _pt_centers:
			poly.append(p + off)
		draw_polyline(poly, Color("4fd4f2"), 2.5)

	for i in range(_pt_centers.size()):
		var pt: Vector2 = _pt_centers[i] + off
		var d := points[i] as Dictionary
		var is_sel: bool = (i == picked_point)
		if is_sel:
			draw_circle(pt, 15.0, Color(1.0, 0.85, 0.35, 0.25))
			draw_arc(pt, 14.0, 0.0, TAU, 24, accent, 2.0)
		draw_circle(pt, 7.0, accent if is_sel else Color("5ef0b6"))
		draw_circle(pt, 3.0, Color("0b1418"))
		txt_center(Rect2(pt.x - 36, pt.y - 22, 72, 16), str(d.get("v", "")), 12, accent if is_sel else Color.WHITE)
		txt_center(Rect2(pt.x - 36, plot_r.end.y - 20, 72, 16), String(d.get("t", "")), 11, accent if is_sel else Color("9ec2cf"))

	var status_pt: String = "Belum ada titik grafik dipilih (klik bulatan pada grafik di atas!)"
	if picked_point >= 0 and picked_point < points.size():
		var pd := points[picked_point] as Dictionary
		status_pt = "Titik Waktu Terpilih: [%s] -> Nilai = %s %s" % [String(pd.get("t", "")), str(pd.get("v", "")), y_label]
	txt(off + Vector2(24, 238), "1) " + status_pt + "     ·     2) Pilih Analisis & Tindakan di bawah:", 12, Color("ffe082"))

	for j in range(_act_rects.size()):
		var ar := Rect2(_act_rects[j].position + off, _act_rects[j].size)
		var sel_a: bool = (j == picked_action)
		box(ar, Color("1f3b47") if sel_a else Color("142830"), accent if sel_a else Color("385e6e"), 9, 2 if sel_a else 1)
		draw_circle(ar.position + Vector2(16, ar.size.y * 0.5), 6.0, accent if sel_a else Color("314c57"))
		wrap_txt(ar.position + Vector2(32, 20), String(actions[j]), 13, Color.WHITE if sel_a else Color("d2eaf2"), ar.size.x - 42.0)

	txt(off + Vector2(22, size.y - 72), "Tandai titik waktu kejadian di grafik Time-Series DAN pilih perhitungan/mitigasi yang sesuai.", 12, Color("9cd6e6"))

	draw_feedback_bar()
