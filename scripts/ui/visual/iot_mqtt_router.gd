class_name IoTMqttRouterPuzzle
extends VisualPuzzle
## Puzzle 4 Danau Citra (Menara Gateway MQTT): Jaringan Nirkabel, Gateway & Topik Broker.
## Pemain merutekan 3 tahap transmisi dari Node Lapangan ke Subscriber Dasbor:
##   1) Link Radio / Gateway (LoRa, Zigbee 802.15.4, WiFi, Modbus->MQTT Gateway)
##   2) Protokol Transport & Pengiriman (MQTT/TCP QoS 1, Retained, CoAP/UDP)
##   3) Sintaks Topik Hierarkis MQTT (/, +, #) atau Alamat Subnet /24!

const TEX_MQTT := preload("res://assets/ui/danau/icon_mqtt.png")

var title_text: String = "Konsol Menara Gateway & Broker MQTT"
var node_spec: String = ""
var col1_title: String = "1. LINK / GATEWAY"
var col2_title: String = "2. TRANSPORT & QOS"
var col3_title: String = "3. TOPIK / SUBNET"
var col1_opts: Array = []
var col2_opts: Array = []
var col3_opts: Array = []
var ans_1: int = 0
var ans_2: int = 0
var ans_3: int = 0

var pick_1: int = -1
var pick_2: int = -1
var pick_3: int = -1

var _r1: Array[Rect2] = []
var _r2: Array[Rect2] = []
var _r3: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Rute", _reset_route, false)
	_b_check = make_button("Hubungkan Transmisi!", _check_route, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Konsol Menara Gateway & Broker MQTT"))
	node_spec = String(data.get("node_spec", ""))
	col1_title = String(data.get("col1_title", "1. LINK / GATEWAY"))
	col2_title = String(data.get("col2_title", "2. TRANSPORT & QOS"))
	col3_title = String(data.get("col3_title", "3. TOPIK / SUBNET"))
	col1_opts = data.get("col1_opts", [])
	col2_opts = data.get("col2_opts", [])
	col3_opts = data.get("col3_opts", [])
	ans_1 = int(data.get("ans_1", 0))
	ans_2 = int(data.get("ans_2", 0))
	ans_3 = int(data.get("ans_3", 0))
	pick_1 = -1
	pick_2 = -1
	pick_3 = -1
	done = false
	_layout()
	queue_redraw()


func _reset_route() -> void:
	if done:
		return
	pick_1 = -1
	pick_2 = -1
	pick_3 = -1
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 406, size.y - 100)
	_b_reset.size = Vector2(146, 42)
	_b_check.position = Vector2(size.x - 248, size.y - 100)
	_b_check.size = Vector2(224, 42)

	_r1.clear()
	_r2.clear()
	_r3.clear()

	var gap: float = 12.0
	var cw: float = (size.x - 44.0 - gap * 2.0) / 3.0
	var top_y: float = 196.0
	for i in range(3):
		var ry: float = top_y + float(i) * 62.0
		_r1.append(Rect2(22.0, ry, cw, 54.0))
		_r2.append(Rect2(22.0 + cw + gap, ry, cw, 54.0))
		_r3.append(Rect2(22.0 + (cw + gap) * 2.0, ry, cw, 54.0))


