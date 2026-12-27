class_name IoTWorkbenchPuzzle
extends VisualPuzzle
## Puzzle 1 Danau Citra (Stasiun Perakitan IoT): Perakitan Perangkat 2-Tahap Bersih.
## Menggabungkan sensasi merakit perangkat keras sungguhan dengan UI yang lega & intuitif:
##   - LANGKAH 1/2 (Pasang Komponen): Pilih 4 komponen pemantau air dari 6 barang di meja
##     (abaikan 2 pengecoh) ke 4 ruang rangka alat.
##   - LANGKAH 2/2 (Sambung Kabel): Layar penuh menampilkan 4 modul besar dengan lorong
##     kabel lebar di tengah — klik 1 pin dan kabel berwarna langsung mengikuti kursor
##     mouse menuju pin tujuan!

const TEX_BENCH := preload("res://assets/ui/danau/icon_bench.png")
const TEX_POWER := preload("res://assets/ui/danau/icon_power.png")
const TEX_BOARD := preload("res://assets/ui/danau/icon_board.png")
const TEX_SENSOR := preload("res://assets/ui/danau/icon_sensor.png")
const TEX_MCU := preload("res://assets/ui/danau/icon_mcu.png")

const PART_META := {
	"daya": {"name": "Sumber Daya", "sub": "Listrik & Baterai", "col": "7be082", "core": true},
	"papan": {"name": "Papan & Jumper", "sub": "Penghubung Jalur", "col": "f2c14e", "core": true},
	"sensor": {"name": "Sensor pH Air", "sub": "Pembaca pH Air", "col": "55d6f2", "core": true},
	"mcu": {"name": "Mikrokontroler WiFi", "sub": "Otak & Pemancar", "col": "b992f8", "core": true},
	# Komponen pengecoh di meja bengkel Inventor
	"kipas": {"name": "Kipas Pendingin", "sub": "Hembusan Udara", "col": "8da8b8", "core": false},
	"buzzer": {"name": "Sirine Buzzer", "sub": "Pengeras Suara", "col": "e08b6b", "core": false},
	"led_hias": {"name": "Lampu Taman LED", "sub": "Penerangan Hias", "col": "e6a4c4", "core": false},
	"motor": {"name": "Motor Roda DC", "sub": "Penggerak Roda", "col": "9eb582", "core": false},
	"layar_tv": {"name": "Panel Monitor Besar", "sub": "Layar Ruangan", "col": "88a2d6", "core": false},
	"pemanas": {"name": "Elemen Pemanas", "sub": "Pendidih Cairan", "col": "e37868", "core": false},
}

var title_text: String = "Perakitan Perangkat Pemantau IoT"
var step1_hint: String = "Pilih 4 komponen inti pemantau air (abaikan 2 pengecoh) ke ruang yang sesuai!"
var wire_goal: String = "Sambung 4 kabel sesuai petunjuk di atas!"
var slots_cfg: Array = []
var decoys_cfg: Array = ["kipas", "buzzer"]
var pins_cfg: Array = []
var expected_wires: Array = []

var phase: int = 1   # 1 = Pasang Komponen, 2 = Sambung Kabel
var tray_items: Array[String] = []
var mounted: Array[String] = ["", "", "", ""]
var active_slot: int = 0

var active_pin: String = ""
var mouse_pos: Vector2 = Vector2.ZERO
var user_wires: Array = []      # Array of [id_a, id_b] (sorted pair)
var booted: bool = false
var _anim_t: float = 0.0

var _slot_rects: Array[Rect2] = []
var _tray_rects: Array[Rect2] = []
var _mod_rects: Dictionary = {} # mod_id -> Rect2
var _pin_pos: Dictionary = {}   # pin_id -> Vector2 (titik lingkaran solder)
var _pin_pill: Dictionary = {}  # pin_id -> Rect2 (kotak label klik)

var _b_reset: Button
var _b_action: Button


