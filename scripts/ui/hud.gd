extends Control
## HUD: badge, uang, nama wilayah, dan petunjuk interaksi.
## Tidak ada level/XP: satu-satunya penanda progres adalah badge (Bab II 2.5).

signal open_map
signal open_menu
signal open_badges

var _lv: Label
var _badge_text: Button
var _map_title: Label
var _map_sub: Label
var _map_id := ""
var _progress: Label
var _prompt: Label
var _badges: HBoxContainer
var _coins: Label
var _lives: Label
var _obj_marker: Control
var _obj_arrow: Control
var _obj_label: Label
var _quest_panel: PanelContainer
var _quest_title: Label
var _quest_progress: Label

## Panah penunjuk arah ke tujuan berikutnya (objek/NPC yang belum selesai).
class ObjArrow extends Control:
	var ang := 0.0

	func _draw() -> void:
		var c := size * 0.5
		draw_set_transform(c, ang, Vector2.ONE)
		var pts := PackedVector2Array([
			Vector2(17, 0), Vector2(-9, -11), Vector2(-3, 0), Vector2(-9, 11)])
		draw_colored_polygon(pts, Color(1.0, 0.84, 0.36, 0.95))
		draw_polyline(PackedVector2Array([
			Vector2(17, 0), Vector2(-9, -11), Vector2(-3, 0), Vector2(-9, 11), Vector2(17, 0)]),
			Color(0.1, 0.12, 0.16, 0.9), 2.0)

