extends Node2D
## Membangun satu peta: latar, tabrakan, NPC, gerbang, dan pemain.

signal talk_to_npc(npc_id: String)
signal enter_portal
signal objective_changed(info: Dictionary)
signal inspect_object(obj_id: String)

const SPAWNS := Content.SPAWNS
const DESA_NPC_SPRITES := {
	"desa_anak_warga": "npc_anak_warga_sheet.png",
	"desa_nenek_warga": "npc_nenek_warga_sheet.png",
	"desa_pemuda_lentera": "npc_pemuda_lentera_sheet.png",
	"desa_warga_a_petani": "npc_warga_a_petani_sheet.png",
	"desa_warga_b_juru_masak": "npc_warga_b_juru_masak_sheet.png",
}

var map_id := "kota"
var meta: Dictionary = {}
var player: CharacterBody2D
var npc_node: Node2D
var npcs: Array = []
# Kotak badan tiap NPC. Dipakai supaya label benda tidak menimpa karakter.
var _bodies: Array = []
# Kotak benda yang bisa dicari pemain, dipakai untuk membersihkan kanopi.
var _obj_rects: Array = []
var objects: Array = []
var portal_node: Node2D
var camera: Camera2D
var _prompt_target := ""
## Tujuan yang ditandai dari jurnal misi ("obj:<id>" atau "npc:<id>").
## Selama terisi, HUD menunjuk ke sasaran ini, bukan ke objek terdekat.
var marked := ""
var _focus: Node2D
var _t := 0.0
var _desa_ceremony_active := false
var prop_block: Dictionary = {}
var prop_fade: Array = []
# Kotak kanopi tiap pohon/semak (urutan sama dengan prop_fade) supaya bisa
# dicek apakah menutupi pemain, bukan hanya jarak ke pangkal pohonnya.
var prop_rects: Array = []
## Label nama NPC dan benda, dipakai untuk merapikan label yang bertabrakan.
var _plates: Array = []
var actors: Node2D          # wadah ber-y-sort: pemain, NPC, objek, pohon, gedung

func build(id: String) -> void:
	map_id = id
	meta = _load_meta(id)
	actors = Node2D.new()
	actors.name = "Actors"
	actors.y_sort_enabled = true
	add_child(actors)
	_build_background(id)
	_build_props()
	if id == "kota":
		_build_desa_unggul_decor()
	_build_collisions()
	_build_npcs()
	if id == "kota":
		_add_desa_story_guests()
	_build_objects()
	_bersihkan_kanopi()
	_build_portal()
	_build_player()
	_build_camera()
	_build_focus()

## Dekorasi Pesta Tunas Unggul, memakai sprite yang dikirim untuk adegan sambutan.
func _build_desa_unggul_decor() -> void:
	var root := actors
	_add_festival_sprite(root, "gerbang_desa_unggul.png", Vector2(1440, 1530), 2.0, 0, Vector2i(96, 64))
	_add_festival_sprite(root, "banner_selamat_datang.png", Vector2(1440, 1400), 2.0, 0, Vector2i(128, 24))
	for i in range(5):
		_add_festival_sprite(root, "bunting_sheet.png", Vector2(1184 + i * 128, 1370), 2.0, i % 4, Vector2i(64, 16))
	for x in [1350.0, 1530.0]:
		_add_festival_sprite(root, "umbul_umbul_sheet.png", Vector2(x, 1510), 2.0, int(x / 100.0) % 4, Vector2i(16, 48))
	for x in [1330.0, 1380.0, 1500.0, 1550.0]:
		_add_festival_sprite(root, "lentera_sheet.png", Vector2(x, 1600), 2.0, int(x / 130.0) % 4, Vector2i(16, 24))
	_add_festival_sprite(root, "tumpeng.png", Vector2(1400, 1630), 2.0, 0, Vector2i(24, 24))
	for i in range(3):
		_add_festival_sprite(root, "balon_sheet.png", Vector2(1390 + i * 30, 1440 - i * 9), 2.0, i, Vector2i(16, 32))

func _add_festival_sprite(parent: Node2D, file: String, pos: Vector2, scale_value: float, frame: int, frame_size: Vector2i) -> void:
	var tex: Texture2D = load("res://assets/sprites/desa_unggul/%s" % file)
	if tex == null:
		return
	var spr := Sprite2D.new()
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.texture = tex
	spr.position = pos
	spr.scale = Vector2.ONE * scale_value
	spr.region_enabled = true
	spr.region_rect = Rect2(frame * frame_size.x, 0, frame_size.x, frame_size.y)
	parent.add_child(spr)

func _add_desa_story_guests() -> void:
	# Sebarkan warga ke sisi alun-alun supaya suasana pesta terasa lebih hidup.
	_add_story_guest("anak_warga", "Anak Warga", "desa_anak_warga", 22, 26)
	_add_story_guest("warga_a", "Warga A", "desa_warga_a_petani", 38, 24)
	_add_story_guest("warga_b", "Warga B", "desa_warga_b_juru_masak", 23, 18)
	_add_story_guest("nenek_warga", "Nenek Warga", "desa_nenek_warga", 37, 18)