func _ready() -> void:
	_b_reset = make_button("Reset", _on_reset, false)
	_b_action = make_button("Lanjut Pasang Kabel ->", _on_primary_action, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Perakitan Perangkat Pemantau IoT"))
	step1_hint = String(data.get("step1_hint", "Pilih 4 komponen inti pemantau air ke ruang yang sesuai!"))
	wire_goal = String(data.get("wire_goal", "Tarik 4 kabel antar-pin komponen!"))
	slots_cfg = data.get("slots", [])
	decoys_cfg = data.get("decoys", ["kipas", "buzzer"])
	pins_cfg = data.get("pins", [])
	expected_wires = data.get("wires", [])

	tray_items = ["daya", "papan", "sensor", "mcu"]
	for dc in decoys_cfg:
		var dcs: String = String(dc)
		if PART_META.has(dcs) and not tray_items.has(dcs):
			tray_items.append(dcs)
	# Urutan tetap rapi namun tercampur antara komponen asli & pengecoh secara deterministik
	if tray_items.size() == 6:
		tray_items = [tray_items[0], tray_items[4], tray_items[1], tray_items[2], tray_items[5], tray_items[3]]

	phase = 1
	mounted = ["", "", "", ""]
	active_slot = 0
	active_pin = ""
	user_wires.clear()
	booted = false
	done = false
	_sync_buttons()
	_layout()
	queue_redraw()


func _tick(delta: float) -> bool:
	_anim_t += delta
	return active_pin != "" or booted or (phase == 2 and not user_wires.is_empty())


func _sync_buttons() -> void:
	if _b_action == null:
		return
	if phase == 1:
		_b_reset.text = "Lepas Semua"
		_b_action.text = "Kunci & Pasang Kabel ->"
	else:
		_b_reset.text = "Cabut Semua Kabel"
		_b_action.text = "Nyalakan & Uji Alat!"


func _tex_of(cid: String) -> Texture2D:
	match cid:
		"daya": return TEX_POWER
		"papan": return TEX_BOARD
		"sensor": return TEX_SENSOR
		"mcu": return TEX_MCU
		_: return null


func _norm_pair(a: String, b: String) -> Array[String]:
	if a < b:
		return [a, b]
	return [b, a]


func _has_wire(a: String, b: String) -> bool:
	var np := _norm_pair(a, b)
	for w in user_wires:
		var wa := w as Array
		if String(wa[0]) == np[0] and String(wa[1]) == np[1]:
			return true
	return false


func _remove_wires_at_pin(pid: String) -> bool:
	for idx in range(user_wires.size() - 1, -1, -1):
		var wa := user_wires[idx] as Array
		if String(wa[0]) == pid or String(wa[1]) == pid:
			user_wires.remove_at(idx)
			return true
	return false


func _pin_dict(pid: String) -> Dictionary:
	for p in pins_cfg:
		var pd := p as Dictionary
		if String(pd.get("id", "")) == pid:
			return pd
	return {}


func _wire_color(pid_a: String, pid_b: String = "") -> Color:
	var ka: String = String(_pin_dict(pid_a).get("kind", "sig"))
	var kb: String = String(_pin_dict(pid_b).get("kind", "")) if pid_b != "" else ""
	if ka == "pwr" or kb == "pwr":
		return Color("f26852")   # Merah = Tegangan Daya (+)
	if ka == "gnd" or kb == "gnd":
		return Color("a3b8c9")   # Abu-Perak = Ground (-)
	return Color("4fd8f5")       # Biru Sian = Sinyal Data


func _advance_empty_slot() -> void:
	for step in range(4):
		var idx: int = (active_slot + step) % 4
		if mounted[idx] == "":
			active_slot = idx
			return
	active_slot = -1


func _on_reset() -> void:
	if done:
		return
	if phase == 1:
		mounted = ["", "", "", ""]
		active_slot = 0
		flash("Semua komponen dikembalikan ke meja.", true, 1.3)
	else:
		active_pin = ""
		user_wires.clear()
		booted = false
		flash("Seluruh kabel jumper dicabut.", true, 1.3)
	queue_redraw()


func _layout() -> void:
	if _b_action == null:
		return
	_b_reset.position = Vector2(size.x - 436, size.y - 100)
	_b_reset.size = Vector2(168, 42)
	_b_action.position = Vector2(size.x - 256, size.y - 100)
	_b_action.size = Vector2(232, 42)

	# Layout Langkah 1: 4 Ruang Rangka + 6 Kartu Barang (3x2)
	_slot_rects.clear()
	_tray_rects.clear()
	var pad_x: float = 24.0
	var gap_s: float = 16.0
	var sw: float = (size.x - pad_x * 2.0 - gap_s * 3.0) / 4.0
	for i in range(4):
		_slot_rects.append(Rect2(pad_x + float(i) * (sw + gap_s), 74.0, sw, 156.0))

	var gap_tx: float = 14.0
	var gap_ty: float = 10.0
	var tw: float = (size.x - pad_x * 2.0 - gap_tx * 2.0) / 3.0
	for j in range(tray_items.size()):
		var col: int = j % 3
		var row: int = j / 3
		_tray_rects.append(Rect2(pad_x + float(col) * (tw + gap_tx), 262.0 + float(row) * (56.0 + gap_ty), tw, 56.0))

	# Layout Langkah 2: 4 Modul Besar di 4 Sudut + Lorong Kabel Tengah Lebar (204 px!)
	_mod_rects.clear()
	_pin_pos.clear()
	_pin_pill.clear()

	var mw: float = minf(312.0, (size.x - 250.0) * 0.5)
	var lx: float = 26.0
	var rx: float = size.x - 26.0 - mw
	_mod_rects["daya"] = Rect2(lx, 76.0, mw, 134.0)
	_mod_rects["papan"] = Rect2(lx, 240.0, mw, 142.0)
	_mod_rects["mcu"] = Rect2(rx, 76.0, mw, 162.0)
	_mod_rects["sensor"] = Rect2(rx, 256.0, mw, 126.0)

	var grouped: Dictionary = {"daya": [], "papan": [], "mcu": [], "sensor": []}
	for p in pins_cfg:
		var pd := p as Dictionary
		var m_id: String = String(pd.get("mod", "mcu"))
		if grouped.has(m_id):
			(grouped[m_id] as Array).append(pd)

	for m_key in grouped.keys():
		var m_str: String = String(m_key)
		var mr: Rect2 = _mod_rects[m_str]
		var arr: Array = grouped[m_str]
		if arr.is_empty():
			continue
		var is_left: bool = (m_str == "daya" or m_str == "papan")
		var top_pad: float = 16.0
		var usable_h: float = mr.size.y - top_pad * 2.0
		var step_h: float = usable_h / float(maxi(1, arr.size()))
		for idx in range(arr.size()):
			var pd2 := arr[idx] as Dictionary
			var pid: String = String(pd2.get("id", ""))
			var cy: float = mr.position.y + top_pad + step_h * (float(idx) + 0.5)
			var pill_w: float = 172.0
			if is_left:
				var pad_pt := Vector2(mr.end.x, cy)
				_pin_pos[pid] = pad_pt
				_pin_pill[pid] = Rect2(mr.end.x - pill_w - 12.0, cy - 15.0, pill_w + 18.0, 30.0)
			else:
				var pad_pt2 := Vector2(mr.position.x, cy)
				_pin_pos[pid] = pad_pt2
				_pin_pill[pid] = Rect2(mr.position.x - 6.0, cy - 15.0, pill_w + 18.0, 30.0)


func _on_primary_action() -> void:
	if done:
		return
	if phase == 1:
		_verify_step1()
	else:
		_verify_step2()


func _verify_step1() -> void:
	if mounted.has(""):
		var n_ok: int = 4 - mounted.count("")
		flash("Pasang 4 komponen ke seluruh ruang rangka terlebih dahulu (%d/4 terisi)!" % n_ok, false, 2.2)
		return

	# Cek apakah ada komponen pengecoh yang ikut dipasang
	for i in range(4):
		var cid: String = mounted[i]
		var meta: Dictionary = PART_META.get(cid, {})
		if not bool(meta.get("core", false)):
			active_slot = i
			queue_redraw()
			fail("'%s' adalah komponen pengecoh, bukan bagian dari perangkat pemantau pH air!" % String(meta.get("name", cid)))
			return

	# Cek kecocokan tiap ruang rangka
	for i in range(4):
		var sc := slots_cfg[i] as Dictionary
		var want: String = String(sc.get("ans", ""))
		if mounted[i] != want:
			active_slot = i
			queue_redraw()
			fail("%s belum tepat! Baca kembali fungsi yang diminta pada kotak tersebut." % String(sc.get("tag", "Ruang %d" % (i + 1))))
			return

	phase = 2
	_sync_buttons()
	_layout()
	flash("Komponen terpasang kokoh! Sekarang tarik %d kabel antar-pin sesuai petunjuk." % expected_wires.size(), true, 2.6)
	queue_redraw()


func _verify_step2() -> void:
	var need_n: int = expected_wires.size()
	if user_wires.size() < need_n:
		flash("Sambungkan %d kabel terlebih dahulu (%d/%d kabel terpasang)!" % [need_n, user_wires.size(), need_n], false, 2.2)
		return
	if user_wires.size() > need_n:
		flash("Terlalu banyak kabel (%d/%d)! Klik pin berlebih untuk mencabut kabel yang tidak perlu." % [user_wires.size(), need_n], false, 2.4)
		return

	# Cek bahaya korsleting langsung Daya (+) ke GND (-)
	for uw in user_wires:
		var uwa := uw as Array
		var k0: String = String(_pin_dict(String(uwa[0])).get("kind", ""))
		var k1: String = String(_pin_dict(String(uwa[1])).get("kind", ""))
		if (k0 == "pwr" and k1 == "gnd") or (k0 == "gnd" and k1 == "pwr"):
			fail("Bahaya Korsleting! Kamu menyambungkan kutub positif (+) langsung ke Ground (-)!")
			return

	for req in expected_wires:
		var ra := req as Array
		if not _has_wire(String(ra[0]), String(ra[1])):
			var la: String = String(_pin_dict(String(ra[0])).get("label", String(ra[0])))
			var lb: String = String(_pin_dict(String(ra[1])).get("label", String(ra[1])))
			fail("Masih ada jalur kabel yang keliru! Pastikan '%s' tersambung tepat sesuai petunjuk." % la if la != "" else lb)
			return

	booted = true
	active_pin = ""
	queue_redraw()
	win("Rangkaian Menyala Sempurna! Keempat stasiun pengujian di Danau Citra kini terbuka!")


func _hit_pin_at(pos: Vector2) -> String:
	for pid_k in _pin_pos.keys():
		var pid: String = String(pid_k)
		if (_pin_pos[pid] as Vector2).distance_to(pos) <= 18.0:
			return pid
	for pid_k2 in _pin_pill.keys():
		var pid2: String = String(pid_k2)
		if (_pin_pill[pid2] as Rect2).has_point(pos):
			return pid2
	return ""


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if e is InputEventMouseMotion:
		mouse_pos = (e as InputEventMouseMotion).position
		if active_pin != "":
			queue_redraw()
		return

	if not (e is InputEventMouseButton):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return

	if mb.button_index == MOUSE_BUTTON_RIGHT:
		if active_pin != "":
			active_pin = ""
			queue_redraw()
			accept_event()
		return

	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	mouse_pos = mb.position

	if phase == 1:
		for i in range(_slot_rects.size()):
			if _slot_rects[i].has_point(mb.position):
				if mounted[i] != "":
					mounted[i] = ""
				active_slot = i
				queue_redraw()
				accept_event()
				return
		for j in range(_tray_rects.size()):
			if _tray_rects[j].has_point(mb.position):
				var cid: String = tray_items[j]
				var prev: int = mounted.find(cid)
				if prev >= 0 and active_slot < 0:
					mounted[prev] = ""
					active_slot = prev
					queue_redraw()
					accept_event()
					return
				if prev >= 0:
					mounted[prev] = ""
				var target: int = active_slot
				if target < 0 or target >= 4:
					_advance_empty_slot()
					target = active_slot
				if target >= 0 and target < 4:
					mounted[target] = cid
					_advance_empty_slot()
				queue_redraw()
				accept_event()
				return
	else:
		var hit_pid: String = _hit_pin_at(mb.position)
		if hit_pid == "":
			if active_pin != "":
				active_pin = ""
				queue_redraw()
				accept_event()
			return

		if active_pin == "":
			# Jika belum sedang memegang kabel dan pin ini sudah punya kabel -> cabut kabel terakhirnya,
			# KECUALI bila pemain mengklik pin untuk mulai menarik cabang baru? Supaya sangat intuitif:
			# klik pertama selalu mulai menarik kabel dari pin tersebut; jika diklik lagi pada pin yang sama -> cabut kabel di pin itu!
			active_pin = hit_pid
			queue_redraw()
			accept_event()
			return

		if active_pin == hit_pid:
			# Klik dua kali pada pin yang sama = cabut kabel yang menempel di pin tersebut
			_remove_wires_at_pin(hit_pid)
			active_pin = ""
			queue_redraw()
			accept_event()
			return

		# Pasang atau lepas pasangan kabel (active_pin <-> hit_pid)
		if _has_wire(active_pin, hit_pid):
			var np := _norm_pair(active_pin, hit_pid)
			for idx in range(user_wires.size() - 1, -1, -1):
				var wa := user_wires[idx] as Array
				if String(wa[0]) == np[0] and String(wa[1]) == np[1]:
					user_wires.remove_at(idx)
		else:
			if user_wires.size() >= expected_wires.size():
				flash("Sudah %d kabel terpasang! Klik dua kali sebuah pin bila ingin mencabut kabel lama." % expected_wires.size(), false, 2.0)
				active_pin = ""
				queue_redraw()
				accept_event()
				return
			user_wires.append(_norm_pair(active_pin, hit_pid))
		active_pin = ""
		queue_redraw()
		accept_event()


func _draw_decoy_glyph(cid: String, r: Rect2, col: Color) -> void:
	var c := r.get_center()
	box(r, Color("14242c"), col.darkened(0.25), 8, 1)
	match cid:
		"kipas":
			draw_arc(c, 13.0, 0.0, TAU, 24, col, 2.0)
			for k in range(3):
				var a: float = TAU * float(k) / 3.0
				draw_line(c, c + Vector2(cos(a), sin(a)) * 10.0, col, 3.0)
			draw_circle(c, 3.0, Color.WHITE)
		"buzzer":
			draw_polygon(PackedVector2Array([c + Vector2(-10, -5), c + Vector2(-3, -5), c + Vector2(5, -11), c + Vector2(5, 11), c + Vector2(-3, 5), c + Vector2(-10, 5)]), PackedColorArray([col]))
			draw_arc(c + Vector2(4, 0), 9.0, -0.7, 0.7, 12, Color.WHITE, 2.0)
		"led_hias":
			draw_circle(c + Vector2(0, -3), 8.0, col)
			draw_rect(Rect2(c + Vector2(-5, 5), Vector2(10, 6)), Color("c8d6e0"), true)
		"motor":
			draw_circle(c, 11.0, col.darkened(0.2))
			draw_arc(c, 11.0, 0.0, TAU, 20, col, 2.0)
			draw_circle(c, 4.0, Color.WHITE)
		"layar_tv":
			draw_rect(Rect2(c + Vector2(-13, -9), Vector2(26, 16)), col, false, 2.0)
			draw_line(c + Vector2(-6, 10), c + Vector2(6, 10), col, 2.0)
		_:
			for k in range(-8, 12, 6):
				draw_line(c + Vector2(float(k), 9), c + Vector2(float(k), -9), col, 2.5)


func _draw_part_icon(cid: String, r: Rect2, col: Color) -> void:
	var tx := _tex_of(cid)
	if tx != null:
		draw_texture_rect(tx, r, false)
	else:
		_draw_decoy_glyph(cid, r, col)


func _draw_routed_wire(pa: Vector2, pb: Vector2, col: Color, idx_offset: int, preview: bool = false) -> void:
	var pts: PackedVector2Array
	var same_left: bool = (pa.x < size.x * 0.5 and pb.x < size.x * 0.5 and absf(pa.x - pb.x) < 20.0)
	var same_right: bool = (pa.x > size.x * 0.5 and pb.x > size.x * 0.5 and absf(pa.x - pb.x) < 20.0)
	if preview:
		var mx_p: float = (pa.x + pb.x) * 0.5
		pts = PackedVector2Array([pa, Vector2(mx_p, pa.y), Vector2(mx_p, pb.y), pb])
	elif same_left:
		var lane_x: float = pa.x + 32.0 + float(idx_offset) * 14.0
		pts = PackedVector2Array([pa, Vector2(lane_x, pa.y), Vector2(lane_x, pb.y), pb])
	elif same_right:
		var lane_r: float = pa.x - 32.0 - float(idx_offset) * 14.0
		pts = PackedVector2Array([pa, Vector2(lane_r, pa.y), Vector2(lane_r, pb.y), pb])
	else:
		var mid_x: float = (pa.x + pb.x) * 0.5 + float(idx_offset - 1) * 14.0
		pts = PackedVector2Array([pa, Vector2(mid_x, pa.y), Vector2(mid_x, pb.y), pb])

	draw_polyline(pts, Color(0, 0, 0, 0.55), 7.0 if not preview else 5.0)
	draw_polyline(pts, col, 4.0 if not preview else 2.8)

	if booted and not preview and pts.size() >= 4:
		var t: float = fmod(_anim_t * 1.6 + float(idx_offset) * 0.25, 1.0)
		var seg_pt: Vector2 = pts[1].lerp(pts[2], t)
		draw_circle(seg_pt, 4.5, Color.WHITE)


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("0f1e25"), Color("438899"), 14, 2)

	# Header & Indikator Langkah
	var icon_box := Rect2(off + Vector2(24, 14), Vector2(38, 38))
	box(icon_box, Color("183842"), accent, 9, 2)
	if TEX_BENCH != null:
		draw_texture_rect(TEX_BENCH, Rect2(icon_box.position + Vector2(5, 5), Vector2(28, 28)), false)
	txt(off + Vector2(72, 32), title_text, 18, accent)

	var step_pill := Rect2(off + Vector2(size.x - 246, 14), Vector2(222, 30))
	if phase == 1:
		box(step_pill, Color("332915"), Color("ffd666"), 8, 1)
		txt_center(step_pill, "LANGKAH 1 / 2 · PASANG MODUL", 12, Color("ffe38c"))
		txt(off + Vector2(72, 52), step1_hint, 13, Color("d4eef5"))
	else:
		var w_cnt: int = user_wires.size()
		var w_need: int = expected_wires.size()
		box(step_pill, Color("153b2b") if booted else Color("16323d"), Color("6be696") if booted else Color("55d6f2"), 8, 1)
		txt_center(step_pill, "RANGKAIAN HIDUP!" if booted else ("LANGKAH 2 / 2 · KABEL (%d/%d)" % [w_cnt, w_need]), 12, Color("a6f7c2") if booted else Color("a6ecff"))
		txt(off + Vector2(72, 52), wire_goal, 12, Color("ffe596"))

	if phase == 1:
		_draw_phase1(off)
	else:
		_draw_phase2(off)

	draw_feedback_bar()


