class_name OSStateSwitchPuzzle
extends VisualPuzzle
## Mini-game 1 Pabrik Limbah (Panel Proses): Denah 4 Ruang Keadaan Proses.
## Pemain membaca situasi singkat Kapsul Robot di atas, lalu mengeklik 1 dari 4
## Ruang Pabrik (READY, RUNNING, WAITING, TERMINATED) untuk memindahkan robot.

const TEX_ROBOT := preload("res://assets/ui/pabrik/icon_robot.png")
const TEX_CPU := preload("res://assets/ui/pabrik/icon_cpu.png")

const ROOMS := [
	{"id": "READY", "title": "READY · Ruang Antre Siap", "desc": "Sudah siap kerja, menunggu giliran CPU kosong", "col": "f0be46", "bg": "382f18"},
	{"id": "RUNNING", "title": "RUNNING · Inti Mesin CPU", "desc": "Sedang dikerjakan langsung oleh CPU sekarang", "col": "6be38e", "bg": "1b3826"},
	{"id": "WAITING", "title": "WAITING · Tunggu Alat (I/O)", "desc": "Berhenti sebentar menunggu sensor, disk, atau printer", "col": "6bc8f0", "bg": "183140"},
	{"id": "TERMINATED", "title": "TERMINATED · Ruang Selesai", "desc": "Tugas sudah tuntas 100% dan program ditutup", "col": "c592f0", "bg": "2d203b"},
]

var title_text := "Ruang Keadaan Proses"
var task_name := "Robot Pompa"
var from_state := "RUNNING"
var story_text := ""
var expected_room := "WAITING"

var selected_room := ""
var _hover_room := -1
var _room_rects: Array[Rect2] = []
var _story_rect := Rect2()
var _b_check: Button


func _ready() -> void:
	_b_check = make_button("Pindahkan Robot!", _check_answer, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Ruang Keadaan Proses"))
	task_name = String(data.get("task_name", "Robot Tugas"))
	from_state = String(data.get("from_state", "RUNNING"))
	story_text = String(data.get("story", ""))
	expected_room = String(data.get("answer", "READY"))
	selected_room = ""
	_hover_room = -1
	done = false
	_layout()
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_check.position = Vector2(size.x - 244, size.y - 96)
	_b_check.size = Vector2(218, 44)

	_story_rect = Rect2(26, 66, size.x - 52, 76)
	_room_rects.clear()
	var left := 26.0
	var top := 156.0
	var gap_x := 16.0
	var gap_y := 14.0
	var rw := (size.x - 52.0 - gap_x) * 0.5
	var rh := minf(110.0, (size.y - top - 118.0 - gap_y) * 0.5)
	for i in range(4):
		var col_i := i % 2
		var row_i := i / 2
		_room_rects.append(Rect2(left + float(col_i) * (rw + gap_x), top + float(row_i) * (rh + gap_y), rw, rh))


func _room_at(p: Vector2) -> int:
	for i in range(_room_rects.size()):
		if _room_rects[i].has_point(p):
			return i
	return -1


func _check_answer() -> void:
	if done:
		return
	if selected_room == "":
		flash("Klik salah satu dari 4 Ruang Proses di bawah terlebih dahulu!", false, 2.2)
		return
	if selected_room == expected_room:
		win("Tepat! %s berpindah ke ruang %s." % [task_name, expected_room])
		return
	match selected_room:
		"RUNNING":
			fail("Belum tepat! Ruang RUNNING hanya untuk tugas yang sedang aktif memakai CPU detik ini.")
		"READY":
			fail("Belum tepat! Ruang READY hanya untuk tugas yang sudah selesai urusan alat dan tinggal antre CPU.")
		"WAITING":
			fail("Belum tepat! Ruang WAITING khusus saat tugas berhenti menunggu alat luar (sensor/disk/printer).")
		"TERMINATED":
			fail("Belum tepat! Ruang TERMINATED hanya untuk tugas yang sudah 100% selesai dan ditutup.")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if mb.pressed:
			var ri := _room_at(mb.position)
			if ri >= 0:
				selected_room = String((ROOMS[ri] as Dictionary)["id"])
				queue_redraw()
				accept_event()
	elif e is InputEventMouseMotion:
		var mm := e as InputEventMouseMotion
		var h := _room_at(mm.position)
		if h != _hover_room:
			_hover_room = h
			queue_redraw()


func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), Color("181d24"), Color("5c6978"), 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)

	# Header
	draw_texture_rect(TEX_CPU, Rect2(24, 15, 38, 38), false)
	txt(Vector2(72, 38), title_text, 22, accent)
	txt(Vector2(size.x - 290, 38), "Klik 1 Ruang Tujuan di Bawah", 14, Color(0.76, 0.84, 0.90))

	# Kartu Situasi Robot di atas
	box(_story_rect, Color("222a34"), Color("e58a2e"), 12, 2)
	draw_texture_rect(TEX_ROBOT, Rect2(_story_rect.position + Vector2(14, 14), Vector2(48, 48)), false)
	var chip := Rect2(_story_rect.position.x + 74, _story_rect.position.y + 10, 250, 22)
	box(chip, Color("38291a"), Color("e58a2e"), 6, 1)
	txt_center(chip, "%s  ·  Asal: %s" % [task_name, from_state], 12, Color("ffd196"))
	wrap_txt(_story_rect.position + Vector2(76, 50), story_text, 15, Color.WHITE, _story_rect.size.x - 92)

	# Denah 4 Ruang Proses
	for i in range(ROOMS.size()):
		_draw_room(i)

	var ly := size.y - 80.0
	txt(Vector2(26, ly + 10), "Pilih ruang tempat robot berada berikutnya, lalu tekan Pindahkan Robot!", 14, Color(0.80, 0.86, 0.92))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()


func _draw_room(i: int) -> void:
	var r: Rect2 = _room_rects[i]
	var info: Dictionary = ROOMS[i]
	var rid := String(info["id"])
	var c_accent := Color(String(info["col"]))
	var c_bg := Color(String(info["bg"]))
	var chosen := selected_room == rid
	var hot := _hover_room == i

	var bg := c_bg.lightened(0.14) if chosen else (c_bg.lightened(0.06) if hot else c_bg)
	var bd := c_accent if (chosen or hot) else c_accent.darkened(0.38)
	var bw := 4 if chosen else (3 if hot else 2)

	box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 12, 0)
	box(r, bg, bd, 12, bw)

	# Lampu indikator pintu ruang
	draw_circle(r.position + Vector2(22, 26), 8.0, c_accent if chosen else c_accent.darkened(0.35))
	txt(r.position + Vector2(40, 32), String(info["title"]), 18, c_accent.lightened(0.25))
	txt(r.position + Vector2(40, 60), String(info["desc"]), 14, Color(0.90, 0.93, 0.96))

	# Kapsul robot pindah masuk ke ruang yang diklik!
	var pill := Rect2(r.position.x + 38, r.end.y - 34, 210, 24)
	if chosen:
		draw_texture_rect(TEX_ROBOT, Rect2(r.end.x - 56, r.position.y + 14, 40, 40), false)
		box(pill, c_accent.darkened(0.55), c_accent, 6, 1)
		txt_center(pill, "● " + task_name + " di sini", 13, Color.WHITE)
	else:
		txt(Vector2(r.position.x + 40, r.end.y - 16), "Klik untuk pindahkan ke ruang ini", 12, Color(0.68, 0.75, 0.82))