func _add_story_guest(guest_id: String, guest_name: String, sprite_key: String, tx: int, ty: int) -> void:
	var tex := _npc_texture(sprite_key)
	if tex == null:
		return
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = _npc_frames(tex)
	spr.play("idle_down")
	var frame_size := _npc_frame_size(tex)
	var npc_scale := _npc_display_scale(frame_size)
	spr.scale = npc_scale
	spr.offset = Vector2(0, -frame_size.y * 0.5)
	spr.position = tile_center(tx, ty) + Vector2(0, 16)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actors.add_child(spr)
	var plate := _name_plate(guest_name, UiKit.TEXT)
	add_child(plate)
	plate.reset_size()
	plate.position = _clamp_label(spr.position + Vector2(-plate.size.x * 0.5, 2), plate.size.x)
	_plates.append(plate)
	npcs.append({"id": guest_id, "name": guest_name, "action": "info", "node": spr,
		"sprite": sprite_key, "home_position": spr.position, "mark": null, "body": null,
		"patrol": [], "plate": plate, "shadow": null, "story_only": true})

func play_desa_effect(file: String, pos: Vector2, frame_size: Vector2i, frame_count: int, scale_value: float = 2.0) -> void:
	var tex: Texture2D = load("res://assets/sprites/desa_unggul/%s" % file)
	if tex == null:
		return
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("effect")
	frames.set_animation_speed("effect", 10.0)
	frames.set_animation_loop("effect", false)
	for index in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(index * frame_size.x, 0, frame_size.x, frame_size.y)
		frames.add_frame("effect", atlas)
	var burst := AnimatedSprite2D.new()
	burst.sprite_frames = frames
	burst.animation = "effect"
	burst.position = pos
	burst.scale = Vector2.ONE * scale_value
	burst.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	actors.add_child(burst)
	burst.animation_finished.connect(burst.queue_free)
	burst.play()

func _load_meta(id: String) -> Dictionary:
	var path := "res://assets/maps/%s.json" % id
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	return data if typeof(data) == TYPE_DICTIONARY else {}

func _tile_size() -> int:
	return int(meta.get("tile", 16))

func tile_center(tx: int, ty: int) -> Vector2:
	var t := _tile_size()
	return Vector2(tx * t + t * 0.5, ty * t + t * 0.5)

func _build_background(id: String) -> void:
	var spr := Sprite2D.new()
	var tex: Texture2D = load("res://assets/maps/%s.png" % id)
	spr.texture = tex
	spr.centered = false
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	spr.z_index = -50   # di atas latar aplikasi (z=-100), di bawah semua aktor
	add_child(spr)

func _build_props() -> void:
	## Pohon, semak, dan gedung digambar sebagai sprite terpisah supaya pemain
	## bisa lewat di belakangnya (urutan kedalaman mengikuti posisi kaki).
	if OS.get_environment("TERRA_NOPROPS") != "":
		return
	var path := "res://assets/maps/%s.props.json" % map_id
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_ARRAY:
		return
	for it in data:
		var tex: Texture2D = load("res://assets/sprites/props/%s.png" % str(it.get("n", "tree_big")))
		if tex == null:
			continue
		var h := float(it.get("h", 120.0))
		var sc := h / float(tex.get_height())
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if str(it.get("n", "")) == "fountain" else CanvasItem.TEXTURE_FILTER_LINEAR
		spr.centered = true
		spr.offset = Vector2(0, -tex.get_height() * 0.5)
		spr.scale = Vector2(sc, sc)
		spr.flip_h = bool(it.get("f", false))
		spr.position = Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		actors.add_child(spr)
		if str(it.get("n", "")) == "fountain":
			_add_fountain_effect(spr)
		_add_prop_body(str(it.get("n", "tree_big")), spr.position)
		if str(it.get("n", "")) in ["tree_big", "bush"]:
			prop_fade.append(spr)
			var lebar := float(tex.get_width()) * sc
			prop_rects.append(Rect2(Vector2(spr.position.x - lebar * 0.5, spr.position.y - h), Vector2(lebar, h)))

## Bodi tabrakan kecil di pangkal pohon/gedung supaya pemain tidak menembusnya.
func _add_prop_body(kind: String, pos: Vector2) -> void:
	var size := Vector2.ZERO
	var off := 0.0
	# Pohon & semak sengaja tanpa tabrakan: kalau diberi tabrakan, jalur di Hutan
	# jadi terputus dan pemain tersangkut. Sebagai gantinya kanopi dibuat tembus
	# pandang lewat _fade_canopy().
	match kind:
		"lamp":
			size = Vector2(16, 10)
			off = -4.0
		"bldg_shop", "bldg_house", "bldg_office":
			size = Vector2(110, 46)
			off = -18.0
		"house":
			size = Vector2(150, 44)
			off = -20.0
		"castle_sq", "castle_rnd", "hall":
			size = Vector2(160, 48)
			off = -22.0
		"windmill", "stone_tower", "watchtower":
			size = Vector2(100, 44)
			off = -20.0
		"fountain":
			size = Vector2(58, 22)
			off = -11.0
		"well":
			size = Vector2(78, 42)
			off = -22.0
		_:
			return
	var body := StaticBody2D.new()
	body.position = pos + Vector2(0, off)
	var cs := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	add_child(body)
	# tandai tile yang tertutup supaya pencari jalan demo tidak menabrak
	var t := _tile_size()
	var x0 := int(floor((pos.x - size.x * 0.5) / t))
	var x1 := int(floor((pos.x + size.x * 0.5) / t))
	var y0 := int(floor((pos.y + off - size.y * 0.5) / t))
	var y1 := int(floor((pos.y + off + size.y * 0.5) / t))
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			prop_block[Vector2i(tx, ty)] = true

