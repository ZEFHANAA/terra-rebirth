class_name SourceSqlConsolePuzzle
extends VisualPuzzle
## Puzzle 1 The Source (Pilar Basis Data): Konsol Penyusun Query SQL 3-Blok Visual.
## Pemain memeriksa pratinjau tabel di kiri, memilih 1 blok klausa pada tiap tahap
## (1, 2, dan 3) di kanan, lalu memverifikasi query lengkap pada baris terminal.

const TEX_SQL := preload("res://assets/ui/source/icon_sql.png")

var title_text: String = "Pilar Basis Data · Konsol SQL"
var goal_text: String = ""
var table_name: String = "sumber_air"
var headers: Array = []
var rows: Array = []

var s_labels: Array[String] = ["1. TAHAP 1", "2. TAHAP 2", "3. TAHAP 3"]
var s_opts: Array = [[], [], []]
var ans_idx: Array[int] = [0, 0, 0]
var explain_text: String = ""

var picks: Array[int] = [-1, -1, -1]
var _opt_rects: Array = [[], [], []]

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Query", _reset_sql, false)
	_b_check = make_button("Jalankan Query!", _check_sql, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Pilar Basis Data · Konsol SQL"))
	goal_text = String(data.get("goal", ""))
	table_name = String(data.get("table_name", "sumber_air"))
	headers = data.get("headers", [])
	rows = data.get("rows", [])
	s_labels = [
		String(data.get("s1_label", "1. KLAUSA UTAMA")),
		String(data.get("s2_label", "2. SUMBER & KELOMPOK")),
		String(data.get("s3_label", "3. SARING / URUT")),
	]
	s_opts = [
		data.get("s1_opts", []),
		data.get("s2_opts", []),
		data.get("s3_opts", []),
	]
	ans_idx = [
		int(data.get("ans_1", 0)),
		int(data.get("ans_2", 0)),
		int(data.get("ans_3", 0)),
	]
	explain_text = String(data.get("explain", ""))
	picks = [-1, -1, -1]
	done = false
	_layout()
	queue_redraw()


func _reset_sql() -> void:
	if done:
		return
	picks = [-1, -1, -1]
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 388, size.y - 102)
	_b_reset.size = Vector2(146, 40)
	_b_check.position = Vector2(size.x - 230, size.y - 102)
	_b_check.size = Vector2(208, 40)

	_opt_rects = [[], [], []]
	var rx: float = 328.0
	var rw: float = maxf(360.0, size.x - rx - 22.0)
	var gap: float = 10.0
	var inner_w: float = rw - 24.0
	var card_w: float = (inner_w - gap * 2.0) / 3.0
	for stage in range(3):
		var band_y: float = 72.0 + float(stage) * 90.0
		var opts_arr: Array = s_opts[stage]
		var rects_stage: Array[Rect2] = []
		for j in range(opts_arr.size()):
			var cx: float = rx + 12.0 + float(j) * (card_w + gap)
			rects_stage.append(Rect2(cx, band_y + 24.0, card_w, 54.0))
		_opt_rects[stage] = rects_stage


