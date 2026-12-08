class_name OSSchedulerPuzzle
extends VisualPuzzle
## Puzzle penjadwalan CPU (diagram Gantt): klik proses di antrean untuk
## memasukkannya ke garis waktu CPU, klik lagi di garis waktu untuk melepasnya.
## Waktu tunggu tiap proses dan rata-ratanya dihitung langsung, lalu CPU
## "dijalankan" dengan animasi untuk memeriksa jawaban.
##
## data = {
##   "title": "Penjadwal CPU",
##   "goal": "Susun urutan SJF: proses terpendek dijalankan lebih dulu.",
##   "procs": [ {"n":"P1","burst":6}, {"n":"P2","burst":2,"arrive":0}, {"n":"P3","burst":4} ],
##   "order": ["P2","P3","P1"],     # urutan benar
##   "by_metric": false,            # true: urutan apa pun dengan rata-rata tunggu <= urutan benar dianggap benar
##   "shuffle": true                # acak posisi awal di antrean
## }

const BLOCK_H := 46.0
const PALETTE := ["e0644c", "e8a33a", "6fbf4a", "4fb8d6", "9b7be0", "e07bb0"]

var title := "Penjadwal CPU"
var goal := ""
var procs: Array = []        # [{n, burst, arrive, color, cur, tgt}]
var tray: Array = []         # nama proses di antrean
var line: Array = []         # nama proses di garis waktu
var order_ok: Array = []
var by_metric := false
var unit_w := 48.0
var _x0 := 90.0
var _tl_y := 300.0
var _tray_y := 112.0
var _b_run: Button
var _b_clear: Button
var _running := false
var _run_t := 0.0
var _run_len := 1.0
var _sched := {}

func _ready() -> void:
	_b_clear = make_button("Kosongkan", _clear)
	_b_run = make_button("Jalankan CPU", _run, true)
	resized.connect(_relayout)
	_relayout()

func setup(data: Dictionary) -> void:
	title = String(data.get("title", title))
	goal = String(data.get("goal", ""))
	by_metric = bool(data.get("by_metric", false))
	order_ok = data.get("order", [])
	procs.clear()
	var i := 0
	for p in data.get("procs", []):
		procs.append({
			"n": String(p["n"]), "burst": int(p["burst"]), "arrive": int(p.get("arrive", 0)),
			"color": Color(PALETTE[i % PALETTE.size()]), "cur": Vector2.ZERO, "tgt": Vector2.ZERO,
		})
		i += 1
	tray = procs.map(func(p): return p["n"])
	if bool(data.get("shuffle", true)) and tray.size() > 1:
		tray.shuffle()
		if tray == order_ok:
			tray.reverse()
	line.clear()
	done = false
	_running = false
	_run_t = 0.0
	_relayout(true)
	queue_redraw()

func _proc(n: String) -> Dictionary:
	for p in procs:
		if p["n"] == n:
			return p
	return {}

func _total_units() -> int:
	var s := 0
	var mx := 0
	for p in procs:
		s += p["burst"]
		mx = maxi(mx, p["arrive"])
	return s + mx

func _relayout(snap := false) -> void:
	if _b_run == null:
		return
	_b_clear.position = Vector2(size.x - 360, size.y - 100)
	_b_clear.size = Vector2(150, 42)
	_b_run.position = Vector2(size.x - 200, size.y - 100)
	_b_run.size = Vector2(184, 42)
	var avail := size.x - _x0 - 30.0
	unit_w = clampf(avail / maxf(1.0, float(_total_units())), 22.0, 56.0)
	_place(snap)

func _schedule() -> Dictionary:
	var clock := 0
	var res := {}
	var wsum := 0
	for n in line:
		var p := _proc(n)
		var st: int = maxi(clock, p["arrive"])
		var wt: int = st - p["arrive"]
		res[n] = {"start": st, "end": st + p["burst"], "wait": wt}
		wsum += wt
		clock = st + p["burst"]
	res["_avg"] = float(wsum) / maxf(1.0, float(line.size()))
	res["_end"] = clock
	return res