## Kanopi pohon dibuat tembus pandang saat pemain lewat di belakangnya,
## supaya karakter tidak "hilang" di balik daun.
func _fade_canopy(delta: float) -> void:
	if player == null:
		return
	var px := player.position
	# Kotak badan pemain (kira-kira seukuran sprite karakter).
	var badan := Rect2(px + Vector2(-30.0, -74.0), Vector2(60.0, 92.0))
	for i in range(prop_fade.size()):
		var sp: Sprite2D = prop_fade[i]
		var kanopi: Rect2 = prop_rects[i]
		# Hanya pohon yang tergambar di depan pemain (pangkalnya lebih bawah)
		# yang perlu dibuat tembus pandang.
		var kena := kanopi.intersects(badan, false) and sp.position.y > px.y - 6.0
		var target := 0.42 if kena else 1.0
		if not is_equal_approx(sp.modulate.a, target):
			sp.modulate.a = move_toward(sp.modulate.a, target, delta * 4.0)

func _build_collisions() -> void:
	var solid: Array = meta.get("solid", [])
	if solid.is_empty():
		return
	var t := _tile_size()
	var body := StaticBody2D.new()
	add_child(body)
	for y in range(solid.size()):
		var x := 0
		var row: Array = solid[y]
		while x < row.size():
			if int(row[x]) == 1:
				var start := x
				while x < row.size() and int(row[x]) == 1:
					x += 1
				var cs := CollisionShape2D.new()
				var shape := RectangleShape2D.new()
				shape.size = Vector2((x - start) * t, t)
				cs.shape = shape
				cs.position = Vector2(start * t + (x - start) * t * 0.5, y * t + t * 0.5)
				body.add_child(cs)
			else:
				x += 1

static var _shadow_tex: Texture2D = null
static var _water_drop_tex: Texture2D = null

func _water_drop_texture() -> Texture2D:
	if _water_drop_tex != null:
		return _water_drop_tex
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	var drop := Color(0.42, 0.88, 1.0, 0.95)
	var glint := Color(0.88, 0.98, 1.0, 1.0)
	for p in [Vector2i(3, 0), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1),
		Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2),
		Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3),
		Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(3, 5)]:
		img.set_pixel(p.x, p.y, glint if p == Vector2i(2, 2) else drop)
	_water_drop_tex = ImageTexture.create_from_image(img)
	return _water_drop_tex

func _add_fountain_effect(fountain: Sprite2D) -> void:
	var spray := CPUParticles2D.new()
	spray.name = "FountainSpray"
	spray.position = Vector2(0, -116)
	spray.texture = _water_drop_texture()
	spray.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spray.amount = 10
	spray.lifetime = 0.9
	spray.preprocess = 0.45
	spray.emitting = true
	spray.direction = Vector2(0, -1)
	spray.spread = 32.0
	spray.gravity = Vector2(0, 190)
	spray.initial_velocity_min = 42.0
	spray.initial_velocity_max = 68.0
	spray.scale_amount_min = 0.55
	spray.scale_amount_max = 0.9
	spray.color = Color(0.55, 0.9, 1.0, 0.92)
	fountain.add_child(spray)

## Bayangan kontak lembut agar karakter tidak terlihat melayang.
func _shadow_texture() -> Texture2D:
	if _shadow_tex != null:
		return _shadow_tex
	var img := Image.create(76, 30, false, Image.FORMAT_RGBA8)
	for y in range(30):
		for x in range(76):
			var dx := (x - 37.5) / 37.5
			var dy := (y - 14.5) / 14.5
			var r := sqrt(dx * dx + dy * dy)
			var a := clampf(1.0 - r, 0.0, 1.0)
			# inti lebih pekat, tepi tetap lembut -> bayangan kontak lebih terasa
			img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.78 * pow(a, 1.5)))
	_shadow_tex = ImageTexture.create_from_image(img)
	return _shadow_tex

func _add_shadow(pos: Vector2, sx: float = 1.0) -> Sprite2D:
	var sh := Sprite2D.new()
	sh.texture = _shadow_texture()
	sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sh.position = pos
	sh.scale = Vector2(sx, sx)
	sh.z_index = -10
	add_child(sh)
	return sh

## Label nama dengan latar pil gelap supaya tidak perlu outline tebal.
func _name_plate(text: String, color: Color) -> Label:
	var lb := Label.new()
	lb.text = text
	lb.add_theme_font_override("font", UiKit.pixel_font())
	lb.add_theme_font_size_override("font_size", 13)
	lb.add_theme_color_override("font_color", color)
	var sb := UiKit.panel_style(Color(0.045, 0.06, 0.09, 0.82), Color(0.35, 0.45, 0.55, 0.35), 3, 1)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	lb.add_theme_stylebox_override("normal", sb)
	lb.z_index = 20
	return lb

