class_name DBRelationPuzzle
extends VisualPuzzle
## Puzzle relasi tabel (ERD interaktif): tarik garis dari kolom kunci tamu (FK)
## ke kunci utama (PK) tabel lain. Isi contoh tabel ditampilkan agar pemain
## bisa menalar sendiri kolom mana yang menunjuk ke mana.
##
## data = {
##   "prompt": "Hubungkan pesanan ke pelanggan yang memesannya.",
##   "tables": [
##     {"name":"pelanggan","cols":[{"n":"id","pk":true},{"n":"nama"},{"n":"kota"}],
##      "rows":[[1,"Sari","Bogor"],[2,"Budi","Depok"]]},
##     {"name":"pesanan","cols":[{"n":"id","pk":true},{"n":"id_pelanggan","fk":true},{"n":"total"}],
##      "rows":[[10,1,50000],[11,1,20000],[12,2,35000]]}
##   ],
##   "links": [ {"a":"pesanan.id_pelanggan","b":"pelanggan.id","card":"N:1"} ]
## }
## Arah garis tidak dinilai (a-b sama dengan b-a).

const TEX_PK := preload("res://assets/ui/hutan/seal_pk.png")
const TEX_FK := preload("res://assets/ui/hutan/seal_fk.png")
const TEX_TBL := preload("res://assets/ui/hutan/icon_table.png")

const ROW_H := 34.0
const HEAD_H := 40.0
const MINI_H := 24.0

var prompt := ""
var tables: Array = []
var expected := {}      # kunci "a|b" (terurut) -> {a,b,card}
var links := {}         # kunci "a|b" -> {a,b}
var _col_rect := {}     # "tabel.kolom" -> Rect2 (koordinat lokal)
var _col_table := {}    # "tabel.kolom" -> indeks tabel
var _drag_from := ""
var _selected_col := "" # mendukung klik kolom A lalu klik kolom B
var _drag_pos := Vector2.ZERO
var _hover := ""
var _verdict := {}      # kunci -> bool (hasil Periksa)
var _verdict_t := 0.0
var _b_check: Button
var _b_clear: Button
var _card_rects: Array = []

func _ready() -> void:
	_b_clear = make_button("Hapus Semua", _clear_links)
	_b_check = make_button("Periksa Relasi", _check, true)
	resized.connect(_layout)
	_layout()

func setup(data: Dictionary) -> void:
	prompt = String(data.get("prompt", "Hubungkan tabel dengan menarik garis dari kolom ke kolom."))
	tables = data.get("tables", [])
	expected.clear()
	for l in data.get("links", []):
		var a := ""
		var b := ""
		var card := ""
		if l is Dictionary:
			a = String(l.get("a", ""))
			b = String(l.get("b", ""))
			card = String(l.get("card", ""))
		elif l is Array and l.size() >= 2:
			a = String(l[0])
			b = String(l[1])
		expected[_key(a, b)] = {"a": a, "b": b, "card": card}
	links.clear()
	_verdict.clear()
	_selected_col = ""
	_drag_from = ""
	done = false
	_layout()
	queue_redraw()

func _key(a: String, b: String) -> String:
	return "%s|%s" % ([a, b] if a < b else [b, a])

func _layout() -> void:
	if _b_check == null:
		return
	_b_clear.position = Vector2(size.x - 360, size.y - 100)
	_b_clear.size = Vector2(150, 42)
	_b_check.position = Vector2(size.x - 200, size.y - 100)
	_b_check.size = Vector2(184, 42)
	_col_rect.clear()
	_col_table.clear()
	_card_rects.clear()
	var n := tables.size()
	if n == 0:
		return
	var margin := 38.0
	var cw := minf(340.0, (size.x - margin * 2.0 - 120.0 * (n - 1)) / n)
	var gap := 0.0 if n == 1 else (size.x - margin * 2.0 - cw * n) / (n - 1)
	if n == 1:
		margin = (size.x - cw) * 0.5
	var top := 88.0
	for ti in n:
		var t: Dictionary = tables[ti]
		var x := margin + ti * (cw + gap)
		var cols: Array = t.get("cols", [])
		var rows: Array = t.get("rows", [])
		var h := HEAD_H + ROW_H * cols.size() + 14.0 + 20.0 + MINI_H * (rows.size() + 1) + 10.0
		_card_rects.append(Rect2(x, top, cw, h))
		for ci in cols.size():
			var key := "%s.%s" % [t["name"], cols[ci]["n"]]
			_col_rect[key] = Rect2(x + 6, top + HEAD_H + ROW_H * ci, cw - 12, ROW_H)
			_col_table[key] = ti

func _anchor(key: String, toward_right: bool) -> Vector2:
	var r: Rect2 = _col_rect[key]
	return Vector2(r.end.x + 6 if toward_right else r.position.x - 6, r.position.y + r.size.y * 0.5)

func _link_points(a: String, b: String) -> Array:
	var ca: Rect2 = _card_rects[_col_table[a]]
	var cb: Rect2 = _card_rects[_col_table[b]]
	var a_left: bool = ca.get_center().x <= cb.get_center().x
	return [_anchor(a, a_left), _anchor(b, not a_left), a_left]