func _place(snap := false) -> void:
	_sched = _schedule()
	# tinggi area antrean dihitung dari SEMUA proses agar garis waktu tidak melompat
	var fx := 30.0
	var fy := _tray_y
	for p in procs:
		var fw: float = p["burst"] * unit_w
		if fx + fw > size.x - 30.0 and fx > 30.0:
			fx = 30.0
			fy += BLOCK_H + 22.0
		fx += fw + 12.0
	_tl_y = fy + BLOCK_H + 36.0 + 16.0 * maxf(0.0, float(procs.size() - 1))
	# posisi antrean (baris, membungkus bila penuh)
	var x := 30.0
	var y := _tray_y
	for n in tray:
		var p := _proc(n)
		var w: float = p["burst"] * unit_w
		if x + w > size.x - 30.0 and x > 30.0:
			x = 30.0
			y += BLOCK_H + 22.0
		p["tgt"] = Vector2(x, y)
		x += w + 12.0
	for n in line:
		var p := _proc(n)
		p["tgt"] = Vector2(_x0 + _sched[n]["start"] * unit_w, _tl_y)
	if snap:
		for p in procs:
			p["cur"] = p["tgt"]
	queue_redraw()

func _clear() -> void:
	if done or _running:
		return
	line.clear()
	tray = procs.map(func(p): return p["n"])
	_place()

func _run() -> void:
	if done or _running:
		return
	if line.size() < procs.size():
		flash("Masukkan semua proses ke garis waktu CPU dulu.", false, 2.0)
		return
	_running = true
	_run_t = 0.0
	_run_len = maxf(1.2, float(_sched["_end"]) * 0.35)

func _evaluate() -> void:
	_running = false
	var ok := false
	if by_metric:
		var best := _avg_for(order_ok)
		ok = float(_sched["_avg"]) <= best + 0.0001
	else:
		ok = line == order_ok
	if ok:
		win("Urutan tepat! Waktu tunggu rata-rata = %.1f" % float(_sched["_avg"]))
	else:
		fail("Urutan ini belum yang paling sesuai aturan. Rata-rata tunggu = %.1f. Coba susun ulang." % float(_sched["_avg"]))
		_run_t = 0.0

func _avg_for(order: Array) -> float:
	var saved := line
	line = order
	var s := _schedule()
	line = saved
	return float(s["_avg"])

func _tick(delta: float) -> bool:
	var moving := false
	for p in procs:
		var d: Vector2 = p["tgt"] - p["cur"]
		if d.length() > 0.5:
			p["cur"] = p["cur"] + d * minf(1.0, delta * 16.0)
			moving = true
		else:
			p["cur"] = p["tgt"]
	if _running:
		_run_t += delta
		if _run_t >= _run_len:
			_run_t = _run_len
			_evaluate()
		return true
	return moving

# ---------- input ----------
func _gui_input(e: InputEvent) -> void:
	if done or _running:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = e.position
		for p in procs:
			var r := Rect2(p["cur"], Vector2(p["burst"] * unit_w, BLOCK_H))
			if r.has_point(pos):
				if tray.has(p["n"]):
					tray.erase(p["n"])
					line.append(p["n"])
				else:
					line.erase(p["n"])
					tray.append(p["n"])
				_place()
				accept_event()
				queue_redraw()
				return

# ---------- gambar ----------
func _draw() -> void:
	var off := shake_offset()
	box(Rect2(Vector2.ZERO, size), wood_dark, wood, 14, 3)
	draw_set_transform(off, 0.0, Vector2.ONE)
	txt(Vector2(28, 38), title, 24, accent)
	wrap_txt(Vector2(28, 62), goal, 16, Color(1, 1, 1, 0.8), size.x - 56)
	txt(Vector2(30, _tray_y - 12), "ANTREAN SIAP (klik proses untuk menjalankannya di CPU)", 13, Color(1, 1, 1, 0.6))
	_draw_timeline()
	_draw_waits()
	for p in procs:
		_draw_block(p)
	_draw_metrics()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_feedback_bar()

