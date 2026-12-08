extends SceneTree
var fails := 0
func ck(c: bool, m: String) -> void:
	if c: print("OK   ", m)
	else:
		print("FAIL ", m); fails += 1
func mb(p: Control, pos: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = pos
	p._gui_input(e)
func mm(p: Control, pos: Vector2) -> void:
	var e := InputEventMouseMotion.new(); e.position = pos
	p._gui_input(e)
func _init() -> void:
	var host := Control.new(); host.size = Vector2(1248, 620); root.add_child(host)
	# ---- cipher
	var c := CipherWheelPuzzle.new(); c.size = Vector2(1248, 620); host.add_child(c)
	c.setup({"cipher":"HDUWK","answer":"EARTH"})
	var res := {"s":0,"w":0}
	c.solved.connect(func(): res["s"] += 1)
	c.wrong.connect(func(_m): res["w"] += 1)
	await process_frame; await process_frame
	ck(c.decode(3) == "EARTH", "decode(3)=EARTH")
	c._check(); ck(res["w"] == 1, "cipher salah di kunci 0")
	# drag: putar 3 huruf searah jarum jam dari posisi atas
	var center: Vector2 = c._center; var R: float = c._R
	mb(c, center + Vector2(0, -R*0.6), true)
	var step := TAU/26.0
	for i in range(1, 31):
		var a := -PI/2 + step*3.0*i/30.0
		mm(c, center + Vector2(cos(a), sin(a))*R*0.6)
	mb(c, center + Vector2(cos(-PI/2+step*3), sin(-PI/2+step*3))*R*0.6, false)
	ck(c.key_value() == 3, "drag 3 langkah -> kunci %d" % c.key_value())
	await process_frame
	c._check()
	await create_timer(1.2).timeout
	ck(res["s"] == 1, "cipher solved terpancar")
	# ---- db
	var d := DBRelationPuzzle.new(); d.size = Vector2(1248, 620); host.add_child(d)
	d.setup({"tables":[
		{"name":"pelanggan","cols":[{"n":"id","pk":true},{"n":"nama"}],"rows":[[1,"Sari"]]},
		{"name":"pesanan","cols":[{"n":"id","pk":true},{"n":"id_pelanggan","fk":true}],"rows":[[10,1]]}],
		"links":[{"a":"pesanan.id_pelanggan","b":"pelanggan.id","card":"N:1"}]})
	var r2 := {"s":0,"w":0}
	d.solved.connect(func(): r2["s"] += 1)
	d.wrong.connect(func(_m): r2["w"] += 1)
	await process_frame; await process_frame
	d._check(); ck(r2["w"] == 1, "db kosong -> wrong")
	# salah: id -> id
	var a: Rect2 = d._col_rect["pelanggan.id"]; var b: Rect2 = d._col_rect["pesanan.id"]
	mb(d, a.get_center(), true); mm(d, b.get_center()); mb(d, b.get_center(), false)
	ck(d.links.size() == 1, "garis salah terpasang")
	d._check(); ck(r2["w"] == 2 and r2["s"] == 0, "db garis salah -> wrong")
	# hapus lewat tombol x
	var mid: Vector2 = d._mid("pelanggan.id", "pesanan.id")
	mb(d, mid, true)
	ck(d.links.size() == 0, "klik x hapus garis")
	# benar
	var f: Rect2 = d._col_rect["pesanan.id_pelanggan"]
	mb(d, f.get_center(), true); mm(d, a.get_center()); mb(d, a.get_center(), false)
	d._check()
	await create_timer(1.2).timeout
	ck(r2["s"] == 1, "db benar -> solved")
	# ---- os
	var o := OSSchedulerPuzzle.new(); o.size = Vector2(1248, 620); host.add_child(o)
	o.setup({"procs":[{"n":"P1","burst":6},{"n":"P2","burst":2},{"n":"P3","burst":4}],"order":["P2","P3","P1"]})
	var r3 := {"s":0,"w":0}
	o.solved.connect(func(): r3["s"] += 1)
	o.wrong.connect(func(_m): r3["w"] += 1)
	await process_frame; await process_frame
	o._run(); ck(r3["w"] == 0 and r3["s"] == 0, "os belum lengkap -> tidak menilai")
	# susun salah: P1,P2,P3
	for n in ["P1","P2","P3"]:
		var p: Dictionary = o._proc(n)
		mb(o, p["cur"] + Vector2(5, 5), true)
		for i in 40: await process_frame
	ck(o.line == ["P1","P2","P3"], "garis waktu %s" % str(o.line))
	ck(absf(o._sched["_avg"] - 14.0/3.0) < 0.01, "avg tunggu FCFS 4.67 -> %.2f" % o._sched["_avg"])
	o._run()
	await create_timer(4.6).timeout
	ck(r3["w"] == 1 and r3["s"] == 0, "os urutan salah -> wrong")
	o._clear()
	for i in 30: await process_frame
	for n in ["P2","P3","P1"]:
		var p: Dictionary = o._proc(n)
		mb(o, p["cur"] + Vector2(5, 5), true)
		for i in 30: await process_frame
	ck(absf(o._sched["_avg"] - 8.0/3.0) < 0.01, "avg tunggu SJF 2.67")
	o._run()
	await create_timer(4.6).timeout
	await create_timer(1.2).timeout
	ck(r3["s"] == 1, "os benar -> solved")
	print("FAILS=", fails)
	quit(fails)
