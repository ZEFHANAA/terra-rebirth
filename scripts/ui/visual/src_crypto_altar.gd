class_name SourceCryptoAltarPuzzle
extends VisualPuzzle
## Puzzle 3 The Source (Altar Kriptografi): Dekoder Parameter Kunci & Sabuk Protokol.
## Pemain membaca petunjuk sandi pada prasasti atas, menyetel nilai parameter kunci
## memakai kenop [-] / [+] di kiri, serta memilih protokol pengaman yang tepat di kanan.

const TEX_CRYPTO := preload("res://assets/ui/source/icon_crypto.png")

var title_text: String = "Altar Sandi · Dekoder & Protokol"
var goal_text: String = ""
var clue_top: String = ""
var clue_sub: String = ""

var dial_label: String = "NILAI KUNCI"
var dial_unit: String = ""
var min_val: int = 1
var max_val: int = 10
var step_val: int = 1
var start_val: int = 1
var ans_val: int = 3

var proto_question: String = ""
var proto_opts: Array = []
var ans_proto: int = 0
var explain_text: String = ""

var cur_val: int = 1
var dial_touched: bool = false
var pick_proto: int = -1

var _minus_rect := Rect2()
var _plus_rect := Rect2()
var _proto_rects: Array[Rect2] = []

var _b_reset: Button
var _b_check: Button


func _ready() -> void:
	_b_reset = make_button("Reset Altar", _reset_altar, false)
	_b_check = make_button("Buka Segel Altar!", _check_altar, true)
	resized.connect(_layout)
	_layout()


func setup(data: Dictionary) -> void:
	title_text = String(data.get("title", "Altar Sandi · Dekoder & Protokol"))
	goal_text = String(data.get("goal", ""))
	clue_top = String(data.get("clue_top", ""))
	clue_sub = String(data.get("clue_sub", ""))
	dial_label = String(data.get("dial_label", "NILAI KUNCI"))
	dial_unit = String(data.get("dial_unit", ""))
	min_val = int(data.get("min_val", 1))
	max_val = int(data.get("max_val", 10))
	step_val = maxi(1, int(data.get("step_val", 1)))
	start_val = int(data.get("start_val", min_val))
	ans_val = int(data.get("ans_val", min_val))
	proto_question = String(data.get("proto_question", ""))
	proto_opts = data.get("proto_opts", [])
	ans_proto = int(data.get("ans_proto", 0))
	explain_text = String(data.get("explain", ""))

	cur_val = start_val
	dial_touched = false
	pick_proto = -1
	done = false
	_layout()
	queue_redraw()


func _reset_altar() -> void:
	if done:
		return
	cur_val = start_val
	dial_touched = false
	pick_proto = -1
	queue_redraw()


func _layout() -> void:
	if _b_check == null:
		return
	_b_reset.position = Vector2(size.x - 392, size.y - 102)
	_b_reset.size = Vector2(146, 40)
	_b_check.position = Vector2(size.x - 234, size.y - 102)
	_b_check.size = Vector2(212, 40)

	_minus_rect = Rect2(44, 242, 66, 54)
	_plus_rect = Rect2(288, 242, 66, 54)

	_proto_rects.clear()
	var rx: float = 390.0
	var rw: float = maxf(320.0, size.x - rx - 22.0)
	for i in range(proto_opts.size()):
		_proto_rects.append(Rect2(rx + 14.0, 232.0 + float(i) * 52.0, rw - 28.0, 44.0))


func _fmt_val() -> String:
	if dial_unit.is_empty():
		return str(cur_val)
	return "%d %s" % [cur_val, dial_unit]


func _check_altar() -> void:
	if done:
		return
	if not dial_touched:
		flash("Setel kenop angka [ - ] / [ + ] pada panel kiri terlebih dahulu!", false, 2.2)
		return
	if pick_proto < 0:
		flash("Pilih salah satu protokol keamanan pada panel kanan terlebih dahulu!", false, 2.2)
		return
	var val_ok: bool = (cur_val == ans_val)
	var proto_ok: bool = (pick_proto == ans_proto)
	if val_ok and proto_ok:
		win("Segel Altar Terbuka! " + explain_text)
	elif not val_ok and proto_ok:
		fail("Pilihan protokol di kanan sudah benar, tetapi nilai '%s' (%s) belum sesuai perhitungan!" % [dial_label, _fmt_val()])
	elif val_ok and not proto_ok:
		fail("Nilai '%s' (%s) sudah tepat, tetapi pilihan protokol keamanan di kanan belum benar!" % [dial_label, _fmt_val()])
	else:
		fail("Perhitungan angka kunci maupun pilihan protokol keamanan belum tepat. Periksa kembali petunjuk prasasti!")


func _gui_input(e: InputEvent) -> void:
	if done:
		return
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	if not mb.pressed:
		return
	if _minus_rect.has_point(mb.position):
		cur_val = maxi(min_val, cur_val - step_val)
		dial_touched = true
		queue_redraw()
		accept_event()
		return
	if _plus_rect.has_point(mb.position):
		cur_val = mini(max_val, cur_val + step_val)
		dial_touched = true
		queue_redraw()
		accept_event()
		return
	for i in range(_proto_rects.size()):
		if _proto_rects[i].has_point(mb.position):
			pick_proto = i
			queue_redraw()
			accept_event()
			return


