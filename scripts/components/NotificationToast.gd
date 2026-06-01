extends PanelContainer
class_name NotificationToast
## Toast pop-up: "Smart Buy!", "Extra Sale!", "Missed Sale", "Suki Customer!".
## Slides from top, holds, fades out.

enum Tone { GOOD, INFO, BAD, SUKI }

var _label: Label
var _icon_label: Label
var _vbox: VBoxContainer


func show_toast(title: String, subtitle: String = "", tone: Tone = Tone.GOOD, duration: float = 1.6) -> void:
	_clear()
	_apply_tone(tone)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)

	_icon_label = Label.new()
	_icon_label.text = _icon_for(tone)
	GameTheme.style_label(_icon_label, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_TEXT)
	row.add_child(_icon_label)

	_vbox = VBoxContainer.new()
	_vbox.add_theme_constant_override("separation", 0)
	row.add_child(_vbox)

	_label = Label.new()
	_label.text = title
	GameTheme.style_label(_label, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	_vbox.add_child(_label)

	if subtitle != "":
		var sub := Label.new()
		sub.text = subtitle
		GameTheme.style_label(sub, 16, GameTheme.COLOR_TEXT_MUTED)
		_vbox.add_child(sub)

	_play_anim(duration)


func _apply_tone(tone: Tone) -> void:
	var bg: Color
	var border: Color
	match tone:
		Tone.GOOD:
			bg = GameTheme.COLOR_TOAST_GOOD
			border = GameTheme.COLOR_GOOD
		Tone.INFO:
			bg = GameTheme.COLOR_TOAST_INFO
			border = GameTheme.COLOR_ACCENT
		Tone.BAD:
			bg = GameTheme.COLOR_TOAST_BAD
			border = GameTheme.COLOR_BAD
		Tone.SUKI:
			bg = GameTheme.COLOR_TOAST_SUKI
			border = GameTheme.COLOR_PRIMARY
	add_theme_stylebox_override("panel", GameTheme.panel(bg, border, GameTheme.RADIUS_MD, 2))


func _icon_for(tone: Tone) -> String:
	match tone:
		Tone.GOOD: return "✅"
		Tone.INFO: return "⭐"
		Tone.BAD: return "💔"
		Tone.SUKI: return "💖"
	return "✨"


func _play_anim(duration: float) -> void:
	modulate.a = 0.0
	pivot_offset = size / 2
	scale = Vector2(0.9, 0.9)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 1.0, 0.18)
	t.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain().tween_interval(duration)
	t.chain().tween_property(self, "modulate:a", 0.0, 0.25)
	t.chain().tween_callback(queue_free)


func _clear() -> void:
	for c in get_children():
		c.queue_free()
