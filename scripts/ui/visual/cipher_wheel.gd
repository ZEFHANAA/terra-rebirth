class_name CipherWheelPuzzle
extends VisualPuzzle
## Cakram sandi Caesar: cakram dalam (huruf asli) diputar dengan mouse/sentuh,
## cakram luar (huruf sandi) tetap. Pesan terbaca langsung di sisi kanan.
##
## data = {
##   "cipher": "HDUWK",          # pesan terkunci
##   "answer": "EARTH",          # hasil baca yang benar (huruf kapital)
##   "title": "Gembok Candi",    # opsional
##   "hint":  "Cari huruf yang paling sering muncul."   # opsional
##   "start_key": 0              # opsional, posisi awal cakram
## }

const ALPHA := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const STEP := TAU / 26.0

var cipher := ""
var answer := ""
var title := "Cakram Sandi"
var hint := ""

var _target := 0.0       # posisi tujuan (dalam satuan huruf, belum di-mod)
var _disp := 0.0         # posisi tampil (animasi)
var _dragging := false
var _last_ang := 0.0
var _center := Vector2.ZERO
var _R := 150.0
var _b_minus: Button
var _b_plus: Button
var _b_check: Button
var _moves := 0

func _ready() -> void:
	_b_minus = make_button("Putar -1", func(): _nudge(-1))
	_b_plus = make_button("Putar +1", func(): _nudge(1))
	_b_check = make_button("Buka Gembok", _check, true)
	resized.connect(_layout)
	_layout()

func setup(data: Dictionary) -> void:
	cipher = String(data.get("cipher", "")).to_upper()
	answer = String(data.get("answer", "")).to_upper()
	title = String(data.get("title", title))
	hint = String(data.get("hint", ""))
	_target = float(int(data.get("start_key", 0)))
	_disp = _target
	_moves = 0
	done = false
	queue_redraw()

func key_value() -> int:
	return posmod(roundi(_target), 26)

func decode(k: int) -> String:
	var out := ""
	for ch in cipher:
		var i := ALPHA.find(ch)
		out += ALPHA[posmod(i - k, 26)] if i >= 0 else ch
	return out

func _layout() -> void:
	if _b_check == null:
		return
	var side := minf(size.y - 70.0, size.x * 0.5)
	_R = maxf(80.0, side * 0.5 - 10.0)
	_center = Vector2(_R + 24.0, (size.y - 54.0) * 0.5 + 8.0)
	var rx := _center.x + _R + 36.0
	var rw := size.x - rx - 20.0
	var by := _center.y + _R * 0.0 + 96.0
	by = size.y - 110.0
	_b_minus.position = Vector2(rx, by)
	_b_minus.size = Vector2(rw * 0.3, 42)
	_b_plus.position = Vector2(rx + rw * 0.3 + 8, by)
	_b_plus.size = Vector2(rw * 0.3, 42)
	_b_check.position = Vector2(rx + rw * 0.6 + 16, by)
	_b_check.size = Vector2(rw * 0.4 - 16, 42)

func _nudge(d: int) -> void:
	if done:
		return
	_target = roundf(_target) + d
	_moves += 1

func _check() -> void:
	if done:
		return
	var got := decode(key_value()).replace(" ", "")
	if got == answer.replace(" ", ""):
		win("Gembok terbuka! Kunci geser = %d" % key_value())
	else:
		fail("Pesan masih acak. Putar cakram sampai kata terbaca, lalu coba lagi.")

# ---------- input ----------
func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				grab_focus()
				var d := mb.position.distance_to(_center)
				if d <= _R:
					_dragging = true
					_last_ang = (mb.position - _center).angle()
					accept_event()
			else:
				if _dragging:
					_dragging = false
					_target = roundf(_target)
					_moves += 1
					accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_nudge(1)
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_nudge(-1)
			accept_event()
	elif e is InputEventMouseMotion and _dragging:
		var mm := e as InputEventMouseMotion
		var ang := (mm.position - _center).angle()
		var dlt := angle_difference(_last_ang, ang)
		_last_ang = ang
		_target += dlt / STEP
		_disp = _target
		accept_event()
	elif e is InputEventKey and e.pressed and has_focus():
		var k := e as InputEventKey
		if k.keycode in [KEY_LEFT, KEY_A]:
			_nudge(-1)
			accept_event()
		elif k.keycode in [KEY_RIGHT, KEY_D]:
			_nudge(1)
			accept_event()
		elif k.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_check()
			accept_event()

func _tick(delta: float) -> bool:
	if _dragging:
		return true
	if absf(_disp - _target) > 0.002:
		_disp = lerpf(_disp, _target, minf(1.0, delta * 14.0))
		return true
	_disp = _target
	return false

