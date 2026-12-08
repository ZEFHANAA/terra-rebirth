# Puzzle Visual Terra Rebirth

Tiga puzzle interaktif pengganti kuis kotak-kotak. Semuanya digambar lewat kode (tanpa aset gambar baru), jadi aman untuk laporan dan ikut tema warna tiap wilayah.

| Map | Puzzle | File | Cara main |
| --- | --- | --- | --- |
| Candi Kuno (Kriptografi) | **Cakram Sandi** | `cipher_wheel.gd` | Tarik cakram dalam (mouse/sentuh), roda mouse, tombol Putar ±1, atau panah kiri/kanan. Pesan terbaca langsung di kanan; tekan **Buka Gembok**. |
| Hutan Pengetahuan (Basis Data) | **Relasi Tabel (ERD)** | `db_relation.gd` | Tarik garis dari kolom FK ke kolom PK. Isi contoh tabel tampil sebagai bahan menalar. Klik tanda ✕ di tengah garis untuk menghapus. **Periksa Relasi** mewarnai garis benar (hijau) / salah (merah). Setelah benar muncul label kardinalitas (1 / N). |
| Pabrik Limbah (Sistem Operasi) | **Penjadwal CPU (Gantt)** | `os_scheduler.gd` | Klik proses di antrean untuk memasukkannya ke garis waktu CPU. Waktu tunggu tiap proses dan rata-ratanya dihitung langsung. **Jalankan CPU** memutar animasi lalu menilai. |

Berkas: `scripts/ui/visual/` (kelas dasar `visual_puzzle.gd` + tiga puzzle + `visual_puzzle_demo.gd`) dan `scenes/VisualPuzzleDemo.tscn` untuk mencoba semuanya (buka scene, tekan F6).

## Kontrak ke panel tantangan

Setiap puzzle punya tiga hal: `setup(data)`, sinyal `solved`, sinyal `wrong(pesan)`. Puzzle tidak menyentuh nyawa, uang, atau badge; itu tetap urusan `Game`/`puzzle_panel.gd`.

```gdscript
var p: VisualPuzzle = CipherWheelPuzzle.new()   # atau DBRelationPuzzle / OSSchedulerPuzzle
p.font = fontGame                                # opsional (Baloo2)
p.apply_theme("candi")                           # hutan | pabrik | candi | danau | source
body.add_child(p)
p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # BUKAN set_anchors_preset: ukurannya jadi 0
p.setup(data)
p.solved.connect(_on_benar)                      # sudah diberi jeda animasi 0,9 dtk
p.wrong.connect(func(_pesan): _on_salah())       # panel yang memotong nyawa (aturan penalized[cid] tetap)
```

Area yang disarankan: sekitar 1180×560 px (cukup di 1280×720). Kertas soal besar bawaan panel sebaiknya disembunyikan untuk tipe ini, seperti yang sudah dilakukan untuk `wire`.

## Format data (letakkan di `content.gd`)

**Cakram** (pakai tipe `wheel`; panel mengirim properti `data`, dengan sandi dan jawaban dari soal lama):
```gdscript
{ "type": "wheel", "data": {"cipher": "HDUWK", "answer": "EARTH", "title": "Gembok Candi",
  "hint": "Huruf bertanda kuning pada cincin luar adalah huruf pesan."}}
```

**Relasi tabel** (cocok untuk "Kunci Tabel" dan "Relasi Satu ke Banyak"):
```gdscript
{ "type": "relation", "data": {
  "prompt": "Setiap pesanan dibuat oleh satu pelanggan. Hubungkan kolom yang saling menunjuk.",
  "tables": [
    {"name": "pelanggan", "cols": [{"n": "id", "pk": true}, {"n": "nama"}, {"n": "kota"}],
     "rows": [[1, "Sari", "Bogor"], [2, "Budi", "Depok"]]},
    {"name": "pesanan", "cols": [{"n": "id", "pk": true}, {"n": "id_pelanggan", "fk": true}, {"n": "total"}],
     "rows": [[10, 1, 50000], [11, 1, 20000], [12, 2, 35000]]}],
  "links": [{"a": "pesanan.id_pelanggan", "b": "pelanggan.id", "card": "N:1"}]}}
```
Mendukung 1 sampai 3 tabel dan beberapa garis (misalnya tabel penghubung untuk relasi banyak-ke-banyak).

**Penjadwal CPU** (cocok untuk "Urutan Penjadwalan" dan "Memilih Penjadwalan"):
```gdscript
{ "type": "scheduler", "data": {
  "goal": "SJF: proses terpendek dijalankan lebih dulu agar rata-rata tunggu paling kecil.",
  "procs": [{"n": "P1", "burst": 6}, {"n": "P2", "burst": 2}, {"n": "P3", "burst": 4}],
  "order": ["P2", "P3", "P1"]}}
```
Opsi: `"arrive"` per proses (waktu tiba; CPU boleh menganggur), `"by_metric": true` (urutan apa pun yang rata-rata tunggunya sama baiknya dianggap benar), `"shuffle": false`.

## Status pengujian

- Diuji di Godot 4.4.1 headless dengan input mouse tiruan: tarik cakram 3 langkah menghasilkan kunci 3 dan membuka gembok; garis relasi salah ditolak, dihapus lewat ✕, lalu garis benar diterima; urutan FCFS ditolak (rata-rata 4,67) dan SJF diterima (rata-rata 2,67). Skrip uji: `test_visual_puzzles.gd` (jalankan dengan `godot --headless --script`, setelah menyalin ke `res://`).
- Tampilan dirender dan diperiksa lewat tangkapan layar (`preview/`).
- Integrasi pada proyek Terra Rebirth memakai tipe `wheel`, `relation`, dan `scheduler`; payload ditempatkan pada kunci `data`. Implementasi kini menghubungkan sinyal ke alur panel, penalti/fatal failure, dan audit konten.
- Pemeriksaan runtime terintegrasi (AutoTest, audit konten, dan VisualPuzzleDemo) belum dapat dijalankan pada lingkungan Windows ini karena executable Godot tidak ditemukan di PATH maupun lokasi instalasi umum yang diperiksa.
