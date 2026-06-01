extends Button
class_name PrimaryButton
## Big red CONFIRM-style button. Bounces on press.

@export var label_text: String = "CONFIRM" :
	set(v):
		label_text = v
		text = v

func _ready() -> void:
	text = label_text
	custom_minimum_size = Vector2(220, 64)
	_apply_style()
	pressed.connect(_bounce)
	mouse_entered.connect(func(): _set_hover(true))
	mouse_exited.connect(func(): _set_hover(false))


func _apply_style() -> void:
	add_theme_font_size_override("font_size", GameTheme.FONT_SIZE_LG)
	add_theme_color_override("font_color", GameTheme.COLOR_TEXT_LIGHT)
	add_theme_color_override("font_pressed_color", GameTheme.COLOR_TEXT_LIGHT)
	add_theme_color_override("font_hover_color", GameTheme.COLOR_TEXT_LIGHT)

	var normal := GameTheme.panel(GameTheme.COLOR_PRIMARY, GameTheme.COLOR_PRIMARY_DARK, GameTheme.RADIUS_MD, 3)
	var hover := GameTheme.panel(GameTheme.COLOR_PRIMARY.lightened(0.06), GameTheme.COLOR_PRIMARY_DARK, GameTheme.RADIUS_MD, 3)
	var pressed_sb := GameTheme.panel(GameTheme.COLOR_PRIMARY_DARK, GameTheme.COLOR_PRIMARY_DARK, GameTheme.RADIUS_MD, 3)
	var disabled := GameTheme.panel(GameTheme.COLOR_PRIMARY.darkened(0.3), GameTheme.COLOR_PRIMARY_DARK, GameTheme.RADIUS_MD, 3)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("pressed", pressed_sb)
	add_theme_stylebox_override("disabled", disabled)
	add_theme_stylebox_override("focus", hover)


func _set_hover(_h: bool) -> void:
	pivot_offset = size / 2


func _bounce() -> void:
	pivot_offset = size / 2
	scale = Vector2(0.94, 0.94)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