# ---------- gambar ----------
func _draw() -> void:
	var off := shake_offset()
	# latar papan
	box(Rect2(Vector2.ZERO, size), wood_dark, wood, 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)
	_draw_wheel()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_message()
	draw_feedback_bar()

func _letter(ang: float, radius: float, ch: String, fsize: int, col: Color) -> void:
	draw_set_transform(_center + shake_offset(), ang, Vector2.ONE)
	var w := _get_font().get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	draw_string(_get_font(), Vector2(-w * 0.5, -radius + fsize * 0.35), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_wheel() -> void:
	var c := _center
	var R := _R
	# cincin luar (tetap): huruf sandi
	draw_circle(c, R, wood)
	draw_arc(c, R, 0, TAU, 96, wood_dark, 4.0, true)
	draw_circle(c, R * 0.76, wood_dark)
	var used := {}
	for ch in cipher:
		used[ch] = true
	for i in 26:
		var a := i * STEP
		var ch := ALPHA[i]
		var is_used := used.has(ch)
		if is_used:
			draw_circle(c + Vector2(0, -R * 0.885).rotated(a), R * 0.062, accent.darkened(0.15))
		_letter(a, R * 0.885, ch, int(R * 0.105), ink if is_used else Color(1, 1, 1, 0.8))

	# cakram dalam (berputar): huruf asli
	draw_circle(c, R * 0.70, paper)
	draw_arc(c, R * 0.70, 0, TAU, 96, ink, 3.0, true)
	for i in 26:
		var a := (i + _disp) * STEP
		var p1 := c + Vector2(0, -R * 0.70).rotated(a - STEP * 0.5)
		var p2 := c + Vector2(0, -R * 0.50).rotated(a - STEP * 0.5)
		draw_line(p1, p2, ink.lightened(0.4), 1.0, true)
		_letter(a, R * 0.60, ALPHA[i], int(R * 0.095), ink)
	# hub
	draw_circle(c, R * 0.42, wood_dark)
	draw_arc(c, R * 0.42, 0, TAU, 48, accent, 3.0, true)
	var hub := Rect2(c + Vector2(-R * 0.4, -R * 0.24), Vector2(R * 0.8, R * 0.2))
	txt_center(hub, "KUNCI", int(R * 0.1), Color(1, 1, 1, 0.65))
	var num := Rect2(c + Vector2(-R * 0.4, -R * 0.1), Vector2(R * 0.8, R * 0.4))
	txt_center(num, str(key_value()), int(R * 0.3), accent)
	# penunjuk di atas
	var tip := c + Vector2(0, -R - 6)
	draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-11, -18), tip + Vector2(11, -18)]), accent)
	draw_polyline(PackedVector2Array([tip, tip + Vector2(-11, -18), tip + Vector2(11, -18), tip]), wood_dark, 2.0)
	if not done and _moves == 0:
		draw_string(_get_font(), c + Vector2(-R, R + 22), "Tarik cakram dalam untuk memutar", HORIZONTAL_ALIGNMENT_CENTER, R * 2, 15, Color(1, 1, 1, 0.7))

func _draw_message() -> void:
	var rx := _center.x + _R + 36.0
	var rw := size.x - rx - 20.0
	txt(Vector2(rx, 36), title, 24, accent)
	var tile := minf(38.0, rw / maxf(1.0, float(cipher.length())) - 4.0)
	tile = maxf(24.0, tile)
	var per_row := maxi(1, int(rw / (tile + 4.0)))
	var rows := int(ceil(float(cipher.length()) / float(per_row)))
	var y := 60.0
	txt(Vector2(rx, y + 16), "Pesan terkunci", 15, Color(1, 1, 1, 0.65))
	y += 26
	_draw_tiles(cipher, rx, y, tile, per_row, paper, ink, false)
	y += rows * (tile + 6) + 10
	txt(Vector2(rx, y + 12), "Terbaca dengan kunci %d (geser mundur %d huruf)" % [key_value(), key_value()], 15, Color(1, 1, 1, 0.65))
	y += 22
	_draw_tiles(decode(key_value()), rx, y, tile, per_row, accent.darkened(0.1), ink, true)
	y += rows * (tile + 6) + 14
	if hint != "":
		wrap_txt(Vector2(rx, y + 12), "Petunjuk: " + hint, 15, Color(1, 1, 1, 0.75), rw)

func _draw_tiles(s: String, x0: float, y0: float, tile: float, per_row: int, fill: Color, tcol: Color, glow: bool) -> void:
	for i in s.length():
		var cx := x0 + (i % per_row) * (tile + 4.0)
		var cy := y0 + (i / per_row) * (tile + 6.0)
		var r := Rect2(cx, cy, tile, tile * 1.1)
		var ch := s[i]
		if ch == " ":
			continue
		box(r, fill, wood_dark, 6, 2)
		txt_center(r, ch, int(tile * 0.58), tcol)
