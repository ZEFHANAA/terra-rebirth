extends Control
## Popup singkat saat quest selesai dan uang diterima.

var _panel: PanelContainer
var _title: Label
var _amount: Label
var _tw: Tween

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiKit.panel_style(Color(0.055, 0.10, 0.13, 0.97), UiKit.ACCENT, 12, 2))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_panel.offset_left = -145
	_panel.offset_right = 145
	_panel.offset_top = 148
	_panel.offset_bottom = 218
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	var box := UiKit.vbox(2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(box)
	_title = UiKit.kicker("QUEST SELESAI", UiKit.ACCENT, 10)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_amount = UiKit.title("+15 UANG", 20, UiKit.GOLD)
	_amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_amount)

func show_reward(amount: int) -> void:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_amount.text = "+%d UANG" % amount
	visible = true
	modulate.a = 0.0
	_tw = create_tween()
	_tw.tween_property(self, "modulate:a", 1.0, 0.18)
	_tw.tween_interval(1.4)
	_tw.tween_property(self, "modulate:a", 0.0, 0.35)
	_tw.tween_callback(func(): visible = false)
