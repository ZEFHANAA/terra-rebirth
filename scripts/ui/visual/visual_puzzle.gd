class_name VisualPuzzle
extends Control
## Kelas dasar semua puzzle visual Terra Rebirth.
##
## Kontrak ke panel tantangan (puzzle_panel.gd):
##   var p := CipherWheelPuzzle.new()      # atau DBRelationPuzzle / OSSchedulerPuzzle
##   p.apply_theme("candi")                # opsional: warna aksen per wilayah
##   p.setup(data)                         # Dictionary dari content.gd
##   p.solved.connect(...)                 # jawaban benar (sudah diberi jeda animasi)
##   p.wrong.connect(func(msg): ...)       # jawaban salah -> panel yang memotong nyawa
##   panel.add_child(p)
## Puzzle tidak tahu apa pun soal nyawa/uang/badge: semua itu tetap urusan Game.

signal solved
signal wrong(message: String)

var font: Font = null          # isi dengan font game (Baloo2) bila ada
var accent := Color("e8b84a")
var ink := Color("3b2a1a")
var paper := Color("f3e6c8")
var wood := Color("6b4a2b")
var wood_dark := Color("3d2a17")
var good := Color("4f9d3e")
var bad := Color("c8553d")
var muted := Color("8a7556")

var done := false
var _msg := ""
var _msg_ok := false
var _msg_t := 0.0
var _shake := 0.0
var _sb := StyleBoxFlat.new()

const THEMES := {
	"hutan": {"accent": "6fbf4a"},
	"pabrik": {"accent": "e58a2e"},
	"candi": {"accent": "e8b84a"},
	"danau": {"accent": "4fb8d6"},
	"source": {"accent": "b07be0"},
}

func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	set_process(true)

func _get_font() -> Font:
	if font == null:
		font = ThemeDB.fallback_font
	return font

func apply_theme(map_id: String) -> void:
	if THEMES.has(map_id):
		accent = Color(THEMES[map_id]["accent"])
	queue_redraw()

func setup(_data: Dictionary) -> void:
	pass

func reset() -> void:
	done = false
	_msg = ""
	queue_redraw()

# ---------- umpan balik ----------
func flash(text: String, ok: bool, seconds := 2.4) -> void:
	_msg = text
	_msg_ok = ok
	_msg_t = seconds
	queue_redraw()

func fail(text: String) -> void:
	_shake = 0.35
	flash(text, false)
	wrong.emit(text)

func win(text := "Benar!") -> void:
	if done:
		return
	done = true
	flash(text, true, 5.0)
	await get_tree().create_timer(0.9).timeout
	if is_inside_tree():
		solved.emit()

func _process(delta: float) -> void:
	var dirty := false
	if _msg_t > 0.0:
		_msg_t -= delta
		dirty = true
		if _msg_t <= 0.0:
			_msg = ""
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		dirty = true
	if _tick(delta) or dirty:
		queue_redraw()

## Subkelas menimpa ini; kembalikan true bila perlu menggambar ulang.
func _tick(_delta: float) -> bool:
	return false

func shake_offset() -> Vector2:
	if _shake <= 0.0:
		return Vector2.ZERO
	return Vector2(sin(_shake * 80.0) * _shake * 18.0, 0.0)

# ---------- helper gambar ----------
func box(r: Rect2, fill: Color, border := Color(0, 0, 0, 0), radius := 8, bw := 2) -> void:
	_sb.bg_color = fill
	_sb.border_color = border
	_sb.set_border_width_all(bw if border.a > 0.0 else 0)
	_sb.set_corner_radius_all(radius)
	draw_style_box(_sb, r)

func txt(pos: Vector2, s: String, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	draw_string(_get_font(), pos, s, align, w, size, col)

func txt_center(r: Rect2, s: String, size: int, col: Color) -> void:
	var f := _get_font()
	var asc := f.get_ascent(size)
	var desc := f.get_descent(size)
	var y := r.position.y + (r.size.y + asc - desc) * 0.5
	draw_string(f, Vector2(r.position.x, y), s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, size, col)

func wrap_txt(pos: Vector2, s: String, size: int, col: Color, w: float) -> void:
	draw_multiline_string(_get_font(), pos, s, HORIZONTAL_ALIGNMENT_LEFT, w, size, -1, col)

func draw_feedback_bar() -> void:
	if _msg == "":
		return
	var r := Rect2(16, size.y - 50, size.x - 32, 38)
	box(r, (good if _msg_ok else bad).darkened(0.1), Color(1, 1, 1, 0.35), 10, 2)
	txt_center(r, _msg, 17, Color.WHITE)

func make_button(label: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = label
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 40)
	var col := accent if primary else wood
	for st in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		var c := col
		match st:
			"hover": c = col.lightened(0.12)
			"pressed": c = col.darkened(0.15)
			"disabled": c = col.darkened(0.45)
		s.bg_color = c
		s.set_corner_radius_all(9)
		s.border_color = wood_dark
		s.set_border_width_all(2)
		s.content_margin_left = 14
		s.content_margin_right = 14
		b.add_theme_stylebox_override(st, s)
	b.add_theme_color_override("font_color", ink if primary else Color.WHITE)
	b.add_theme_color_override("font_hover_color", ink if primary else Color.WHITE)
	b.add_theme_color_override("font_pressed_color", ink if primary else Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	b.add_theme_font_size_override("font_size", 17)
	if font != null:
		b.add_theme_font_override("font", font)
	b.pressed.connect(cb)
	add_child(b)
	return b

func draw_key_icon(c: Vector2, col: Color) -> void:
	draw_arc(c + Vector2(-4, -2), 4.5, 0, TAU, 16, col, 2.0, true)
	draw_line(c + Vector2(0, 1), c + Vector2(8, 8), col, 2.0, true)
	draw_line(c + Vector2(5, 5), c + Vector2(8, 3), col, 2.0, true)

func draw_link_icon(c: Vector2, col: Color) -> void:
	draw_arc(c + Vector2(-3.5, 0), 4.5, 0, TAU, 16, col, 2.0, true)
	draw_arc(c + Vector2(3.5, 0), 4.5, 0, TAU, 16, col, 2.0, true)