func _check_sql() -> void:
	if done:
		return
	for stage in range(3):
		if picks[stage] < 0:
			flash("Pilih satu blok klausa pada Tahap %d terlebih dahulu!" % (stage + 1), false, 2.2)
			return
	var ok1: bool = (picks[0] == ans_idx[0])
	var ok2: bool = (picks[1] == ans_idx[1])
	var ok3: bool = (picks[2] == ans_idx[2])
	if ok1 and ok2 and ok3:
		win("Query SQL Valid! " + explain_text)
	else:
		var bad_parts: Array[String] = []
		if not ok1:
			bad_parts.append("Tahap 1")
		if not ok2:
			bad_parts.append("Tahap 2")
		if not ok3:
			bad_parts.append("Tahap 3")
		fail("Klausa pada %s belum tepat. Periksa kembali aturan SQL & tabel contoh di kiri!" % ", ".join(bad_parts))


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	for stage in range(3):
		var rects_stage: Array = _opt_rects[stage]
		for j in range(rects_stage.size()):
			if (rects_stage[j] as Rect2).has_point(mb.position):
				picks[stage] = j
				queue_redraw()
				accept_event()
				return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("130f1e"), Color("6c4fa3"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 13), Vector2(38, 38))
	box(icon_box, Color("221936"), accent, 8, 2)
	if TEX_SQL != null:
		draw_texture_rect(TEX_SQL, Rect2(icon_box.position + Vector2(5, 5), Vector2(28, 28)), false)
	txt(off + Vector2(70, 32), title_text, 18, accent)
	txt(off + Vector2(70, 50), goal_text, 12, Color("dfd5f5"))

	# Panel Kiri: Pratinjau Tabel Data
	var lp := Rect2(off + Vector2(22, 64), Vector2(294, 280))
	box(lp, Color("1a1429"), Color("563f82"), 11, 1)
	txt(lp.position + Vector2(12, 22), "CONTOH DATA · " + table_name, 12, Color("66dff8"))

	var col_cnt: int = maxi(1, headers.size())
	var tbl_x: float = lp.position.x + 10.0
	var tbl_w: float = lp.size.x - 20.0
	var cw: float = tbl_w / float(col_cnt)

	var head_r := Rect2(tbl_x, lp.position.y + 32.0, tbl_w, 32.0)
	box(head_r, Color("2b2045"), Color("7b5cb8"), 6, 1)
	for c in range(headers.size()):
		var hr := Rect2(tbl_x + float(c) * cw + 2.0, head_r.position.y, cw - 4.0, head_r.size.y)
		txt_center(hr, String(headers[c]), 12, Color("ffe082"))

	for r in range(mini(4, rows.size())):
		var rr := Rect2(tbl_x, lp.position.y + 70.0 + float(r) * 48.0, tbl_w, 42.0)
		var rfill := Color("151022") if (r % 2 == 0) else Color("1e1730")
		box(rr, rfill, Color("3c2c5c"), 6, 1)
		var row_arr: Array = rows[r]
		for c in range(mini(col_cnt, row_arr.size())):
			var val_s: String = String(row_arr[c])
			var cr := Rect2(tbl_x + float(c) * cw + 2.0, rr.position.y, cw - 4.0, rr.size.y)
			var vcol := Color("ff9e9e") if (val_s == "NULL" or val_s == "(tidak ada)" or val_s.begins_with("-")) else Color("ece6fa")
			txt_center(cr, val_s, 12, vcol)

	# Panel Kanan: 3 Tahap Blok Klausa SQL
	var rp := Rect2(off + Vector2(328, 64), Vector2(size.x - 350, 280))
	box(rp, Color("1a1429"), Color("563f82"), 11, 1)

	var stage_colors: Array[Color] = [Color("66dff8"), Color("d4a8ff"), Color("ffe082")]
	for stage in range(3):
		var by: float = 72.0 + float(stage) * 90.0
		txt(off + Vector2(342, by + 17.0), s_labels[stage], 12, stage_colors[stage])
		var rects_stage: Array = _opt_rects[stage]
		var opts_arr: Array = s_opts[stage]
		for j in range(rects_stage.size()):
			var r0: Rect2 = rects_stage[j]
			var cr := Rect2(r0.position + off, r0.size)
			var is_sel: bool = (picks[stage] == j)
			var bg := Color("342454") if is_sel else Color("211934")
			var bd := stage_colors[stage] if is_sel else Color("49376e")
			box(cr, bg, bd, 8, 2 if is_sel else 1)
			draw_circle(cr.position + Vector2(14, 16), 5.0, stage_colors[stage] if is_sel else Color("463763"))
			wrap_txt(cr.position + Vector2(25, 19), String(opts_arr[j]), 12, Color.WHITE if is_sel else Color("d7cef0"), cr.size.x - 31.0)

	# Baris Pratinjau Terminal SQL Langsung
	var term_r := Rect2(off + Vector2(22, 352), Vector2(size.x - 44, 38))
	box(term_r, Color("0b0812"), Color("594187"), 8, 1)
	var p1: String = String(s_opts[0][picks[0]]) if picks[0] >= 0 else "[ 1: ... ]"
	var p2: String = String(s_opts[1][picks[1]]) if picks[1] >= 0 else "[ 2: ... ]"
	var p3: String = String(s_opts[2][picks[2]]) if picks[2] >= 0 else "[ 3: ... ]"
	var preview: String = "SQL >   %s   %s   %s ;" % [p1, p2, p3]
	txt(term_r.position + Vector2(14, 24), preview, 13, Color("9ef0c8") if (picks[0] >= 0 and picks[1] >= 0 and picks[2] >= 0) else Color("b8abd9"))

	txt(off + Vector2(24, size.y - 76), "Klik 1 blok klausa pada setiap baris tahap di kanan, lalu tekan Jalankan Query.", 12, Color("b8abd9"))
	draw_feedback_bar()