func _build_npcs() -> void:
	var m := Content.map_by_id(map_id)
	var list: Array = Content.npcs_of(m)
	var meta_npc: Dictionary = meta.get("npc", {})
	for n in list:
		var spr := AnimatedSprite2D.new()
		var tex := _npc_texture(str(n.get("sprite", "kepala")))
		var patrol_enabled: bool = n.has("patrol") and not (n.get("patrol", []) as Array).is_empty()
		spr.sprite_frames = _npc_frames(tex, patrol_enabled)
		spr.play("idle_down")
		# NPC lama memakai frame 96x144. Sprite baru 32x32 harus diperbesar
		# secara seragam agar bentuk tubuhnya tidak menjadi kurus dan tinggi.
		var frame_size := _npc_frame_size(tex)
		var npc_scale := _npc_display_scale(frame_size)
		spr.scale = npc_scale
		if OS.get_environment("TERRA_NPCDBG") != "":
			print("NPC ", n.get("name"), " frames=", spr.sprite_frames.get_frame_count("idle_down"),
				" speed=", spr.sprite_frames.get_animation_speed("idle_down"),
				" playing=", spr.is_playing(), " region=", spr.sprite_frames.get_frame_texture("idle_down", 1).region)
		var tx := int(n.get("x", meta_npc.get("x", 10)))
		var ty := int(n.get("y", meta_npc.get("y", 10)))
		var kaki := tile_center(tx, ty) + Vector2(0, 16)
		# Titik urut gambar (y-sort) diletakkan di kaki, bukan di tengah badan,
		# supaya pemain yang lewat di depan NPC benar-benar tergambar di depan.
		# Letakkan dasar frame tepat di kaki NPC.
		spr.offset = Vector2(0, -frame_size.y * 0.5)
		spr.position = kaki
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		actors.add_child(spr)
		var npc_shadow := _add_shadow(kaki + Vector2(0, -2), 0.95)

		# tabrakan kaki NPC: pemain tidak bisa menembus tubuh NPC
		var nbody: PhysicsBody2D
		if patrol_enabled:
			var moving_body := AnimatableBody2D.new()
			moving_body.sync_to_physics = true
			nbody = moving_body
		else:
			nbody = StaticBody2D.new()
		nbody.position = kaki + Vector2(0, -16)
		var ncs := CollisionShape2D.new()
		var nshape := RectangleShape2D.new()
		nshape.size = Vector2(72, 40)
		ncs.shape = nshape
		ncs.position = Vector2(0, -10)
		nbody.add_child(ncs)
		add_child(nbody)

		# nama di bawah kaki agar pemain tahu siapa yang diajak bicara
		var lb := _name_plate(str(n.get("name", "NPC")), UiKit.TEXT)
		add_child(lb)
		lb.reset_size()
		lb.position = _clamp_label(kaki + Vector2(-lb.size.x * 0.5, 2), lb.size.x)
		_plates.append(lb)

		# penanda di atas NPC pengajar materi
		var mark: Label = null
		if str(n.get("action", "")) == "materi":
			mark = Label.new()
			mark.text = "!"
			mark.add_theme_font_override("font", UiKit.pixel_font())
			mark.add_theme_font_size_override("font_size", 22)
			mark.add_theme_color_override("font_color", UiKit.GOLD)
			mark.add_theme_color_override("font_outline_color", Color(0.04, 0.07, 0.11))
			mark.add_theme_constant_override("outline_size", 5)
			mark.z_index = 21
			add_child(mark)
			mark.reset_size()
			mark.position = kaki + Vector2(-mark.size.x * 0.5, -176)

		var fsz := spr.sprite_frames.get_frame_texture("idle_down", 0).get_size()
		_bodies.append(Rect2(spr.position + Vector2(-fsz.x * 0.5 * npc_scale.x, (-fsz.y * 0.5 + spr.offset.y) * npc_scale.y),
			Vector2(fsz.x * npc_scale.x, fsz.y * npc_scale.y)))
		var patrol_points: Array[Vector2] = []
		if patrol_enabled:
			for point in n.get("patrol", []):
				patrol_points.append(tile_center(int(point[0]), int(point[1])) + Vector2(0, 16))
		npcs.append({"id": str(n.get("id", "utama")), "name": str(n.get("name", "NPC")),
			"action": str(n.get("action", "quest")), "node": spr, "mark": mark,
			"sprite": str(n.get("sprite", "kepala")), "home_position": spr.position,
			"body": nbody, "plate": lb, "shadow": npc_shadow, "patrol": patrol_points,
			"patrol_index": 1 if patrol_points.size() > 1 else 0,
			"patrol_wait": 0.0, "patrol_speed": float(n.get("patrol_speed", 36.0))})
		if npc_node == null:
			npc_node = spr

