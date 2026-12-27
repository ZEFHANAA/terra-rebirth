class_name OSConveyorPuzzle
extends VisualPuzzle
## Mini-game 4 Pabrik Limbah (Jadwal Lini): Ban Berjalan CPU (3 Peti Tugas).
## Pemain mengeklik 3 Peti Tugas berwarna di Rak Atas untuk menurunkannya ke
## 3 Slot Ban Berjalan menuju Inti CPU sesuai aturan soal (Tercepat / Darurat / Datang Awal).

const TEX_CONV := preload("res://assets/ui/pabrik/icon_conveyor.png")
const TEX_CPU := preload("res://assets/ui/pabrik/icon_cpu.png")

var title_text := "Ban Berjalan CPU"
var prompt_text := ""
var crates: Array = []          # [{id, name, sec, tag, color}]
var expected_order: Array = []  # ["P1", "P3", "P2"]

var shelf_ids: Array[String] = []
var belt_ids: Array[String] = []

var _belt_t := 0.0
var _running := false
var _run_progress := 0.0

var _shelf_rects: Dictionary = {} # id -> Rect2
var _slot_rects: Array[Rect2] = []
var _b_reset: Button
var _b_run: Button


func _ready() -> void:
	_b_reset = make_button("Angkat Semua", _reset_belt)
	_b_run = make_button("Jalankan Ban CPU!", _start_belt, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Ban Berjalan CPU"))
	prompt_text = String(data.get("prompt", "Klik ke-3 peti tugas sesuai urutan yang diminta!"))
	crates = data.get("crates", [])
	expected_order = data.get("order", [])
	shelf_ids.clear()
	belt_ids.clear()
	for c in crates:
		shelf_ids.append(String((c as Dictionary).get("id", "")))
	# Pastikan urutan di rak atas tidak kebetulan sama persis dengan jawaban
	if shelf_ids.size() >= 2:
		var same := shelf_ids.size() == expected_order.size()
		if same:
			for i in range(shelf_ids.size()):
				if shelf_ids[i] != String(expected_order[i]):
					same = false
					break
		if same:
			shelf_ids.reverse()
	_running = false
	_run_progress = 0.0
	done = false
	_layout()
	queue_redraw()


func _tick(delta: float) -> bool:
	var spd := 180.0 if _running else 38.0
	_belt_t = fmod(_belt_t + delta * spd, 32.0)
	if _running:
		_run_progress += delta * 1.35
		if _run_progress >= 1.0:
			_running = false
			_run_progress = 0.0
			_evaluate_order()
	return true


func _layout() -> void:
	if _b_run == null:
		return
	_b_reset.position = Vector2(size.x - 410, size.y - 96)
	_b_reset.size = Vector2(166, 44)
	_b_run.position = Vector2(size.x - 232, size.y - 96)
	_b_run.size = Vector2(206, 44)

	_shelf_rects.clear()
	_slot_rects.clear()
	var n := maxi(3, crates.size())
	var left := 30.0
	var gap := 18.0
	var cw := (size.x - 60.0 - gap * float(n - 1)) / float(n)
	for i in range(crates.size()):
		var cid := String((crates[i] as Dictionary).get("id", ""))
		_shelf_rects[cid] = Rect2(left + float(i) * (cw + gap), 102.0, cw, 92.0)

	# 3 Slot di atas ban berjalan + Tungku CPU di ujung kanan
	var cpu_w := 148.0
	var belt_avail := size.x - 60.0 - cpu_w - 22.0
	var sw := (belt_avail - 16.0 * float(n - 1)) / float(n)
	for i in range(n):
		# Urutan 1 paling dekat ke pintu CPU (kanan) atau kiri-ke-kanan?
		# Kiri-ke-kanan (Giliran 1 -> Giliran 2 -> Giliran 3 -> Masuk CPU) paling intuitif dibaca!
		_slot_rects.append(Rect2(left + float(i) * (sw + 16.0), 252.0, sw, 92.0))


func _crate_by_id(cid: String) -> Dictionary:
	for c in crates:
		if String((c as Dictionary).get("id", "")) == cid:
			return c
	return {}


func _reset_belt() -> void:
	if done or _running:
		return
	belt_ids.clear()
	shelf_ids.clear()
	for c in crates:
		shelf_ids.append(String((c as Dictionary).get("id", "")))
	queue_redraw()


func _start_belt() -> void:
	if done or _running:
		return
	if belt_ids.size() < crates.size():
		flash("Turunkan semua (%d) peti tugas ke Ban Berjalan terlebih dahulu!" % crates.size(), false, 2.2)
		return
	_running = true
	_run_progress = 0.0


func _evaluate_order() -> void:
	var ok := belt_ids.size() == expected_order.size()
	if ok:
		for i in range(expected_order.size()):
			if belt_ids[i] != String(expected_order[i]):
				ok = false
				break
	if ok:
		win("Jadwal CPU sempurna! Semua peti tugas selesai diproses tanpa hambatan.")
	else:
		fail("Urutan peti di Ban Berjalan belum tepat! Klik peti di ban untuk mengangkatnya lalu susun ulang.")


func _gui_input(e: InputEvent) -> void:
	if done or _running:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if not mb.pressed:
			return
		# Cek klik di rak atas
		for c in crates:
			var cid := String((c as Dictionary).get("id", ""))
			if shelf_ids.has(cid) and (_shelf_rects[cid] as Rect2).has_point(mb.position):
				shelf_ids.erase(cid)
				belt_ids.append(cid)
				queue_redraw()
				accept_event()
				return
		# Cek klik di slot ban berjalan (untuk melepas kembali ke rak)
		for i in range(belt_ids.size()):
			if i < _slot_rects.size() and _slot_rects[i].has_point(mb.position):
				var cid2 := belt_ids[i]
				belt_ids.remove_at(i)
				shelf_ids.append(cid2)
				queue_redraw()
				accept_event()
				return


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("171e26"), Color("536f88"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	draw_texture_rect(TEX_CONV, Rect2(24, 15, 38, 38), false)
	txt(Vector2(72, 36), title_text, 22, accent)
	txt(Vector2(72, 59), prompt_text, 15, Color("fff0c2"))

	# Rak Atas
	txt(Vector2(30, 92), "RAK TUGAS MENUNGGU (klik peti untuk menaruh ke ban berjalan):", 13, Color(0.76, 0.86, 0.94))
	for c in crates:
		var cd := c as Dictionary
		var cid := String(cd.get("id", ""))
		var sr: Rect2 = _shelf_rects[cid]
		if shelf_ids.has(cid):
			_draw_crate(sr, cd, "")
		else:
			box(sr, Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.12), 10, 1)
			txt_center(sr, "Sudah di Ban Bawah", 13, Color(0.55, 0.62, 0.68))

	# Sabuk Ban Berjalan + Mesin CPU di Kanan
	txt(Vector2(30, 240), "BAN BERJALAN CPU (Giliran ke-1 dikerjakan paling dulu oleh CPU):", 13, Color("9ad8f8"))
	var belt_y := 346.0
	var belt_r := Rect2(26, belt_y, size.x - 204, 32)
	box(belt_r, Color("2a323c"), Color("647486"), 14, 2)
	var rx := belt_r.position.x + 14.0 + _belt_t
	while rx < belt_r.end.x - 10.0:
		draw_circle(Vector2(rx, belt_y + 16.0), 6.0, Color("8a9bad"))
		rx += 32.0

	for i in range(_slot_rects.size()):
		var sl_r := _slot_rects[i]
		if i < belt_ids.size():
			var cd2 := _crate_by_id(belt_ids[i])
			var anim_off := Vector2(_run_progress * 28.0, 0.0) if _running else Vector2.ZERO
			_draw_crate(Rect2(sl_r.position + anim_off, sl_r.size), cd2, "GILIRAN %d" % (i + 1))
		else:
			box(sl_r, Color("202a34"), Color("4a6278"), 10, 2)
			txt_center(sl_r, "GILIRAN KE-%d  ·  Kosong" % (i + 1), 15, Color(0.66, 0.78, 0.88))

	# Tungku Inti CPU di Kanan
	var cpu_r := Rect2(size.x - 172, 244, 144, 134)
	box(cpu_r, Color("2f2618") if not _running else Color("3f3216"), Color("f0a846"), 14, 3)
	draw_texture_rect(TEX_CPU, Rect2(cpu_r.position + Vector2(50, 14), Vector2(44, 44)), false)
	txt_center(Rect2(cpu_r.position.x, cpu_r.position.y + 62, cpu_r.size.x, 26), "INTI CPU", 18, Color("ffd482"))
	var cpu_st := "MEMPROSES..." if _running else ("SIAP JALAN!" if belt_ids.size() == crates.size() else "TUNGGU PETI")
	txt_center(Rect2(cpu_r.position.x, cpu_r.position.y + 88, cpu_r.size.x, 24), cpu_st, 13, Color("8ff0a8") if belt_ids.size() == crates.size() else Color(0.80, 0.82, 0.85))

	var ly := size.y - 80.0
	txt(Vector2(26, ly + 10), "Klik peti di atas secara berurutan (Giliran 1 → 2 → 3). Klik peti di ban bila ingin membatalkan.", 14, Color(0.82, 0.88, 0.94))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_crate(r: Rect2, cd: Dictionary, badge_txt: String) -> void:
	var c_col := Color(String(cd.get("color", "4fb8d6")))
	box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 10, 0)
	box(r, c_col.darkened(0.45), c_col.lightened(0.2), 10, 3)

	var top_lbl := badge_txt if badge_txt != "" else ("KODE " + String(cd.get("id", "")))
	txt(r.position + Vector2(14, 24), top_lbl, 12, c_col.lightened(0.55))
	txt(r.position + Vector2(14, 50), String(cd.get("name", "Tugas")), 18, Color.WHITE)

	var tag_r := Rect2(r.position.x + 12, r.end.y - 31, r.size.x - 24, 23)
	box(tag_r, Color(0, 0, 0, 0.32), c_col.lightened(0.25), 6, 1)
	txt_center(tag_r, String(cd.get("tag", "")), 14, Color("fff6cc"))