const BADGE_ORDER := ["nature", "core", "cipher", "aqua"]
const BADGE_ICON := {
	"nature": "res://assets/ui/badge_nature.png",
	"core": "res://assets/ui/badge_core.png",
	"cipher": "res://assets/ui/badge_cipher.png",
	"aqua": "res://assets/ui/badge_aqua.png",
}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# ---- panel kiri atas
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", UiKit.ribbon_style())
	left.position = Vector2(18, 14)
	left.custom_minimum_size = Vector2(250, 0)
	add_child(left)
	var lv := UiKit.vbox(4)
	left.add_child(lv)
	var row := UiKit.hbox(10)
	lv.add_child(row)
	_lv = UiKit.title("BADGE", 14, UiKit.ACCENT)
	row.add_child(_lv)
	# Angka badge dibuat bisa diklik: pemain sering bertanya "badge apa saja yang
	# ada dan bagaimana mendapatkannya". Tombol datar agar tampilannya tetap
	# seperti teks, hanya diberi tanda "›" sebagai petunjuk bisa dibuka.
	_badge_text = Button.new()
	_badge_text.text = "0 / %d  ›" % Content.badge_total()
	_badge_text.flat = true
	_badge_text.focus_mode = Control.FOCUS_NONE
	_badge_text.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_badge_text.add_theme_font_override("font", UiKit.body_font())
	_badge_text.add_theme_font_size_override("font_size", 14)
	_badge_text.add_theme_color_override("font_color", UiKit.GOLD)
	_badge_text.add_theme_color_override("font_hover_color", UiKit.ACCENT)
	_badge_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_badge_text.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_badge_text.pressed.connect(func(): open_badges.emit())
	row.add_child(_badge_text)

	_coins = UiKit.label("◆  Uang 0", 15, Color("f5d98d"))
	lv.add_child(_coins)
	_lives = UiKit.label("", 15, Color("f0927a"))
	lv.add_child(_lives)
	for lb in [_coins, _lives]:
		(lb as Label).add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.9))
		(lb as Label).add_theme_constant_override("outline_size", 4)
	_badge_text.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.02, 0.9))
	_badge_text.add_theme_constant_override("outline_size", 4)

	# ---- judul peta (tengah atas)
	var center := VBoxContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	center.offset_top = 12
	center.alignment = BoxContainer.ALIGNMENT_BEGIN
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_map_title = UiKit.title("KOTA UNGGUL", 13, UiKit.TEXT)
	_map_title.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.04, 0.95))
	_map_title.add_theme_constant_override("outline_size", 5)
	_map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_map_title)
	_map_sub = UiKit.label("", 13, UiKit.MUTED)
	_map_sub.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.04, 0.9))
	_map_sub.add_theme_constant_override("outline_size", 5)
	_map_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_map_sub)

	# ---- badge kanan atas
	var right := PanelContainer.new()
	right.add_theme_stylebox_override("panel", UiKit.ribbon_style())
	right.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	right.offset_left = -250
	right.offset_right = -18
	right.offset_top = 14
	add_child(right)
	_badges = UiKit.hbox(6)
	right.add_child(_badges)
	for b in BADGE_ORDER:
		var t := TextureRect.new()
		t.texture = load(BADGE_ICON[b])
		t.custom_minimum_size = Vector2(30, 30)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.modulate = Color(1, 1, 1, 0.16)
		t.tooltip_text = b
		_badges.add_child(t)

	# ---- misi aktif, tepat di bawah badge
	_quest_panel = PanelContainer.new()
	_quest_panel.add_theme_stylebox_override("panel", UiKit.panel_style(Color("16241b"), UiKit.GOLD, 3, 2, false))
	_quest_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_quest_panel.offset_left = -300
	_quest_panel.offset_right = -18
	_quest_panel.offset_top = 66
	_quest_panel.custom_minimum_size = Vector2(282, 88)
	add_child(_quest_panel)
	var quest_box := UiKit.vbox(3)
	_quest_panel.add_child(quest_box)
	quest_box.add_child(UiKit.kicker("MISI AKTIF", UiKit.GOLD, 10))
	_quest_title = UiKit.label("", 14, UiKit.TEXT, 250)
	_quest_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_box.add_child(_quest_title)
	_quest_progress = UiKit.label("", 12, UiKit.MUTED)
	quest_box.add_child(_quest_progress)

	# ---- petunjuk interaksi
	_prompt = UiKit.label("", 16, UiKit.GOLD)
	_prompt.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.04, 0.95))
	_prompt.add_theme_constant_override("outline_size", 6)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_prompt.offset_top = -54
	_prompt.offset_bottom = -24
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_prompt)

	# ---- panah penunjuk tujuan
	_obj_marker = Control.new()
	_obj_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obj_marker.visible = false
	add_child(_obj_marker)
	_obj_arrow = ObjArrow.new()
	_obj_arrow.size = Vector2(40, 40)
	_obj_arrow.position = Vector2(-20, -20)
	_obj_arrow.pivot_offset = Vector2(20, 20)
	_obj_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obj_marker.add_child(_obj_arrow)
	_obj_label = UiKit.label("", 14, UiKit.GOLD)
	_obj_label.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.04, 0.95))
	_obj_label.add_theme_constant_override("outline_size", 5)
	_obj_marker.add_child(_obj_label)

	# ---- tombol kanan bawah
	var btns := UiKit.hbox(8)
	btns.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	btns.offset_left = -300
	btns.offset_top = -68
	btns.offset_right = -16
	btns.offset_bottom = -14
	add_child(btns)
	# Tombol "Suara" dihapus: pengaturan bunyi kini ada di layar jeda
	# (penggeser Musik & Efek Suara) supaya HUD tidak penuh tombol.
	var b1 := UiKit.button("Peta  [M]", 13)
	b1.pressed.connect(func(): open_map.emit())
	btns.add_child(b1)
	var b2 := UiKit.button("Menu  [Esc]", 13, UiKit.MUTED)
	b2.pressed.connect(func(): open_menu.emit())
	btns.add_child(b2)

	Game.progress_changed.connect(refresh)
	Game.challenge_completed.connect(func(_id: String): refresh())
	Game.badge_earned.connect(func(_id, _n): refresh())
	Game.prompt_changed.connect(_on_prompt)
	Game.coins_changed.connect(func(_c: int): refresh())
	refresh()

