class_name SourceNexusGatePuzzle
extends VisualPuzzle
## Puzzle 4 The Source (Gerbang Sintesis Akhir): Diagnostik Pipa 4-Bidang End-to-End.
## Mengintegrasikan IoT, Kriptografi/Jaringan, Sistem Operasi, dan Basis Data SQL:
## pemain menandai 1 simpul tahap yang bermasalah pada pipa aliran data lalu memilih
## 1 modul perbaikan yang memulihkan seluruh sistem Terra.

const TEX_NEXUS := preload("res://assets/ui/source/icon_nexus.png")

var title_text: String = "Gerbang Sintesis · Diagnostik 4-Bidang"
var symptom_text: String = ""
var nodes: Array = []
var fixes: Array = []
var ans_node: int = 0
var ans_fix: int = 0
var explain_text: String = ""

var pick_node: int = -1
var pick_fix: int = -1

var _node_rects: Array[Rect2] = []
var _fix_rects: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Diagnostik", _reset_nexus, false)
	_b_check = make_button("Segel Inti The Source!", _check_nexus, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Gerbang Sintesis · Diagnostik 4-Bidang"))
	symptom_text = String(data.get("symptom", ""))
	nodes = data.get("nodes", [])
	fixes = data.get("fixes", [])
	ans_node = int(data.get("ans_node", 0))
	ans_fix = int(data.get("ans_fix", 0))
	explain_text = String(data.get("explain", ""))
	pick_node = -1
	pick_fix = -1
	done = false
	_layout()
	queue_redraw()


func _reset_nexus() -> void:
	if done:
		return
	pick_node = -1
	pick_fix = -1
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 418, size.y - 102)
	_b_reset.size = Vector2(160, 40)
	_b_check.position = Vector2(size.x - 246, size.y - 102)
	_b_check.size = Vector2(224, 40)

	_node_rects.clear()
	var cnt: int = maxi(1, nodes.size())
	var arrow_gap: float = 24.0
	var total_w: float = maxf(400.0, size.x - 44.0)
	var card_w: float = (total_w - arrow_gap * float(cnt - 1)) / float(cnt)
	for i in range(nodes.size()):
		var nx: float = 22.0 + float(i) * (card_w + arrow_gap)
		_node_rects.append(Rect2(nx, 88.0, card_w, 112.0))

	_fix_rects.clear()
	for j in range(fixes.size()):
		_fix_rects.append(Rect2(22.0, 236.0 + float(j) * 50.0, total_w, 44.0))