func _draw() -> void:
	var off := shake_offset()
	var outer := Rect2(off + Vector2(8, 4), size - Vector2(16, 56))
	box(outer, Color("130f1e"), Color("6c4fa3"), 14, 2)

	var icon_box := Rect2(off + Vector2(22, 13), Vector2(38, 38))
	box(icon_box, Color("221936"), accent, 8, 2)
	if TEX_CRYPTO != null:
		draw_texture_rect(TEX_CRYPTO, Rect2(icon_box.position + Vector2(5, 5), Vector2(28, 28)), false)
	txt(off + Vector2(70, 32), title_text, 18, accent)
	txt(off + Vector2(70, 50), goal_text, 12, Color("dfd5f5"))

	# Pita Prasasti Petunjuk Kriptografi di Atas
	var banner := Rect2(off + Vector2(22, 64), Vector2(size.x - 44, 72))
	box(banner, Color("1e1630"), Color("8664c7"), 11, 2)
	txt_center(Rect2(banner.position.x + 12, banner.position.y + 8, banner.size.x - 24, 28), clue_top, 16, Color("ffe082"))
	txt_center(Rect2(banner.position.x + 12, banner.position.y + 38, banner.size.x - 24, 26), clue_sub, 12, Color("dcd2f5"))

	# Panel Kiri: Kenop Nilai Kunci / Parameter Kriptografi
	var lp := Rect2(off + Vector2(22, 146), Vector2(354, 242))
	box(lp, Color("1a1429"), Color("563f82"), 11, 1)
	txt(lp.position + Vector2(16, 25), "1. SETEL NILAI PARAMETER KUNCI", 13, Color("66dff8"))
	txt_center(Rect2(lp.position.x + 12, lp.position.y + 48, lp.size.x - 24, 24), dial_label, 14, Color("e6defa"))

	var mr := Rect2(_minus_rect.position + off, _minus_rect.size)
	var pr := Rect2(_plus_rect.position + off, _plus_rect.size)
	var disp_r := Rect2(mr.end.x + 12, mr.position.y, pr.position.x - mr.end.x - 24, mr.size.y)

	box(mr, Color("2a2042"), Color("7e5ec2"), 9, 1)
	box(pr, Color("2a2042"), Color("7e5ec2"), 9, 1)
	txt_center(mr, "- %d" % step_val, 16, Color.WHITE)
	txt_center(pr, "+ %d" % step_val, 16, Color.WHITE)

	box(disp_r, Color("0b0812"), accent if dial_touched else Color("5c4885"), 10, 2)
	txt_center(disp_r, _fmt_val(), 22, Color("ffe082") if dial_touched else Color("8c7dad"))

	var range_note: String = "Rentang: %d s/d %d  (langkah %d)" % [min_val, max_val, step_val]
	txt_center(Rect2(lp.position.x + 12, lp.position.y + 168, lp.size.x - 24, 22), range_note, 12, Color("a99bc9"))
	txt_center(Rect2(lp.position.x + 12, lp.position.y + 194, lp.size.x - 24, 22),
		"Status: Siap diuji" if dial_touched else "Klik tombol [-] atau [+] untuk mengunci angka",
		12, Color("8ef0c0") if dial_touched else Color("d9b978"))

	# Panel Kanan: Pilihan Protokol Keamanan
	var rp := Rect2(off + Vector2(390, 146), Vector2(size.x - 412, 242))
	box(rp, Color("1a1429"), Color("563f82"), 11, 1)
	txt(rp.position + Vector2(16, 25), "2. PILIH PROTOKOL KEAMANAN", 13, Color("ffe082"))

	var qb := Rect2(rp.position + Vector2(14, 34), Vector2(rp.size.x - 28, 44))
	box(qb, Color("110c1c"), Color("49376e"), 8, 1)
	wrap_txt(qb.position + Vector2(10, 17), proto_question, 12, Color("ece5fc"), qb.size.x - 20.0)

	for i in range(_proto_rects.size()):
		var cr := Rect2(_proto_rects[i].position + off, _proto_rects[i].size)
		var is_sel: bool = (i == pick_proto)
		box(cr, Color("33234f") if is_sel else Color("211934"), accent if is_sel else Color("49376e"), 8, 2 if is_sel else 1)
		draw_circle(cr.position + Vector2(18, cr.size.y * 0.5), 6.0, accent if is_sel else Color("49376e"))
		wrap_txt(cr.position + Vector2(34, 17), String(proto_opts[i]), 12, Color.WHITE if is_sel else Color("dbd2f2"), cr.size.x - 44.0)

	txt(off + Vector2(24, size.y - 76), "Setel nilai parameter kunci di kiri DAN pilih protokol pengaman di kanan.", 12, Color("b8abd9"))
	draw_feedback_bar()