func _bezier(p0: Vector2, p3: Vector2, dir: float, t_count := 28) -> PackedVector2Array:
	var dx := maxf(50.0, absf(p3.x - p0.x) * 0.5)
	var p1 := p0 + Vector2(dir * dx, 0)
	var p2 := p3 - Vector2(dir * dx, 0)
	var pts := PackedVector2Array()
	for i in t_count + 1:
		var t := float(i) / t_count
		var u := 1.0 - t
		pts.append(u * u * u * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t * p3)
	return pts

func _col_at(p: Vector2) -> String:
	for k in _col_rect:
		if (_col_rect[k] as Rect2).grow(6).has_point(p):
			return k
	return ""

func _mid(a: String, b: String) -> Vector2:
	var lp := _link_points(a, b)
	var dir := 1.0 if lp[2] else -1.0
	var pts := _bezier(lp[0], lp[1], dir)
	return pts[pts.size() / 2]

# ---------- logika ----------
func _clear_links() -> void:
	if done:
		return
	links.clear()
	_verdict.clear()
	queue_redraw()

func _add_or_toggle(a: String, b: String) -> void:
	if _col_table.get(a, -1) == _col_table.get(b, -2):
		flash("Hubungkan dua tabel yang berbeda.", false, 1.8)
		return
	var k := _key(a, b)
	if links.has(k):
		links.erase(k)
	else:
		links[k] = {"a": a, "b": b}
	_verdict.clear()

func _check() -> void:
	if done:
		return
	if links.is_empty():
		flash("Belum ada garis! Klik satu kolom di tabel kiri, lalu klik pasangannya di tabel kanan.", false, 2.4)
		return
	_verdict.clear()
	var ok_n := 0
	for k in links:
		var good_link := expected.has(k)
		_verdict[k] = good_link
		if good_link:
			ok_n += 1
	_verdict_t = 2.5
	var missing := expected.size() - ok_n
	var extra := links.size() - ok_n
	if missing == 0 and extra == 0:
		win("Relasi benar! Satu kunci utama bisa dirujuk banyak kunci tamu.")
	elif extra > 0 and missing == 0:
		fail("Ada %d garis yang tidak perlu (merah). Hapus lalu periksa lagi." % extra)
	elif extra > 0:
		fail("%d garis salah (merah) dan masih ada relasi yang belum dibuat." % extra)
	else:
		fail("Garis yang ada benar, tetapi masih ada %d relasi yang belum dibuat." % missing)

func _tick(delta: float) -> bool:
	if _verdict_t > 0.0:
		_verdict_t -= delta
		if _verdict_t <= 0.0:
			_verdict.clear()
		return true
	return false

# ---------- input ----------
func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			# klik pada tombol silang di tengah garis = hapus garis
			for k in links:
				if _mid(links[k]["a"], links[k]["b"]).distance_to(mb.position) < 13.0:
					links.erase(k)
					_verdict.clear()
					queue_redraw()
					accept_event()
					return
			var c := _col_at(mb.position)
			if c != "":
				if _selected_col != "" and _selected_col != c:
					_add_or_toggle(_selected_col, c)
					_selected_col = ""
					_drag_from = ""
					queue_redraw()
					accept_event()
					return
				_drag_from = c
				_selected_col = c
				_drag_pos = mb.position
				queue_redraw()
				accept_event()
			else:
				_selected_col = ""
				queue_redraw()
		elif _drag_from != "":
			var c2 := _col_at(mb.position)
			if c2 != "" and c2 != _drag_from:
				_add_or_toggle(_drag_from, c2)
				_selected_col = ""
			_drag_from = ""
			queue_redraw()
			accept_event()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		_hover = _col_at(mm.position)
		_drag_pos = mm.position
		queue_redraw()

# ---------- gambar ----------
func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("162619"), Color("4c7440"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)
	draw_texture_rect(TEX_TBL, Rect2(22, 12, 34, 34), false)
	txt(Vector2(64, 35), "Jaringan Relasi Tabel (ERD)", 22, accent)
	wrap_txt(Vector2(64, 58), prompt, 15, Color(0.90, 0.95, 0.86), size.x - 88)
	# garis di bawah kartu
	for k in links:
		_draw_link(k)
	for ti in tables.size():
		_draw_card(ti)
	# garis yang sedang ditarik atau dipilih dengan klik
	var active_src := _drag_from if _drag_from != "" else _selected_col
	if active_src != "" and _col_table.has(active_src):
		var ca: Rect2 = _card_rects[_col_table[active_src]]
		var right := _drag_pos.x >= ca.get_center().x
		var p0 := _anchor(active_src, right)
		var dir := 1.0 if right else -1.0
		draw_polyline(_bezier(p0, _drag_pos, dir), accent, 4.0, true)
		draw_circle(_drag_pos, 6, accent)
	# legenda
	var ly := size.y - 106.0
	draw_key_icon(Vector2(32, ly), accent)
	txt(Vector2(48, ly + 5), "Kunci Utama (PK): pengenal unik baris", 14, Color(1, 1, 1, 0.75))
	draw_link_icon(Vector2(32, ly + 24), Color("7fd0e8"))
	txt(Vector2(48, ly + 29), "Kunci Tamu (FK): menunjuk PK tabel lain", 14, Color(1, 1, 1, 0.75))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()

