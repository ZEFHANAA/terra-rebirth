class_name SourceOsCorePuzzle
extends VisualPuzzle
## Puzzle 2 The Source (Inti Sistem Operasi): Konsol Diagnostik Proses & Kernel OS.
## Pemain memasangkan 1 Proses / Objek Memori yang bermasalah di kiri dengan
## 1 Tindakan Kernel OS yang tepat di kanan.

const TEX_OS := preload("res://assets/ui/source/icon_os.png")

var title_text: String = "Inti Sistem · Konsol Kernel OS"
var goal_text: String = ""
var left_title: String = "1. PILIH PROSES SASARAN"
var right_title: String = "2. TINDAKAN KERNEL OS"
var targets: Array = []
var commands: Array = []
var ans_target: int = 0
var ans_cmd: int = 0
var explain_text: String = ""

var pick_target: int = -1
var pick_cmd: int = -1

var _target_rects: Array[Rect2] = []
var _cmd_rects: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Pilihan", _reset_os, false)
	_b_check = make_button("Eksekusi Kernel!", _check_os, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Inti Sistem · Konsol Kernel OS"))
	goal_text = String(data.get("goal", ""))
	left_title = String(data.get("left_title", "1. PILIH PROSES SASARAN"))
	right_title = String(data.get("right_title", "2. TINDAKAN KERNEL OS"))
	targets = data.get("targets", [])
	commands = data.get("commands", [])
	ans_target = int(data.get("ans_target", 0))
	ans_cmd = int(data.get("ans_cmd", 0))
	explain_text = String(data.get("explain", ""))
	pick_target = -1
	pick_cmd = -1
	done = false
	_layout()
	queue_redraw()


func _reset_os() -> void:
	if done:
		return
	pick_target = -1
	pick_cmd = -1
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 392, size.y - 102)
	_b_reset.size = Vector2(148, 40)
	_b_check.position = Vector2(size.x - 232, size.y - 102)
	_b_check.size = Vector2(210, 40)

	_target_rects.clear()
	_cmd_rects.clear()

	var bridge_w: float = 68.0
	var col_w: float = maxf(260.0, (size.x - 44.0 - bridge_w) * 0.5)
	var lx: float = 22.0
	var rx: float = lx + col_w + bridge_w

	for i in range(targets.size()):
		_target_rects.append(Rect2(lx + 14.0, 108.0 + float(i) * 90.0, col_w - 28.0, 78.0))
	for j in range(commands.size()):
		_cmd_rects.append(Rect2(rx + 14.0, 108.0 + float(j) * 90.0, col_w - 28.0, 78.0))