## Menampilkan panah ke tujuan berikutnya; sembunyi bila sudah dekat.
func set_objective(target: Vector2, player: Vector2, txt: String) -> void:
	if _obj_marker == null:
		return
	var d := target - player
	if d.length() < 150.0:
		_obj_marker.visible = false
		return
	_obj_marker.visible = true
	var vp := get_viewport_rect().size
	var center := vp * 0.5
	var dir := d.normalized()
	var p := center + Vector2(dir.x * (center.x - 150.0), dir.y * (center.y - 120.0))
	p.x = clamp(p.x, 120.0, vp.x - 120.0)
	p.y = clamp(p.y, 150.0, vp.y - 120.0)
	_obj_marker.position = p
	_obj_arrow.set("ang", dir.angle())
	_obj_arrow.queue_redraw()
	_obj_label.text = "%s · %d m" % [txt, int(d.length() / 48.0)]
	_obj_label.reset_size()
	_obj_label.position = Vector2(-_obj_label.size.x * 0.5, 24.0)

func _on_prompt(text: String) -> void:
	_prompt.text = text

func set_map(m: Dictionary) -> void:
	_map_id = str(m["id"])
	_map_title.text = str(m.get("name", "")).to_upper()
	_progress = null
	refresh()

func refresh() -> void:
	var total := Game.map_total(_map_id) if _map_id != "" else 0
	if _map_id != "":
		var mm := Content.map_by_id(_map_id)
		var mat := str(mm.get("material", ""))
		_map_sub.text = ("%s  ·  %d/%d tantangan" % [mat, Game.map_done(_map_id), total]) if total > 0 else mat
	_badge_text.text = "%d / %d  ›" % [Game.badges.size(), BADGE_ORDER.size()]
	_coins.text = "◆  Uang %d" % Game.coins
	_lives.visible = total > 0
	if total > 0:
		_lives.text = "Nyawa %d/%d" % [Game.lives_left(_map_id), Content.LIVES_PER_MAP]
	_refresh_quest()

	for i in range(_badges.get_child_count()):
		var id: String = BADGE_ORDER[i]
		var t: TextureRect = _badges.get_child(i)
		t.modulate = Color(1, 1, 1, 1) if Game.has_badge(id) else Color(1, 1, 1, 0.16)

func _refresh_quest() -> void:
	if _quest_panel == null or _map_id == "":
		return
	var m := Content.map_by_id(_map_id)
	var challenges: Array = m.get("challenges", [])
	var next := -1
	for i in range(challenges.size()):
		if not Game.done.has(str(challenges[i].get("id", ""))):
			next = i
			break
	if next < 0:
		_quest_panel.visible = false
		return
	var ch: Dictionary = challenges[next]
	_quest_panel.visible = true
	_quest_title.text = str(ch.get("title", "Misi berikutnya"))
	var type_labels := {
		"db_key": "KUNCI UTAMA",
		"relation": "RELASI TABEL",
		"db_rescue": "CEK DATA",
		"db_valve": "KATUP POMPA",
		"os_state": "RUANG PROSES",
		"os_memory": "SLOT RAM",
		"os_deadlock": "ANTI-MACET",
		"os_conveyor": "BAN CPU",
		"cr_rune": "GERBANG XOR",
		"cr_totem": "VIGENERE",
		"cr_vault": "INTI RSA",
		"cr_hash": "AUDIT KRIPTO",
		"iot_bench": "RAKIT PCB",
		"iot_calib": "KALIBRASI ADC",
		"iot_edge": "KATUP EDGE",
		"iot_mqtt": "ROUTER MQTT",
		"iot_dash": "DASBOR IOT",
		"src_sql": "PILAR SQL",
		"src_os": "INTI KERNEL",
		"src_crypto": "ALTAR SANDI",
		"src_nexus": "SINTESIS AKHIR",
		"wheel": "CAKRAM SANDI",
		"scheduler": "JADWAL CPU",
		"wire": "RAKIT KABEL",
	}
	var raw_t := str(ch.get("type", "puzzle"))
	_quest_progress.text = "Misi %d/%d  ·  %s" % [next + 1, challenges.size(), String(type_labels.get(raw_t, raw_t.to_upper()))]

func set_quest_exploration_visible(is_visible: bool) -> void:
	if _quest_panel != null and _quest_panel.visible:
		_quest_panel.visible = is_visible