func _draw_card(ti: int) -> void:
	var t: Dictionary = tables[ti]
	var r: Rect2 = _card_rects[ti]
	box(Rect2(r.position + Vector2(4, 5), r.size), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0), 12, 0)
	box(r, paper, ink, 12, 3)
	box(Rect2(r.position, Vector2(r.size.x, HEAD_H)), wood, ink, 12, 3)
	txt_center(Rect2(r.position, Vector2(r.size.x, HEAD_H)), String(t["name"]).to_upper(), 18, Color.WHITE)
	var cols: Array = t.get("cols", [])
	for ci in cols.size():
		var c: Dictionary = cols[ci]
		var key := "%s.%s" % [t["name"], c["n"]]
		var cr: Rect2 = _col_rect[key]
		var hot := key == _hover or key == _drag_from or key == _selected_col
		var targeted := (_drag_from != "" or _selected_col != "") and key == _hover and key != _drag_from and key != _selected_col
		if hot:
			box(cr, accent.lightened(0.55) if targeted else accent.lightened(0.7), accent, 6, 2)
		elif c.get("pk", false):
			box(cr, accent.lightened(0.8), Color(0, 0, 0, 0), 6, 0)
		if c.get("pk", false):
			draw_texture_rect(TEX_PK, Rect2(cr.position + Vector2(6, 4), Vector2(26, 26)), false)
		elif c.get("fk", false):
			draw_texture_rect(TEX_FK, Rect2(cr.position + Vector2(6, 4), Vector2(26, 26)), false)
		txt(cr.position + Vector2(40, cr.size.y * 0.5 + 6), String(c["n"]), 17, ink)
		# pegangan di tepi kiri dan kanan
		var hc := accent if hot else muted
		draw_circle(Vector2(cr.position.x - 6, cr.position.y + cr.size.y * 0.5), 5.0, hc)
		draw_circle(Vector2(cr.end.x + 6, cr.position.y + cr.size.y * 0.5), 5.0, hc)
	# contoh isi tabel
	var y := r.position.y + HEAD_H + ROW_H * cols.size() + 14.0
	txt(Vector2(r.position.x + 12, y + 12), "Contoh isi tabel", 13, muted)
	y += 20.0
	var ncol := maxi(1, cols.size())
	var cw := (r.size.x - 20.0) / ncol
	for ci in cols.size():
		var hr := Rect2(r.position.x + 10 + ci * cw, y, cw, MINI_H)
		box(hr, ink.lightened(0.15), Color(0, 0, 0, 0), 0, 0)
		txt_center(hr, String(cols[ci]["n"]), 12, Color.WHITE)
	var rows: Array = t.get("rows", [])
	for ri in rows.size():
		for ci in cols.size():
			var cell := Rect2(r.position.x + 10 + ci * cw, y + MINI_H * (ri + 1), cw, MINI_H)
			var shade := Color(0, 0, 0, 0.06) if ri % 2 == 0 else Color(0, 0, 0, 0)
			box(cell, shade, Color(0, 0, 0, 0), 0, 0)
			var v := str(rows[ri][ci]) if ci < rows[ri].size() else ""
			txt_center(cell, v, 13, ink)

func _draw_link(k: String) -> void:
	var l: Dictionary = links[k]
	var lp := _link_points(l["a"], l["b"])
	var dir := 1.0 if lp[2] else -1.0
	var col := Color("7fd0e8")
	if _verdict.has(k):
		col = good if _verdict[k] else bad
	elif done:
		col = good
	var pts := _bezier(lp[0], lp[1], dir)
	draw_polyline(pts, Color(0, 0, 0, 0.35), 8.0, true)
	draw_polyline(pts, col, 4.0, true)
	var mid := pts[pts.size() / 2]
	if not done:
		draw_circle(mid, 11, wood_dark)
		draw_arc(mid, 11, 0, TAU, 20, col, 2.0, true)
		draw_line(mid + Vector2(-4, -4), mid + Vector2(4, 4), Color.WHITE, 2.0, true)
		draw_line(mid + Vector2(-4, 4), mid + Vector2(4, -4), Color.WHITE, 2.0, true)
	if done and expected.has(k) and String(expected[k]["card"]).contains(":"):
		var parts := String(expected[k]["card"]).split(":")
		var a_is_first: bool = expected[k]["a"] == l["a"]
		var la := parts[0] if a_is_first else parts[1]
		var lb := parts[1] if a_is_first else parts[0]
		_card_label(lp[0], la, lp[2])
		_card_label(lp[1], lb, not lp[2])

func _card_label(p: Vector2, s: String, from_right_edge: bool) -> void:
	var x := p.x + (14.0 if from_right_edge else -14.0)
	var r := Rect2(x - 12, p.y - 24, 24, 22)
	box(r, accent, ink, 6, 2)
	txt_center(r, s, 15, ink)