## Ajak semua NPC Kota Unggul berkumpul untuk adegan perayaan.
func gather_desa_npcs() -> void:
	if map_id != "kota":
		return
	_desa_ceremony_active = true
	var gathering_tiles: Array[Vector2i] = [
		Vector2i(25, 23), Vector2i(27, 23), Vector2i(29, 23), Vector2i(31, 23), Vector2i(33, 23), Vector2i(35, 23),
		Vector2i(26, 25), Vector2i(28, 25), Vector2i(32, 25), Vector2i(34, 25),
	]
	var tween := create_tween()
	tween.set_parallel(true)
	for index in range(npcs.size()):
		var npc: Dictionary = npcs[index]
		var node := npc["node"] as Node2D
		npc["home_position"] = node.position
		var target := tile_center(gathering_tiles[index % gathering_tiles.size()].x,
			gathering_tiles[index % gathering_tiles.size()].y) + Vector2(0, 16)
		var delta := target - node.position
		if node is AnimatedSprite2D:
			(node as AnimatedSprite2D).play("idle_down")
		tween.tween_property(node, "position", target, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var plate := npc.get("plate") as Label
		if plate != null:
			tween.tween_property(plate, "position", _clamp_label(target + Vector2(-plate.size.x * 0.5, 2), plate.size.x), 0.85)
		var body := npc.get("body") as PhysicsBody2D
		if body != null:
			tween.tween_property(body, "position", target + Vector2(0, -16), 0.85)
		var shadow := npc.get("shadow") as Sprite2D
		if shadow != null:
			tween.tween_property(shadow, "position", target + Vector2(0, -2), 0.85)
	await tween.finished

## Kembalikan semua NPC ke posisi sebelum berkumpul dan lanjutkan patroli.
func return_desa_npcs_home() -> void:
	if map_id != "kota":
		return
	var tween := create_tween()
	tween.set_parallel(true)
	for npc in npcs:
		var node := npc["node"] as Node2D
		var target: Vector2 = npc.get("home_position", node.position)
		if node is AnimatedSprite2D:
			(node as AnimatedSprite2D).play("idle_down")
		tween.tween_property(node, "position", target, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var plate := npc.get("plate") as Label
		if plate != null:
			tween.tween_property(plate, "position", _clamp_label(target + Vector2(-plate.size.x * 0.5, 2), plate.size.x), 0.85)
		var body := npc.get("body") as PhysicsBody2D
		if body != null:
			tween.tween_property(body, "position", target + Vector2(0, -16), 0.85)
		var shadow := npc.get("shadow") as Sprite2D
		if shadow != null:
			tween.tween_property(shadow, "position", target + Vector2(0, -2), 0.85)
	await tween.finished
	_desa_ceremony_active = false

## Pertunjukan kembang api beruntun dan konfeti di sekeliling alun-alun.
func play_desa_firework_show() -> void:
	if map_id != "kota" or player == null:
		return
	var offsets: Array[Vector2] = [
		Vector2(-330, -245), Vector2(-190, -355), Vector2(-35, -285), Vector2(155, -360),
		Vector2(325, -250), Vector2(-285, -110), Vector2(-105, -175), Vector2(105, -185),
		Vector2(285, -115), Vector2(5, -420), Vector2(210, -310), Vector2(-210, -300),
	]
	for index in range(offsets.size()):
		play_desa_effect("kembang_api_sheet.png", player.position + offsets[index], Vector2i(48, 48), 6, 3.0)
		if index % 2 == 1:
			play_desa_effect("konfeti_sheet.png", player.position + offsets[index] * 0.55 + Vector2(0, 65), Vector2i(32, 32), 6, 2.2)
		await get_tree().create_timer(0.14).timeout
	await get_tree().create_timer(0.65).timeout

## Ukuran satu frame pada sheet NPC.
## Sheet lama: 384x576 -> 4 kolom x 4 baris, frame 96x144.
## NPC umum: 96x128 -> 3 kolom x 4 baris, frame 32x32.
## NPC warga: 64x48 -> 2 kolom, frame 32x48.
func _npc_frame_size(tex: Texture2D) -> Vector2:
	if tex.get_width() >= 384:
		return Vector2(96, 144)
	if tex.get_width() == 64 and tex.get_height() == 48:
		return Vector2(32, 48)
	if tex.get_width() == 96 and tex.get_height() == 128:
		return Vector2(32, 32)
	return Vector2(float(tex.get_width()) / 3.0, float(tex.get_height()) / 4.0)

func _npc_texture(sprite_key: String) -> Texture2D:
	if DESA_NPC_SPRITES.has(sprite_key):
		return load("res://assets/sprites/desa_unggul/%s" % DESA_NPC_SPRITES[sprite_key])
	return load("res://assets/sprites/npc_%s.png" % sprite_key)

func _npc_display_scale(frame_size: Vector2) -> Vector2:
	if frame_size == Vector2(96, 144):
		return Vector2.ONE
	return Vector2.ONE * (96.0 / frame_size.y)

func _npc_frames(tex: Texture2D, add_walk: bool = false) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	if add_walk:
		var fr := _npc_frame_size(tex)
		var rows := {"down": 0, "left": 1, "right": 2, "up": 3}
		for direction in rows:
			var row: int = rows[direction]
			var idle_name := "idle_%s" % direction
			sf.add_animation(idle_name)
			sf.set_animation_speed(idle_name, 1.0)
			sf.set_animation_loop(idle_name, true)
			var idle_frame := AtlasTexture.new()
			idle_frame.atlas = tex
			idle_frame.region = Rect2(fr.x, row * fr.y, fr.x, fr.y)
			sf.add_frame(idle_name, idle_frame)
			var walk_name := "walk_%s" % direction
			sf.add_animation(walk_name)
			sf.set_animation_speed(walk_name, 7.0)
			sf.set_animation_loop(walk_name, true)
			for col in range(3):
				var walk_frame := AtlasTexture.new()
				walk_frame.atlas = tex
				walk_frame.region = Rect2(col * fr.x, row * fr.y, fr.x, fr.y)
				sf.add_frame(walk_name, walk_frame)
		return sf
	sf.add_animation("idle_down")
	var fr := _npc_frame_size(tex)
	# Sheet warga Desa Unggul hanya punya dua frame berdampingan.
	# Sheet NPC lain memakai kolom 0 dan 2 sebagai animasi idle.
	var idle_columns := [0, 1] if tex.get_width() == 64 and tex.get_height() == 48 else [0, 2]
	for col in idle_columns:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(col * fr.x, 0, fr.x, fr.y)
		sf.add_frame("idle_down", at)
	sf.set_animation_speed("idle_down", 1.6)
	sf.set_animation_loop("idle_down", true)
	return sf

## Objek yang bisa diperiksa: papan data, catatan, komponen perangkat.
func _build_objects() -> void:
	var m := Content.map_by_id(map_id)
	for o in m.get("objects", []):
		var spr := Sprite2D.new()
		spr.texture = load("res://assets/sprites/obj_%s.png" % str(o.get("icon", "sign")))
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var osz: Vector2 = spr.texture.get_size()
		var dasar := tile_center(int(o["x"]), int(o["y"])) + Vector2(0, 6)
		# Titik urut gambar diletakkan di dasar benda, bukan di tengahnya, supaya
		# pemain yang berdiri di depan benda benar-benar tergambar di depan.
		# Offset dipakai agar tampilan bendanya tidak bergeser sedikit pun.
		spr.offset = Vector2(0, -osz.y * 0.5)
		spr.position = dasar + Vector2(0, osz.y * 0.5 - 8.0)
		actors.add_child(spr)
		_add_shadow(dasar + Vector2(0, 3), 0.7)

		_obj_rects.append(Rect2(spr.position + spr.offset - osz * 0.5, osz))

		var lb := _name_plate(str(o.get("label", "Objek")), UiKit.BLUE)
		add_child(lb)
		lb.reset_size()
		lb.position = _clamp_label(dasar + Vector2(-lb.size.x * 0.5, -26), lb.size.x)
		_plates.append(lb)

		var mark := Label.new()
		mark.text = "?"
		mark.add_theme_font_override("font", UiKit.pixel_font())
		mark.add_theme_font_size_override("font_size", 19)
		mark.add_theme_color_override("font_color", UiKit.BLUE)
		mark.add_theme_color_override("font_outline_color", Color(0.04, 0.07, 0.11))
		mark.add_theme_constant_override("outline_size", 5)
		mark.z_index = 21
		add_child(mark)
		mark.reset_size()
		mark.position = dasar + Vector2(-mark.size.x * 0.5, -42)

		objects.append({"id": str(o["id"]), "label": str(o.get("label", "Objek")),
			"node": spr, "mark": mark, "data": o})
	_stack_plates(_plates)

## Dua benda yang berdampingan bisa membuat label namanya saling menimpa.
## Label yang bertabrakan digeser ke atas sampai tidak menutupi label lain.
func _stack_plates(plates: Array) -> void:
	# Diulang beberapa kali karena menggeser satu label bisa memunculkan
	# tabrakan baru dengan label atau badan karakter lain.
	for _pass in range(5):
		var berubah := false
		# A. label tidak boleh menutupi badan karakter: digeser ke samping
		# dulu (paling dekat dengan benda), baru ke atas kepala / bawah kaki.
		for i in range(plates.size()):
			var a: Label = plates[i]
			for body in _bodies:
				if not Rect2(a.position, a.size).intersects(body, false):
					continue
				var kanan: float = body.position.x + body.size.x + 4.0
				var kiri: float = body.position.x - a.size.x - 4.0
				var baru_x := a.position.x
				if kanan + a.size.x <= _map_w():
					baru_x = kanan
				elif kiri >= 0.0:
					baru_x = kiri
				if not is_equal_approx(baru_x, a.position.x):
					a.position.x = baru_x
					berubah = true
				else:
					var atas: float = body.position.y - a.size.y - 2.0
					var bawah: float = body.position.y + body.size.y + 2.0
					var baru_y: float = atas if absf(atas - a.position.y) <= absf(bawah - a.position.y) else bawah
					if not is_equal_approx(baru_y, a.position.y):
						a.position.y = baru_y
						berubah = true
		# B. label yang belakangan digeser ke atas bila menimpa label lain.
		for i in range(plates.size()):
			var a2: Label = plates[i]
			for j in range(i):
				var b: Label = plates[j]
				if Rect2(a2.position, a2.size).intersects(Rect2(b.position, b.size), false):
					var naik: float = b.position.y - a2.size.y - 2.0
					if not is_equal_approx(naik, a2.position.y):
						a2.position.y = naik
						berubah = true
		if not berubah:
			break

## Kanopi pohon yang tergambar di depan badan NPC membuat NPC tidak terlihat.
## Pohon seperti itu dilepas (pohon tidak punya tabrakan, jadi aman) supaya
## seluruh NPC selalu tampak utuh.
func _bersihkan_kanopi() -> void:
	var buang: Array = []
	for i in range(prop_fade.size()):
		var kanopi: Rect2 = prop_rects[i]
		var sp: Sprite2D = prop_fade[i]
		var kena := false
		for body in _bodies:
			if sp.position.y <= body.position.y:
				continue
			var w := minf(kanopi.position.x + kanopi.size.x, body.position.x + body.size.x) - maxf(kanopi.position.x, body.position.x)
			var h := minf(kanopi.position.y + kanopi.size.y, body.position.y + body.size.y) - maxf(kanopi.position.y, body.position.y)
			if w > 0.0 and h > 0.0 and w * h > body.size.x * body.size.y * 0.2:
				kena = true
				break
		if not kena:
			for orc in _obj_rects:
				if sp.position.y <= orc.position.y:
					continue
				var w2 := minf(kanopi.position.x + kanopi.size.x, orc.position.x + orc.size.x) - maxf(kanopi.position.x, orc.position.x)
				var h2 := minf(kanopi.position.y + kanopi.size.y, orc.position.y + orc.size.y) - maxf(kanopi.position.y, orc.position.y)
				if w2 > 0.0 and h2 > 0.0 and w2 * h2 > orc.size.x * orc.size.y * 0.45:
					kena = true
					break
		if kena:
			buang.append(i)
	buang.reverse()
	for i in buang:
		(prop_fade[i] as Sprite2D).queue_free()
		prop_fade.remove_at(i)
		prop_rects.remove_at(i)

## Penanda tujuan dari jurnal: belah ketupat keemasan yang berdenyut di atas
## benda/NPC yang dipilih pemain.
func _build_focus() -> void:
	# Digambar sebagai poligon, bukan huruf, supaya tidak bergantung pada glyph
	# yang tersedia di font pixel.
	var root := Node2D.new()
	root.z_index = 22
	root.visible = false
	var tepi := Polygon2D.new()
	tepi.polygon = PackedVector2Array([Vector2(0, -13), Vector2(13, 0), Vector2(0, 13), Vector2(-13, 0)])
	tepi.color = Color(0.10, 0.06, 0.02, 0.85)
	root.add_child(tepi)
	var isi := Polygon2D.new()
	isi.polygon = PackedVector2Array([Vector2(0, -9), Vector2(9, 0), Vector2(0, 9), Vector2(-9, 0)])
	isi.color = UiKit.GOLD
	root.add_child(isi)
	add_child(root)
	_focus = root

func _build_portal() -> void:
	var info: Dictionary = meta.get("portal", {})
	if info.is_empty():
		return
	var p := Node2D.new()
	p.set_script(load("res://scripts/portal.gd"))
	p.position = tile_center(int(info["x"]), int(info["y"])) + Vector2(0, -2)
	p.locked = not Game.is_map_cleared(map_id)
	portal_node = p
	actors.add_child(portal_node)

func _build_player() -> void:
	var p := CharacterBody2D.new()
	p.set_script(load("res://scripts/player.gd"))
	var spawn: Vector2 = SPAWNS.get(map_id, Vector2(20, 18))
	p.position = tile_center(int(spawn.x), int(spawn.y))
	player = p
	actors.add_child(p)

	var sh := Sprite2D.new()
	sh.texture = _shadow_texture()
	sh.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sh.position = Vector2(0, 8)
	sh.z_index = -1
	sh.z_as_relative = true
	p.add_child(sh)

func _build_camera() -> void:
	var cam := Camera2D.new()
	cam.name = "Cam"
	cam.zoom = Vector2(1.0, 1.0)
	cam.position = Vector2(_map_w() * 0.5, _map_h() * 0.5)
	cam.limit_left = -100000
	cam.limit_top = -100000
	cam.limit_right = 100000
	cam.limit_bottom = 100000
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	add_child(cam)
	camera = cam

## Kamera mengikuti pemain supaya karakter selalu di tengah layar.
func _update_camera() -> void:
	if camera == null or player == null:
		return
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var want := player.position + Vector2(0, -24)
	camera.position = Vector2(
		clampf(want.x, half.x, maxf(half.x, _map_w() - half.x)),
		clampf(want.y, half.y, maxf(half.y, _map_h() - half.y)))

func _map_w() -> float:
	return float(int(meta.get("w", 40)) * _tile_size())

func _map_h() -> float:
	return float(int(meta.get("h", 22)) * _tile_size())

## Objek terdekat yang bisa diajak interaksi: "npc:<id>", "portal", atau "".
func _process(delta: float) -> void:
	if player == null:
		return
	_t += delta
	_update_camera()
	_fade_canopy(delta)
	_update_npc_patrols(delta)
	_animate_marks()
	objective_changed.emit(next_objective())
	var target := ""
	var best := 88.0
	for n in npcs:
		if bool(n.get("story_only", false)):
			continue
		var node: Node2D = n["node"]
		var d := player.position.distance_to(node.position + Vector2(0, 30))
		# NPC menoleh ke sisi tempat pemain berdiri supaya terasa hidup.
		if (n.get("patrol", []) as Array).is_empty():
			var face_left: bool = player.position.x < node.position.x - 4.0
			if node is AnimatedSprite2D and node.flip_h != face_left:
				node.flip_h = face_left
		if d < best:
			best = d
			target = "npc:" + str(n["id"])
	for o in objects:
		if not _object_active(o):
			continue
		var onode: Node2D = o["node"]
		var od := player.position.distance_to(onode.position + Vector2(0, 4))
		if od < best:
			best = od
			target = "obj:" + str(o["id"])
	if portal_node:
		var pd: float = player.position.distance_to(portal_node.position)
		portal_node.near = pd < 150.0
		if pd < best:
			target = "portal"
	if target != _prompt_target:
		_prompt_target = target
		_emit_prompt(target)

func _update_npc_patrols(delta: float) -> void:
	if map_id == "kota" and _desa_ceremony_active:
		return
	for n in npcs:
		var route: Array = n.get("patrol", [])
		if route.is_empty():
			continue
		var node := n["node"] as AnimatedSprite2D
		var body := n["body"] as PhysicsBody2D
		var wait := float(n.get("patrol_wait", 0.0))
		if wait > 0.0:
			n["patrol_wait"] = maxf(0.0, wait - delta)
			node.play("idle_%s" % str(n.get("patrol_facing", "down")))
			continue
		var index := int(n.get("patrol_index", 0)) % route.size()
		var target: Vector2 = route[index]
		var offset := target - node.position
		var distance := offset.length()
		if distance <= 1.0:
			node.position = target
			n["patrol_index"] = (index + 1) % route.size()
			n["patrol_wait"] = 0.55
			node.play("idle_%s" % str(n.get("patrol_facing", "down")))
		else:
			var direction := offset / distance
			node.position += direction * minf(float(n.get("patrol_speed", 36.0)) * delta, distance)
			var horizontal := absf(direction.x) > absf(direction.y)
			var facing := "right" if horizontal and direction.x > 0.0 else "left" if horizontal else "down" if direction.y > 0.0 else "up"
			n["patrol_facing"] = facing
			node.play("walk_%s" % facing)
		body.position = node.position + Vector2(0, -16)
		(n["shadow"] as Sprite2D).position = node.position + Vector2(0, -2)
		var plate := n["plate"] as Label
		plate.position = _clamp_label(node.position + Vector2(-plate.size.x * 0.5, 2), plate.size.x)
		var mark = n.get("mark")
		if mark != null:
			mark.position = node.position + Vector2(-mark.size.x * 0.5, -176)

## Penanda "!" naik-turun halus, dan hilang bila wilayah sudah selesai.
func _animate_marks() -> void:
	var cleared := Game.is_map_cleared(map_id)
	var bob := sin(_t * 3.0) * 2.0
	for n in npcs:
		var mark = n.get("mark")
		if mark == null:
			continue
		mark.visible = not cleared
		if mark.visible:
			var base: Vector2 = n["node"].position
			mark.position = base + Vector2(-mark.size.x * 0.5, -176 + bob)
	for o in objects:
		var active := _object_active(o)
		(o["node"] as Node2D).visible = active
		var om = o["mark"]
		om.visible = active and _object_is_quest(o)
		if om.visible:
			var obase: Vector2 = o["node"].position
			om.position = obase + Vector2(-om.size.x * 0.5, -78 + bob)
	if _focus != null:
		var t := _marked_target()
		if t.is_empty():
			_focus.visible = false
		else:
			_focus.visible = true
			var p: Vector2 = t["pos"]
			_focus.position = p + Vector2(0, -92 + bob * 1.6)
			_focus.modulate.a = 0.65 + 0.35 * sin(_t * 4.0)

func _object_entry(obj_id: String) -> Dictionary:
	for o in objects:
		if str(o["id"]) == obj_id:
			return o
	return {}

## Objek disembunyikan bila tantangannya sudah selesai.
## Objek/NPC terdekat yang belum selesai — dipakai HUD untuk panah tujuan.
func next_objective() -> Dictionary:
	# Penanda dari jurnal misi menang atas objek terdekat, supaya pemain
	# benar-benar diarahkan ke misi yang ia pilih.
	if marked != "":
		var t := _marked_target()
		if t.is_empty():
			clear_mark()
		elif (t["pos"] as Vector2).distance_to(player.position) < 130.0:
			clear_mark()
		else:
			return t
	var best := {}
	var best_d := 1e9
	for o in objects:
		if not _object_active(o) or not _object_is_quest(o):
			continue
		var node := o["node"] as Node2D
		if node == null:
			continue
		var d: float = node.position.distance_to(player.position)
		if d < best_d:
			best_d = d
			best = {"pos": node.position, "name": str(o["label"])}
	for n in npcs:
		if str(n.get("action", "quest")) != "quest":
			continue
		var node2 := n["node"] as Node2D
		if node2 == null:
			continue
		var d2: float = node2.position.distance_to(player.position)
		if d2 < best_d:
			best_d = d2
			best = {"pos": node2.position, "name": str(n.get("name", "NPC"))}
	return best

## Menaruh penanda pada satu objek/NPC. Mengembalikan false bila sasaran tidak
## ada atau misinya sudah selesai.
func mark_objective(target: String) -> bool:
	if target == "":
		return false
	if _marked_target_of(target).is_empty():
		return false
	marked = target
	return true

func clear_mark() -> void:
	marked = ""
	if _focus != null:
		_focus.visible = false

## Sasaran penanda aktif, dalam bentuk {"pos", "name"}; kosong bila sasaran
## sudah tidak ada (mis. misinya selesai dan objeknya disembunyikan).
func _marked_target() -> Dictionary:
	return _marked_target_of(marked)

func _marked_target_of(target: String) -> Dictionary:
	if target.begins_with("obj:"):
		var o := _object_entry(target.substr(4))
		if o.is_empty() or not _object_active(o):
			return {}
		var onode := o["node"] as Node2D
		if onode == null:
			return {}
		return {"pos": onode.position, "name": str(o["label"])}
	if target.begins_with("npc:"):
		var n := _npc_entry(target.substr(4))
		if n.is_empty():
			return {}
		var nnode := n["node"] as Node2D
		if nnode == null:
			return {}
		return {"pos": nnode.position, "name": str(n.get("name", "NPC"))}
	return {}

func _object_is_quest(o: Dictionary) -> bool:
	var data: Dictionary = o["data"]
	return data.has("challenge") or bool(data.get("bank", false)) or bool(data.get("puzzle", false))

func _object_active(o: Dictionary) -> bool:
	var data: Dictionary = o["data"]
	if data.has("challenge") and Game.done.has(str(data["challenge"])):
		return false
	return true

## Menjaga label tetap di dalam batas peta agar tidak terpotong tepi layar.
func _clamp_label(pos: Vector2, w: float) -> Vector2:
	var x := clampf(pos.x, 2.0, _map_w() - w - 2.0)
	var y := clampf(pos.y, 2.0, _map_h() - 30.0)
	return Vector2(x, y)

func _npc_entry(npc_id: String) -> Dictionary:
	for n in npcs:
		if str(n["id"]) == npc_id:
			return n
	return {}

func _emit_prompt(target: String) -> void:
	var label := ""
	if target.begins_with("obj:"):
		var o := _object_entry(target.substr(4))
		if not o.is_empty():
			label = "[E] Periksa %s" % str(o["label"])
	elif target.begins_with("npc:"):
		var n := _npc_entry(target.substr(4))
		if not n.is_empty():
			label = "[E] Bicara dengan %s" % str(n["name"])
	elif target == "portal":
		label = "[E] Masuk gerbang"
	Game.set_prompt(label)

func try_interact() -> bool:
	if _prompt_target.begins_with("obj:"):
		inspect_object.emit(_prompt_target.substr(4))
		return true
	if _prompt_target.begins_with("npc:"):
		talk_to_npc.emit(_prompt_target.substr(4))
		return true
	if _prompt_target == "portal":
		enter_portal.emit()
		return true
	return false