func _check_route() -> void:
	if done:
		return
	if pick_1 < 0 or pick_2 < 0 or pick_3 < 0:
		flash("Lengkapi pilihan pada ke-3 tahap routing menara sinyal terlebih dahulu!", false, 2.2)
		return
	if pick_1 == ans_1 and pick_2 == ans_2 and pick_3 == ans_3:
		win("Tautan Broker Aktif! Paket telemetri mengalir lancar sampai ke subscriber dasbor.")
		return
	var bad_parts: Array[String] = []
	if pick_1 != ans_1:
		bad_parts.append("Tahap 1")
	if pick_2 != ans_2:
		bad_parts.append("Tahap 2")
	if pick_3 != ans_3:
		bad_parts.append("Tahap 3")
	fail("Rute sinyal terputus pada %s. Cek kembali jangkauan radio, transport TCP/UDP, dan sintaks `/` topik MQTT!" % ", ".join(bad_parts))


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	for i in range(_r1.size()):
		if i < col1_opts.size() and _r1[i].has_point(mb.position):
			pick_1 = i
			queue_redraw()
			accept_event()
			return
	for i in range(_r2.size()):
		if i < col2_opts.size() and _r2[i].has_point(mb.position):
			pick_2 = i
			queue_redraw()
			accept_event()
			return
	for i in range(_r3.size()):
		if i < col3_opts.size() and _r3[i].has_point(mb.position):
			pick_3 = i
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("101e24"), Color("3e7e8c"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 12), Vector2(36, 36))
	box(icon_box, Color("17353d"), accent, 8, 2)
	if TEX_MQTT != null:
		draw_texture_rect(TEX_MQTT, Rect2(icon_box.position + Vector2(4, 4), Vector2(28, 28)), false)
	txt(off + Vector2(68, 29), title_text, 18, accent)
	txt(off + Vector2(68, 47), node_spec, 12, Color("d2ecf5"))

	# Pita Arsitektur Aliran Sinyal
	var chain_r := Rect2(off + Vector2(22, 58), Vector2(size.x - 44, 104))
	box(chain_r, Color("0c171c"), Color("356373"), 10, 1)

	var stages := [
		{"lbl": "NODE SENSOR", "sub": "Publisher Lapangan", "on": true},
		{"lbl": "LINK / GATEWAY", "sub": "Terpilih" if pick_1 >= 0 else "Belum dipilih", "on": pick_1 >= 0},
		{"lbl": "BROKER / TRANSPORT", "sub": "Terpilih" if pick_2 >= 0 else "Belum dipilih", "on": pick_2 >= 0},
		{"lbl": "TOPIK / SUBSCRIBER", "sub": "Terpilih" if pick_3 >= 0 else "Belum dipilih", "on": pick_3 >= 0},
	]
	var sw: float = (chain_r.size.x - 84.0) / 4.0
	for s in range(4):
		var sr := Rect2(chain_r.position.x + 14.0 + float(s) * (sw + 18.0), chain_r.position.y + 20.0, sw, 64.0)
		var st := stages[s] as Dictionary
		var on: bool = bool(st["on"])
		box(sr, Color("173642") if on else Color("121f26"), Color("58d5f2") if on else Color("344d59"), 8, 2 if on else 1)
		txt_center(Rect2(sr.position.x, sr.position.y + 10, sr.size.x, 20), String(st["lbl"]), 11, Color("9ce9ff") if on else Color("7894a1"))
		txt_center(Rect2(sr.position.x, sr.position.y + 32, sr.size.x, 20), String(st["sub"]), 12, Color.WHITE if on else Color("68818c"))
		if s < 3:
			var next_on: bool = bool((stages[s + 1] as Dictionary)["on"])
			var a_y: float = sr.get_center().y
			draw_line(Vector2(sr.end.x + 2, a_y), Vector2(sr.end.x + 16, a_y), Color("58d5f2") if next_on else Color("374f59"), 3.0)

	var gap: float = 12.0
	var cw: float = (size.x - 44.0 - gap * 2.0) / 3.0
	txt(off + Vector2(26, 186), col1_title, 12, Color("8ce8ff"))
	txt(off + Vector2(26 + cw + gap, 186), col2_title, 12, Color("ffd97d"))
	txt(off + Vector2(26 + (cw + gap) * 2.0, 186), col3_title, 12, Color("9ef0b4"))

	_draw_patch_col(_r1, col1_opts, pick_1, off, Color("4fb8d6"))
	_draw_patch_col(_r2, col2_opts, pick_2, off, Color("e8b84a"))
	_draw_patch_col(_r3, col3_opts, pick_3, off, Color("5cd68d"))

	txt(off + Vector2(22, size.y - 72), "Ingat: Topik MQTT peka huruf besar-kecil dan selalu memakai garis miring (/) antar tingkat.", 12, Color("9cd6e6"))

	draw_feedback_bar()


func _draw_patch_col(rects: Array[Rect2], opts: Array, picked: int, off: Vector2, hi: Color) -> void:
	for i in range(rects.size()):
		if i >= opts.size():
			break
		var r := Rect2(rects[i].position + off, rects[i].size)
		var sel: bool = (i == picked)
		box(r, Color("1f3b47") if sel else Color("152830"), hi if sel else Color("385c6b"), 8, 2 if sel else 1)
		draw_circle(r.position + Vector2(14, r.size.y * 0.5), 5.0, hi if sel else Color("324d59"))
		var s: String = String(opts[i])
		var y_off: float = 15.0 if s.length() > 30 else 22.0
		wrap_txt(r.position + Vector2(26, y_off), s, 12, Color.WHITE if sel else Color("cde4ec"), r.size.x - 34.0)