func _draw_phase1(off: Vector2) -> void:
	# 4 Ruang Rangka Alat IoT
	for i in range(_slot_rects.size()):
		var sr := Rect2(_slot_rects[i].position + off, _slot_rects[i].size)
		var sc: Dictionary = slots_cfg[i] if i < slots_cfg.size() else {}
		var tag_s: String = String(sc.get("tag", "RUANG %d" % (i + 1)))
		var clue_s: String = String(sc.get("clue", ""))
		var cid: String = mounted[i]
		var is_act: bool = (i == active_slot and cid == "")

		if cid == "":
			var bord := Color("ffe066") if is_act else Color("386170")
			box(sr, Color("17313c") if is_act else Color("13252d"), bord, 11, 3 if is_act else 2)
			var tp := Rect2(sr.position.x + 12, sr.position.y + 10, sr.size.x - 24, 24)
			box(tp, Color("2a3b2c") if is_act else Color("1a313b"), bord, 6, 1)
			txt_center(tp, tag_s, 12, Color("ffe88c") if is_act else Color("9cd6e6"))
			wrap_txt(sr.position + Vector2(12, 56), clue_s, 13, Color.WHITE, sr.size.x - 24.0)
			var fp := Rect2(sr.position.x + 12, sr.end.y - 34, sr.size.x - 24, 24)
			box(fp, Color(0, 0, 0, 0.22), Color(1, 1, 1, 0.12), 6, 1)
			txt_center(fp, "● Pilih Komponen" if is_act else "Kosong", 11, Color("ffe066") if is_act else Color("85aab8"))
		else:
			var meta: Dictionary = PART_META.get(cid, {})
			var mcol := Color(String(meta.get("col", "55d6f2")))
			box(sr, Color("173038"), mcol, 11, 2)
			txt_center(Rect2(sr.position.x + 6, sr.position.y + 6, sr.size.x - 12, 18), tag_s, 11, Color("b7e4f0"))
			_draw_part_icon(cid, Rect2(sr.position.x + (sr.size.x - 38.0) * 0.5, sr.position.y + 26, 38, 38), mcol)
			txt_center(Rect2(sr.position.x + 6, sr.position.y + 68, sr.size.x - 12, 22), String(meta.get("name", cid)), 14, Color.WHITE)
			wrap_txt(sr.position + Vector2(10, 106), clue_s, 11, Color("c8e3ec"), sr.size.x - 20.0)
			txt_center(Rect2(sr.position.x + 6, sr.end.y - 20, sr.size.x - 12, 16), "Klik untuk lepas", 10, mcol)

	txt(off + Vector2(26, 250), "BARANG DI MEJA BENGKEL (pilih 4 komponen pemantau air, abaikan 2 pengecoh):", 12, Color("9ce9ff"))

	for j in range(_tray_rects.size()):
		var tr := Rect2(_tray_rects[j].position + off, _tray_rects[j].size)
		var cid2: String = tray_items[j]
		var meta2: Dictionary = PART_META.get(cid2, {})
		var mcol2 := Color(String(meta2.get("col", "55d6f2")))
		var used: bool = mounted.has(cid2)
		box(tr, Color("111d22") if used else Color("182e38"), Color("2f4852") if used else mcol2, 9, 1 if used else 2)
		_draw_part_icon(cid2, Rect2(tr.position + Vector2(10, 9), Vector2(38, 38)), mcol2)
		txt(tr.position + Vector2(56, 25), String(meta2.get("name", "")), 14, Color("6e8b96") if used else Color.WHITE)
		txt(tr.position + Vector2(56, 44), "✓ Sudah di rangka" if used else String(meta2.get("sub", "")), 11, Color("6bd68c") if used else mcol2)

	txt(off + Vector2(24, size.y - 72), "Langkah 1: Pasang ke-4 komponen yang benar, lalu klik 'Kunci & Pasang Kabel ->'.", 12, Color("b2d9e6"))


