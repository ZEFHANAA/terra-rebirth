class_name DBDataRescuePuzzle
extends VisualPuzzle
## Puzzle Catatan Lapangan (Hutan Pengetahuan) — Cek 2 Kotak Data yang Salah.
## Desain ramah pemula: tabel kecil 4 baris x 3 kolom dengan ukuran huruf besar,
## bahasa sehari-hari (tanpa simbol matematika), cukup ketuk 2 kotak yang salah.

const TEX_ALERT := preload("res://assets/ui/hutan/scan_alert.png")
const TEX_OK := preload("res://assets/ui/hutan/scan_ok.png")
const TEX_TBL := preload("res://assets/ui/hutan/icon_table.png")

var title_text := "Cek Data Rusak"
var prompt_text := ""
var rules: Array = []
var cols: Array = []
var rows: Array = []
var expected_bad: Dictionary = {} # "r,c" -> tag
var marked: Dictionary = {}       # "r,c" -> true
var _verdict: Dictionary = {}     # "r,c" -> bool

var _hover_cell := ""
var _scan_y := -1.0
var _cell_rects: Dictionary = {}
var _table_rect := Rect2()

var _b_clear: Button
var _b_scan: Button


func _ready() -> void:
	_b_clear = make_button("Ulangi Pilihan", _clear_marks)
	_b_scan = make_button("Perbaiki Tabel", _run_scan, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Cek Data Rusak"))
	prompt_text = String(data.get("prompt", "Klik 2 kotak data yang SALAH pada tabel di bawah!"))
	rules = data.get("rules", [])
	cols = data.get("cols", [])
	rows = data.get("rows", [])
	expected_bad.clear()
	for b in data.get("bad_cells", []):
		var bd := b as Dictionary
		var k := "%d,%d" % [int(bd.get("r", 0)), int(bd.get("c", 0))]
		expected_bad[k] = String(bd.get("tag", "Data Salah"))
	marked.clear()
	_verdict.clear()
	_hover_cell = ""
	_scan_y = -1.0
	done = false
	_layout()
	queue_redraw()


func _tick(delta: float) -> bool:
	if _scan_y >= 0.0:
		_scan_y += delta * 460.0
		if _scan_y > _table_rect.end.y + 20.0:
			_scan_y = -1.0
		return true
	return false


func _layout() -> void:
	if _b_scan == null:
		return
	_b_clear.position = Vector2(size.x - 394, size.y - 96)
	_b_clear.size = Vector2(166, 44)
	_b_scan.position = Vector2(size.x - 216, size.y - 96)
	_b_scan.size = Vector2(192, 44)

	_cell_rects.clear()
	var n_cols := cols.size()
	var n_rows := rows.size()
	if n_cols == 0 or n_rows == 0:
		return

	var left := 26.0
	var top := 130.0
	var total_w := size.x - 52.0
	var total_h := minf(252.0, size.y - 242.0)
	_table_rect = Rect2(left, top, total_w, total_h)

	var head_h := 40.0
	var pad := 10.0
	var cw := (total_w - pad * 2.0 - 10.0 * float(n_cols - 1)) / float(n_cols)
	var rh := (total_h - head_h - pad * 2.0 - 8.0 * float(n_rows - 1)) / float(n_rows)
	for ri in range(n_rows):
		for ci in range(n_cols):
			var cx := left + pad + float(ci) * (cw + 10.0)
			var cy := top + head_h + pad + float(ri) * (rh + 8.0)
			_cell_rects["%d,%d" % [ri, ci]] = Rect2(cx, cy, cw, rh)


func _clear_marks() -> void:
	if done:
		return
	marked.clear()
	_verdict.clear()
	queue_redraw()


func _cell_at(p: Vector2) -> String:
	for k in _cell_rects.keys():
		var r: Rect2 = _cell_rects[k]
		if r.has_point(p):
			return String(k)
	return ""


func _toggle_cell(k: String) -> void:
	_verdict.clear()
	if marked.has(k):
		marked.erase(k)
	else:
		var limit := maxi(1, expected_bad.size())
		if marked.size() >= limit:
			flash("Cukup pilih %d kotak saja. Klik kotak merah untuk mengganti pilihan." % limit, false, 2.0)
			return
		marked[k] = true
	queue_redraw()


func _run_scan() -> void:
	if done:
		return
	var need := expected_bad.size()
	if marked.size() < need:
		# Jangan kurangi nyawa bila belum selesai memilih
		flash("Pilih %d kotak data yang salah terlebih dahulu (%d/%d dipilih)!" % [need, marked.size(), need], false, 2.2)
		return
	_scan_y = _table_rect.position.y
	_verdict.clear()
	var correct := 0
	for k in marked.keys():
		var ok_cell := expected_bad.has(k)
		_verdict[k] = ok_cell
		if ok_cell:
			correct += 1
	if correct == need and marked.size() == need:
		win("Hebat! Kedua data yang salah sudah diperbaiki dan tabel tersimpan rapi.")
	else:
		fail("Masih ada pilihan yang kurang tepat (warna kuning = data itu sebenarnya benar). Cek lagi 2 aturan di atas!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			var k := _cell_at(mb.position)
			if k != "":
				_toggle_cell(k)
				accept_event()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var c := _cell_at(mm.position)
		if c != _hover_cell:
			_hover_cell = c
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("162619"), Color("4c7440"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	draw_texture_rect(TEX_TBL, Rect2(24, 15, 38, 38), false)
	txt(Vector2(72, 36), title_text, 22, accent)
	txt(Vector2(72, 59), prompt_text, 15, Color("eef6e8"))

	var need := expected_bad.size()
	var badge_r := Rect2(size.x - 210, 16, 184, 38)
	var ready_sel := marked.size() == need
	box(badge_r, Color("3c241e") if not ready_sel else Color("244526"), Color("e8836b") if not ready_sel else accent, 10, 2)
	txt_center(badge_r, "Dipilih: %d / %d" % [marked.size(), need], 16, Color.WHITE)

	# Dua kartu aturan dengan bahasa sederhana
	var n_rules := rules.size()
	if n_rules > 0:
		var rw := (size.x - 52.0 - 12.0 * float(n_rules - 1)) / float(n_rules)
		for i in range(n_rules):
			var rr := Rect2(26.0 + float(i) * (rw + 12.0), 74.0, rw, 42.0)
			box(rr, Color("213927"), Color("72ad5d"), 9, 2)
			txt_center(rr, String(rules[i]), 14, Color("f3faec"))

	# Tabel besar 4x3
	if cols.size() > 0 and _table_rect.size.x > 0:
		box(Rect2(_table_rect.position + Vector2(3, 4), _table_rect.size), Color(0, 0, 0, 0.28), Color(0, 0, 0, 0), 12, 0)
		box(_table_rect, Color("ece2c6"), Color("6b5335"), 12, 3)
		var head_r := Rect2(_table_rect.position, Vector2(_table_rect.size.x, 40))
		box(head_r, Color("2b4a28"), Color("6b5335"), 10, 2)

		var pad := 10.0
		var cw := (_table_rect.size.x - pad * 2.0 - 10.0 * float(cols.size() - 1)) / float(cols.size())
		for ci in range(cols.size()):
			var hr := Rect2(_table_rect.position.x + pad + float(ci) * (cw + 10.0), _table_rect.position.y + 4, cw, 32)
			txt_center(hr, String(cols[ci]), 16, Color.WHITE)

		for ri in range(rows.size()):
			var row_arr := rows[ri] as Array
			for ci in range(cols.size()):
				var k := "%d,%d" % [ri, ci]
				var cr: Rect2 = _cell_rects[k]
				var val := String(row_arr[ci]) if ci < row_arr.size() else ""
				var is_marked := marked.has(k)
				var is_hover := _hover_cell == k

				var fill_c := Color("f8f2df") if ri % 2 == 0 else Color("efe5ca")
				var bord_c := Color(0.45, 0.36, 0.24, 0.32)
				var bw := 1

				if done and expected_bad.has(k):
					fill_c = Color("f8cfc6")
					bord_c = Color("c84b38")
					bw = 3
				elif done:
					fill_c = Color("dcf0cf")
					bord_c = Color("4f9d3e")
					bw = 2
				elif is_marked:
					if _verdict.has(k) and not bool(_verdict[k]):
						fill_c = Color("fae3a4")
						bord_c = Color("cc841d")
					else:
						fill_c = Color("fbd0c6")
						bord_c = Color("d64533")
					bw = 3
				elif is_hover:
					fill_c = Color("fffaf0")
					bord_c = accent
					bw = 3

				box(cr, fill_c, bord_c, 8, bw)

				if is_marked or (done and expected_bad.has(k)):
					draw_texture_rect(TEX_ALERT, Rect2(cr.position + Vector2(10, (cr.size.y - 28) * 0.5), Vector2(28, 28)), false)
					var show_txt := String(expected_bad[k]) if done and expected_bad.has(k) else (val + "   [SALAH]")
					txt_center(cr, show_txt, 16, Color("6b160d"))
				else:
					if done and ci == 0:
						draw_texture_rect(TEX_OK, Rect2(cr.position + Vector2(10, (cr.size.y - 24) * 0.5), Vector2(24, 24)), false)
					txt_center(cr, val, 16, Color("2c1f11"))

		if _scan_y >= _table_rect.position.y and _scan_y <= _table_rect.end.y:
			draw_rect(Rect2(_table_rect.position.x + 4, _scan_y - 6, _table_rect.size.x - 8, 12), Color(0.45, 0.96, 0.58, 0.35), true)
			draw_line(Vector2(_table_rect.position.x + 4, _scan_y), Vector2(_table_rect.end.x - 4, _scan_y), Color("7dff9e"), 3.0)

	var ly := size.y - 80.0
	txt(Vector2(26, ly + 10), "Klik kotak yang salah untuk menandai. Klik sekali lagi bila ingin membatalkan.", 14, Color(0.86, 0.93, 0.84))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()