func _check_nexus() -> void:
	if done:
		return
	if pick_node < 0:
		flash("Klik salah satu dari 4 Simpul Tahap Sistem yang menjadi sumber masalah terlebih dahulu!", false, 2.2)
		return
	if pick_fix < 0:
		flash("Pilih salah satu Tindakan Perbaikan di bagian bawah terlebih dahulu!", false, 2.2)
		return
	var n_ok: bool = (pick_node == ans_node)
	var f_ok: bool = (pick_fix == ans_fix)
	if n_ok and f_ok:
		win("Sintesis 4-Bidang Sempurna! " + explain_text)
	elif not n_ok and f_ok:
		fail("Tindakan perbaikan sudah tepat, tetapi simpul tahap sistem yang kamu tandai di atas belum sesuai sumber masalah!")
	elif n_ok and not f_ok:
		fail("Titik masalah sudah ditemukan dengan tepat, tetapi tindakan perbaikan yang dipilih belum menyelesaikannya!")
	else:
		fail("Titik simpul masalah maupun tindakan perbaikan belum tepat. Baca status keempat tahap secara teliti!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	for i in range(_node_rects.size()):
		if _node_rects[i].has_point(mb.position):
			pick_node = i
			queue_redraw()
			accept_event()
			return
	for j in range(_fix_rects.size()):
		if _fix_rects[j].has_point(mb.position):
			pick_fix = j
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("130f1e"), Color("6c4fa3"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 13), Vector2(38, 38))
	box(icon_box, Color("221936"), accent, 8, 2)
	if TEX_NEXUS != null:
		draw_texture_rect(TEX_NEXUS, Rect2(icon_box.position + Vector2(5, 5), Vector2(28, 28)), false)
	txt(off + Vector2(70, 32), title_text, 18, accent)
	txt(off + Vector2(70, 50), symptom_text, 12, Color("ffd79e"))

	# Bagian 1: Pipa 4 Simpul End-to-End
	txt(off + Vector2(24, 78), "1. KLIK SIMPUL TAHAP YANG MENJADI SUMBER MASALAH PADA ALIRAN SISTEM:", 12, Color("66dff8"))

	var stage_tints: Array[Color] = [
		Color("4fd0e8"),
		Color("e8b84a"),
		Color("f08c4b"),
		Color("7ad66c"),
	]

	for i in range(_node_rects.size()):
		var nr := Rect2(_node_rects[i].position + off, _node_rects[i].size)
		var is_sel: bool = (i == pick_node)
		var nd: Dictionary = nodes[i]
		var st_col: Color = stage_tints[i % stage_tints.size()]

		var fill_c := Color("361d38") if is_sel else Color("1d162e")
		var border_c := Color("ff6e8a") if is_sel else Color("523d7a")
		box(nr, fill_c, border_c, 10, 2 if is_sel else 1)

		var head_r := Rect2(nr.position + Vector2(8, 8), Vector2(nr.size.x - 16, 25))
		box(head_r, Color("4a2038") if is_sel else Color("281e40"), Color("ff8aa1") if is_sel else st_col.darkened(0.25), 6, 1)
		txt_center(head_r, String(nd.get("stage", "")), 11, Color("ffd4dc") if is_sel else st_col)

		wrap_txt(nr.position + Vector2(12, 52), String(nd.get("status", "")), 12, Color.WHITE if is_sel else Color("e0d8f5"), nr.size.x - 24.0)

		var foot_r := Rect2(nr.position.x + 8, nr.end.y - 24, nr.size.x - 16, 18)
		if is_sel:
			txt_center(foot_r, "[ TITIK MASALAH ]", 11, Color("ff8aa1"))
		else:
			txt_center(foot_r, "Klik untuk tandai", 10, Color("8b7cb0"))

		# Panah aliran antar-simpul
		if i + 1 < _node_rects.size():
			var n_next := Rect2(_node_rects[i + 1].position + off, _node_rects[i + 1].size)
			var ay: float = nr.get_center().y
			var ax1: float = nr.end.x + 3.0
			var ax2: float = n_next.position.x - 4.0
			draw_line(Vector2(ax1, ay), Vector2(ax2, ay), Color("8d72c2"), 2.2, true)
			draw_line(Vector2(ax2 - 5.0, ay - 4.5), Vector2(ax2, ay), Color("8d72c2"), 2.2, true)
			draw_line(Vector2(ax2 - 5.0, ay + 4.5), Vector2(ax2, ay), Color("8d72c2"), 2.2, true)

	# Bagian 2: 3 Kartu Modul Perbaikan
	txt(off + Vector2(24, 226), "2. PILIH MODUL TINDAKAN PERBAIKAN UNTUK MEMULIHKAN SISTEM:", 12, Color("ffe082"))

	var letters: Array[String] = ["A", "B", "C"]
	for j in range(_fix_rects.size()):
		var fr := Rect2(_fix_rects[j].position + off, _fix_rects[j].size)
		var is_sel: bool = (j == pick_fix)
		box(fr, Color("31224d") if is_sel else Color("1d162e"), accent if is_sel else Color("4c3973"), 9, 2 if is_sel else 1)

		var b_r := Rect2(fr.position + Vector2(10, 8), Vector2(28, 28))
		box(b_r, Color("442e68") if is_sel else Color("140f21"), accent if is_sel else Color("463569"), 6, 1)
		txt_center(b_r, letters[j] if j < letters.size() else "•", 13, Color("ffe082") if is_sel else Color("9e90bf"))

		txt(fr.position + Vector2(48, 27), String(fixes[j]), 13, Color.WHITE if is_sel else Color("ddd4f2"))

	txt(off + Vector2(24, size.y - 76), "Tandai 1 simpul sumber masalah di atas DAN pilih 1 tindakan perbaikan di bawah.", 12, Color("b8abd9"))
	draw_feedback_bar()