func _check_os() -> void:
	if done:
		return
	if pick_target < 0:
		flash("Pilih salah satu Proses / Objek di panel kiri terlebih dahulu!", false, 2.2)
		return
	if pick_cmd < 0:
		flash("Pilih salah satu Tindakan Kernel OS di panel kanan terlebih dahulu!", false, 2.2)
		return
	var t_ok: bool = (pick_target == ans_target)
	var c_ok: bool = (pick_cmd == ans_cmd)
	if t_ok and c_ok:
		win("Eksekusi Kernel Berhasil! " + explain_text)
	elif not t_ok and c_ok:
		fail("Tindakan Kernel sudah tepat, tetapi objek/proses sasaran yang dipilih di kiri belum benar!")
	elif t_ok and not c_ok:
		fail("Objek sasaran di kiri sudah tepat, tetapi tindakan Kernel OS di kanan belum menyelesaikan masalah!")
	else:
		fail("Baik objek sasaran maupun tindakan Kernel belum tepat. Periksa status proses/memori kembali!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	for i in range(_target_rects.size()):
		if _target_rects[i].has_point(mb.position):
			pick_target = i
			queue_redraw()
			accept_event()
			return
	for j in range(_cmd_rects.size()):
		if _cmd_rects[j].has_point(mb.position):
			pick_cmd = j
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("130f1e"), Color("6c4fa3"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 13), Vector2(38, 38))
	box(icon_box, Color("221936"), accent, 8, 2)
	if TEX_OS != null:
		draw_texture_rect(TEX_OS, Rect2(icon_box.position + Vector2(5, 5), Vector2(28, 28)), false)
	txt(off + Vector2(70, 32), title_text, 18, accent)
	txt(off + Vector2(70, 50), goal_text, 12, Color("dfd5f5"))

	var bridge_w: float = 68.0
	var col_w: float = maxf(260.0, (size.x - 44.0 - bridge_w) * 0.5)
	var lp := Rect2(off + Vector2(22, 66), Vector2(col_w, 322))
	var rp := Rect2(off + Vector2(22.0 + col_w + bridge_w, 66), Vector2(col_w, 322))
	box(lp, Color("1a1429"), Color("563f82"), 11, 1)
	box(rp, Color("1a1429"), Color("563f82"), 11, 1)

	txt(lp.position + Vector2(16, 26), left_title.to_upper(), 13, Color("66dff8"))
	txt(rp.position + Vector2(16, 26), right_title.to_upper(), 13, Color("ffe082"))

	# Kartu Kiri: Proses / Objek Memori
	for i in range(_target_rects.size()):
		var tr := Rect2(_target_rects[i].position + off, _target_rects[i].size)
		var is_sel: bool = (i == pick_target)
		var td: Dictionary = targets[i]
		box(tr, Color("2e204a") if is_sel else Color("211934"), Color("66dff8") if is_sel else Color("49376e"), 9, 2 if is_sel else 1)

		var badge_r := Rect2(tr.position + Vector2(12, 14), Vector2(32, 50))
		box(badge_r, Color("1c3545") if is_sel else Color("171126"), Color("66dff8") if is_sel else Color("3f305e"), 7, 1)
		txt_center(badge_r, "#%d" % (i + 1), 14, Color("66dff8") if is_sel else Color("9e90bf"))

		txt(tr.position + Vector2(56, 30), String(td.get("name", "")), 16, Color.WHITE if is_sel else Color("ece5fc"))
		wrap_txt(tr.position + Vector2(56, 52), String(td.get("info", "")), 12, Color("9ce9ff") if is_sel else Color("bfb3dc"), tr.size.x - 68.0)

	# Kartu Kanan: Perintah / Mekanisme Kernel
	var letters: Array[String] = ["A", "B", "C"]
	for j in range(_cmd_rects.size()):
		var cr := Rect2(_cmd_rects[j].position + off, _cmd_rects[j].size)
		var is_sel: bool = (j == pick_cmd)
		box(cr, Color("33234f") if is_sel else Color("211934"), Color("ffe082") if is_sel else Color("49376e"), 9, 2 if is_sel else 1)

		var badge_r := Rect2(cr.position + Vector2(12, 14), Vector2(32, 50))
		box(badge_r, Color("3d2f18") if is_sel else Color("171126"), Color("ffe082") if is_sel else Color("3f305e"), 7, 1)
		txt_center(badge_r, letters[j] if j < letters.size() else "•", 15, Color("ffe082") if is_sel else Color("9e90bf"))

		wrap_txt(cr.position + Vector2(56, 28), String(commands[j]), 13, Color.WHITE if is_sel else Color("dfd7f5"), cr.size.x - 68.0)

	# Jalur Penghubung Bus Kernel di Tengah
	var mid_x: float = lp.end.x + bridge_w * 0.5
	if pick_target >= 0 and pick_cmd >= 0 and pick_target < _target_rects.size() and pick_cmd < _cmd_rects.size():
		var p_start := Vector2(_target_rects[pick_target].end.x, _target_rects[pick_target].get_center().y) + off
		var p_end := Vector2(_cmd_rects[pick_cmd].position.x, _cmd_rects[pick_cmd].get_center().y) + off
		var pts := PackedVector2Array([
			p_start,
			Vector2(mid_x, p_start.y),
			Vector2(mid_x, p_end.y),
			p_end,
		])
		draw_polyline(pts, Color(0.72, 0.50, 0.95, 0.35), 7.0, true)
		draw_polyline(pts, accent, 3.0, true)
		draw_circle(p_start, 5.5, Color("66dff8"))
		draw_circle(p_end, 5.5, Color("ffe082"))
	else:
		var cy: float = lp.get_center().y
		var hub_r := Rect2(Vector2(mid_x - 22.0, cy - 22.0), Vector2(44, 44))
		box(hub_r, Color("1d1630"), Color("533d7d"), 10, 1)
		txt_center(hub_r, "->", 18, Color("8f7bb8"))

	txt(off + Vector2(24, size.y - 76), "Pasangkan 1 objek sasaran di kiri dengan 1 tindakan Kernel OS di kanan.", 12, Color("b8abd9"))
	draw_feedback_bar()
