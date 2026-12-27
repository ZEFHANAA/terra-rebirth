class_name DBKeyStampPuzzle
extends VisualPuzzle
## Puzzle Papan Data (Hutan Pengetahuan) — Pilih 1 Kolom Kunci Utama (Primary Key).
## Desain ramah pemula: cukup KLIK 1 kolom pada tabel yang seluruh isinya UNIK
## (tidak ada data kembar dan tidak ada yang kosong), lalu tekan "Pasang Kunci".

const TEX_PK := preload("res://assets/ui/hutan/seal_pk.png")
const TEX_TBL := preload("res://assets/ui/hutan/icon_table.png")

var title_text := "Pilih Kunci Utama"
var prompt_text := ""
var table_name := "sumber_air"
var cols: Array = []
var rows: Array = []
var expected_pk := ""

var selected_col := ""
var _hover_col := -1
var _bad_highlight_col := -1
var _col_rects: Array[Rect2] = []

var _b_check: Button


func _ready() -> void:
	_b_check = make_button("Pasang Kunci Utama", _check_answer, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Pilih Kunci Utama Tabel"))
	prompt_text = String(data.get("prompt", "Klik 1 kolom yang isinya SELALU UNIK (tidak ada yang kembar) untuk dijadikan Kunci Utama!"))
	table_name = String(data.get("table_name", "tabel"))
	cols = data.get("cols", [])
	rows = data.get("rows", [])
	expected_pk = String(data.get("pk", ""))
	selected_col = ""
	_hover_col = -1
	_bad_highlight_col = -1
	done = false
	_layout()
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_check.position = Vector2(size.x - 246, size.y - 96)
	_b_check.size = Vector2(222, 44)

	_col_rects.clear()
	var n := cols.size()
	if n == 0:
		return
	var left := 26.0
	var total_w := size.x - 52.0
	var top := 92.0
	var h := minf(296.0, size.y - 204.0)
	var gap := 12.0
	var cw := (total_w - gap * float(n - 1)) / float(n)
	for i in range(n):
		_col_rects.append(Rect2(left + float(i) * (cw + gap), top, cw, h))


func _col_at(p: Vector2) -> int:
	for i in range(_col_rects.size()):
		if _col_rects[i].has_point(p):
			return i
	return -1


func _duplicates_in_col(ci: int) -> Dictionary:
	var counts: Dictionary = {}
	for r in rows:
		var arr := r as Array
		if ci < arr.size():
			var v := String(arr[ci])
			counts[v] = int(counts.get(v, 0)) + 1
	var dups: Dictionary = {}
	for k in counts.keys():
		if int(counts[k]) > 1 or String(k).to_lower().contains("kosong"):
			dups[k] = true
	return dups


func _check_answer() -> void:
	if done:
		return
	if selected_col == "":
		# Jangan kurangi nyawa bila pemain belum memilih kolom sama sekali
		flash("Klik salah satu kolom pada tabel di atas terlebih dahulu!", false, 2.2)
		return
	if selected_col == expected_pk:
		_bad_highlight_col = -1
		win("Tepat sekali! Kolom '%s' selalu unik di setiap baris." % selected_col)
		return
	var ci := cols.find(selected_col)
	_bad_highlight_col = ci
	var dups := _duplicates_in_col(ci) if ci >= 0 else {}
	if not dups.is_empty():
		var sample_dup := String(dups.keys()[0])
		fail("Kolom '%s' punya data kembar/kosong ('%s'). Cari kolom yang semua barisnya berbeda!" % [selected_col, sample_dup])
	else:
		fail("Kolom '%s' belum tepat dijadikan Kunci Utama. Pilih kolom kode/ID yang unik!" % selected_col)


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			var ci := _col_at(mb.position)
			if ci >= 0:
				selected_col = String(cols[ci])
				_bad_highlight_col = -1
				queue_redraw()
				accept_event()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var c := _col_at(mm.position)
		if c != _hover_col:
			_hover_col = c
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("162619"), Color("4c7440"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	# Satu header bersih di atas
	draw_texture_rect(TEX_TBL, Rect2(24, 16, 38, 38), false)
	txt(Vector2(72, 37), title_text, 22, accent)
	txt(Vector2(72, 62), prompt_text, 15, Color("eef6e8"))

	# Empat kartu kolom besar & bersih
	for i in range(cols.size()):
		_draw_col(i)

	# Petunjuk singkat 1 baris di kiri bawah
	var ly := size.y - 80.0
	draw_texture_rect(TEX_PK, Rect2(26, ly - 10, 28, 28), false)
	txt(Vector2(62, ly + 10), "Ingat: Kunci Utama (Primary Key) tidak boleh punya isi yang kembar atau kosong.", 14, Color(0.86, 0.93, 0.84))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_col(ci: int) -> void:
	var r: Rect2 = _col_rects[ci]
	var cname := String(cols[ci])
	var chosen := selected_col == cname
	var hot := _hover_col == ci
	var show_bad := _bad_highlight_col == ci

	var bg := Color("f3ead0")
	var bd := Color("6b5335")
	var bw := 2
	if chosen:
		bg = Color("fff3cc")
		bd = Color("f0be46")
		bw = 4
	elif hot:
		bg = Color("faf3df")
		bd = accent
		bw = 3

	box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.28), Color(0, 0, 0, 0), 12, 0)
	box(r, bg, bd, 12, bw)

	# Slot lencana Kunci Utama di pucuk kolom
	var badge_r := Rect2(r.position.x + 10, r.position.y + 10, r.size.x - 20, 44)
	if chosen:
		box(badge_r, Color("4a3510"), Color("f0be46"), 9, 2)
		draw_texture_rect(TEX_PK, Rect2(badge_r.position + Vector2(10, 5), Vector2(34, 34)), false)
		txt(badge_r.position + Vector2(52, 28), "KUNCI UTAMA", 15, Color("ffe07d"))
	else:
		box(badge_r, Color(0, 0, 0, 0.07), Color(0.38, 0.32, 0.22, 0.38), 9, 1)
		txt_center(badge_r, "Klik Pilih Kolom", 14, Color("6b583d"))

	# Nama kolom
	var head_r := Rect2(r.position.x + 10, badge_r.end.y + 8, r.size.x - 20, 36)
	box(head_r, Color("2b4a28") if not chosen else Color("385e26"), Color(0, 0, 0, 0), 7, 0)
	txt_center(head_r, cname, 17, Color.WHITE)

	# Empat baris isi data dengan ukuran huruf besar dan mudah dibandingkan
	var dups := _duplicates_in_col(ci) if show_bad else {}
	var start_y := head_r.end.y + 10.0
	var avail_h := r.end.y - start_y - 12.0
	var row_h := avail_h / maxf(1.0, float(rows.size()))
	for ri in range(rows.size()):
		var arr := rows[ri] as Array
		var val := String(arr[ci]) if ci < arr.size() else ""
		var cr := Rect2(r.position.x + 10, start_y + float(ri) * row_h, r.size.x - 20, row_h - 6.0)
		if show_bad and dups.has(val):
			box(cr, Color("f8c9b8"), Color("cf4b36"), 7, 2)
			txt_center(cr, val + "  (kembar!)", 15, Color("6e190e"))
		else:
			box(cr, Color(1, 1, 1, 0.50) if ri % 2 == 0 else Color(0, 0, 0, 0.05), Color(0, 0, 0, 0), 7, 0)
			txt_center(cr, val, 16, Color("2c1f11"))
