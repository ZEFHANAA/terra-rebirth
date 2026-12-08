extends Control
## Halaman uji: semua puzzle visual dalam satu layar. Jalankan scenes/VisualPuzzleDemo.tscn (F6).

var _holder: Control
var _label: Label
var _current: VisualPuzzle

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.07, 0.125)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var bar := HBoxContainer.new()
	bar.position = Vector2(16, 10)
	add_child(bar)
	for pair in [["Kriptografi: Cakram", _cipher], ["Basis Data: Relasi", _db], ["Sistem Operasi: CPU", _os]]:
		var b := Button.new()
		b.text = pair[0]
		b.pressed.connect(pair[1])
		bar.add_child(b)
	_label = Label.new()
	_label.position = Vector2(16, 52)
	add_child(_label)
	_holder = Control.new()
	_holder.position = Vector2(16, 84)
	_holder.size = Vector2(1248, 620)
	add_child(_holder)
	_cipher()

func _show(p: VisualPuzzle, map_id: String, data: Dictionary) -> void:
	if _current:
		_current.queue_free()
	_current = p
	p.apply_theme(map_id)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_holder.add_child(p)
	p.setup(data)
	p.solved.connect(func(): _label.text = "SOLVED (panel asli: beri badge/uang/lanjut)")
	p.wrong.connect(func(m): _label.text = "WRONG -> %s (panel asli: potong nyawa)" % m)
	_label.text = ""

func _cipher() -> void:
	_show(CipherWheelPuzzle.new(), "candi", {
		"title": "Gembok Candi",
		"cipher": "HDUWK",
		"answer": "EARTH",
		"hint": "Huruf sandi yang dilingkari kuning adalah huruf pesan. Putar sampai menjadi kata yang bermakna.",
	})

func _db() -> void:
	_show(DBRelationPuzzle.new(), "hutan", {
		"prompt": "Setiap pesanan dibuat oleh satu pelanggan. Hubungkan kolom yang saling menunjuk.",
		"tables": [
			{"name": "pelanggan", "cols": [{"n": "id", "pk": true}, {"n": "nama"}, {"n": "kota"}],
				"rows": [[1, "Sari", "Bogor"], [2, "Budi", "Depok"]]},
			{"name": "pesanan", "cols": [{"n": "id", "pk": true}, {"n": "id_pelanggan", "fk": true}, {"n": "total"}],
				"rows": [[10, 1, 50000], [11, 1, 20000], [12, 2, 35000]]},
		],
		"links": [{"a": "pesanan.id_pelanggan", "b": "pelanggan.id", "card": "N:1"}],
	})

func _os() -> void:
	_show(OSSchedulerPuzzle.new(), "pabrik", {
		"title": "Penjadwal CPU",
		"goal": "Gunakan SJF (Shortest Job First): proses dengan durasi terpendek dijalankan lebih dulu agar rata-rata tunggu paling kecil.",
		"procs": [{"n": "P1", "burst": 6}, {"n": "P2", "burst": 2}, {"n": "P3", "burst": 4}, {"n": "P4", "burst": 1}],
		"order": ["P4", "P2", "P3", "P1"],
	})