func _draw_phase2(off: Vector2) -> void:
	# Latar Papan PCB Besar Penuh
	var board_r := Rect2(off + Vector2(18, 66), Vector2(size.x - 36, 324))
	box(board_r, Color("0b1f1a"), Color("2d755d"), 12, 2)

	# Jalur dekoratif halus di lorong tengah PCB
	var mid_x: float = off.x + size.x * 0.5
	draw_line(Vector2(mid_x, board_r.position.y + 12), Vector2(mid_x, board_r.end.y - 12), Color(1, 1, 1, 0.04), 2.0)

	# 4 Modul Besar di 4 Sudut Papan
	var titles := {
		"daya": "SUMBER DAYA",
		"papan": "PAPAN RANGKAIAN",
		"mcu": "MIKROKONTROLER WIFI",
		"sensor": "SENSOR pH AIR",
	}
	var subs := {
		"daya": "Baterai / USB",
		"papan": "Rel & Proteksi",
		"mcu": "Otak & Radio",
		"sensor": "Elektrode Air",
	}
	for m_key in ["daya", "papan", "mcu", "sensor"]:
		var mr := Rect2((_mod_rects[m_key] as Rect2).position + off, (_mod_rects[m_key] as Rect2).size)
		var meta: Dictionary = PART_META[m_key]
		var mcol: Color = Color("5ef29c") if booted else Color(String(meta.get("col", "55d6f2")))
		box(mr, Color("13262e"), mcol, 11, 2)

		var is_left: bool = (m_key == "daya" or m_key == "papan")
		var badge_x: float = mr.position.x + 12.0 if is_left else mr.end.x - 118.0
		_draw_part_icon(m_key, Rect2(badge_x + 30.0, mr.position.y + 16.0, 42.0, 42.0), mcol)
		txt_center(Rect2(badge_x - 6.0, mr.position.y + 64.0, 116.0, 20.0), String(titles[m_key]), 11, Color.WHITE)
		txt_center(Rect2(badge_x - 6.0, mr.position.y + 82.0, 116.0, 18.0), String(subs[m_key]), 10, mcol)

	# Gambar Pin-Pin di Tepi Dalam Tiap Modul
	for p in pins_cfg:
		var pd := p as Dictionary
		var pid: String = String(pd.get("id", ""))
		if not _pin_pos.has(pid):
			continue
		var pt: Vector2 = (_pin_pos[pid] as Vector2) + off
		var pr := Rect2((_pin_pill[pid] as Rect2).position + off, (_pin_pill[pid] as Rect2).size)
		var kind: String = String(pd.get("kind", "sig"))
		var pcol: Color = Color("f26852") if kind == "pwr" else (Color("a3b8c9") if kind == "gnd" else Color("55d6f2"))
		var is_sel: bool = (active_pin == pid)
		var has_w: bool = false
		for uw in user_wires:
			var uwa := uw as Array
			if String(uwa[0]) == pid or String(uwa[1]) == pid:
				has_w = true
				break

		box(pr, Color("264352") if is_sel else (Color("1a333f") if has_w else Color("162a33")),
			Color("ffe066") if is_sel else pcol, 7, 2 if (is_sel or has_w) else 1)
		txt_center(pr, String(pd.get("label", pid)), 12, Color("ffe88c") if is_sel else Color.WHITE)

		draw_circle(pt, 9.5 if is_sel else 8.0, Color("ffe066") if is_sel else pcol)
		draw_circle(pt, 3.8, Color("0b171c"))

	# Gambar Kabel yang Sudah Terpasang
	for w_i in range(user_wires.size()):
		var wa := user_wires[w_i] as Array
		var id_a: String = String(wa[0])
		var id_b: String = String(wa[1])
		if _pin_pos.has(id_a) and _pin_pos.has(id_b):
			var pa: Vector2 = (_pin_pos[id_a] as Vector2) + off
			var pb: Vector2 = (_pin_pos[id_b] as Vector2) + off
			_draw_routed_wire(pa, pb, _wire_color(id_a, id_b), w_i, false)

	# Gambar Kabel Live Mengikuti Kursor Mouse saat Pemain Sedang Menarik Kabel!
	if active_pin != "" and _pin_pos.has(active_pin):
		var p_start: Vector2 = (_pin_pos[active_pin] as Vector2) + off
		_draw_routed_wire(p_start, mouse_pos + off, Color("ffe066"), 0, true)
		draw_circle(mouse_pos + off, 5.0, Color("ffe066"))

	var tip_s: String = (
		"Sedang memegang kabel: klik Pin tujuan untuk menyambung (klik Pin yang sama = cabut kabel, klik kanan = batal)."
		if active_pin != "" else
		"Klik satu Pin untuk memegang kabel, lalu klik Pin tujuan. Klik 2× pada Pin untuk mencabut kabelnya."
	)
	txt(off + Vector2(24, size.y - 72), tip_s, 12, Color("ffe082") if active_pin != "" else Color("b2d9e6"))