func _draw_timeline() -> void:
	var total := _total_units()
	var w := total * unit_w
	var r := Rect2(_x0 - 6, _tl_y - 6, w + 12, BLOCK_H + 12)
	box(r, Color(0, 0, 0, 0.35), muted, 8, 2)
	# kotak CPU
	var cpu := Rect2(26, _tl_y - 6, 58, BLOCK_H + 12)
	box(cpu, wood, ink, 8, 2)
	txt_center(cpu, "CPU", 17, Color.WHITE)
	# sumbu waktu
	var ay := _tl_y + BLOCK_H + 18.0
	draw_line(Vector2(_x0, ay - 8), Vector2(_x0 + w, ay - 8), muted, 2.0)
	for t in total + 1:
		var tx := _x0 + t * unit_w
		draw_line(Vector2(tx, ay - 12), Vector2(tx, ay - 4), muted, 2.0)
		if unit_w >= 28.0 or t % 2 == 0:
			txt(Vector2(tx - 5, ay + 10), str(t), 12, Color(1, 1, 1, 0.65))
	# kepala pemutar saat berjalan
	if _running or (_run_t > 0.0):
		var frac := clampf(_run_t / _run_len, 0.0, 1.0)
		var px := _x0 + frac * float(_sched["_end"]) * unit_w
		draw_line(Vector2(px, _tl_y - 14), Vector2(px, _tl_y + BLOCK_H + 10), accent, 3.0)
		draw_circle(Vector2(px, _tl_y - 16), 6, accent)

func _draw_waits() -> void:
	var row := 0
	for n in line:
		var st: Dictionary = _sched[n]
		var p := _proc(n)
		if st["wait"] > 0:
			var x0: float = _x0 + p["arrive"] * unit_w
			var x1: float = _x0 + st["start"] * unit_w
			var r := Rect2(x0, _tl_y - 22.0 - row * 16.0, x1 - x0, 13)
			box(r, (p["color"] as Color).darkened(0.1), Color(1, 1, 1, 0.5), 4, 1)
			var label := "%s menunggu %d" % [n, st["wait"]]
			if _get_font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x > r.size.x:
				label = "%s %d" % [n, st["wait"]]
			txt_center(r, label, 11, ink)
			row += 1

func _draw_block(p: Dictionary) -> void:
	var r := Rect2(p["cur"], Vector2(p["burst"] * unit_w, BLOCK_H))
	var col: Color = p["color"]
	var on_line := line.has(p["n"])
	box(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0), 8, 0)
	box(r, col, ink, 8, 2)
	# bagian yang sudah dieksekusi saat animasi
	if _running or _run_t > 0.0:
		var frac := clampf(_run_t / _run_len, 0.0, 1.0)
		var cur_t := frac * float(_sched["_end"])
		var s: Dictionary = _sched.get(p["n"], {})
		if not s.is_empty() and cur_t > s["start"]:
			var prog := clampf((cur_t - s["start"]) / float(p["burst"]), 0.0, 1.0)
			box(Rect2(r.position, Vector2(r.size.x * prog, r.size.y)), Color(1, 1, 1, 0.35), Color(0, 0, 0, 0), 8, 0)
	txt_center(Rect2(r.position + Vector2(0, -6), Vector2(r.size.x, r.size.y)), p["n"], 17, ink)
	txt_center(Rect2(r.position + Vector2(0, 12), Vector2(r.size.x, r.size.y)), "%d dtk" % p["burst"], 12, ink)
	if not on_line and p["arrive"] > 0:
		txt(r.position + Vector2(0, BLOCK_H + 14), "tiba t=%d" % p["arrive"], 12, Color(1, 1, 1, 0.65))

func _draw_metrics() -> void:
	var y := _tl_y + BLOCK_H + 52.0
	var avg := float(_sched.get("_avg", 0.0))
	var txt_line := "Waktu tunggu rata-rata: %s" % ("%.1f" % avg if line.size() > 0 else "-")
	txt(Vector2(30, y), txt_line, 19, accent)
	var x := 30.0
	for n in line:
		var s: Dictionary = _sched[n]
		txt(Vector2(x, y + 24), "%s: %d" % [n, s["wait"]], 14, Color(1, 1, 1, 0.75))
		x += 80.0
