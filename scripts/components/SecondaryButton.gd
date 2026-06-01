extends Button
class_name SecondaryButton
## Outline / cream secondary button (SKIP, CANCEL, etc.)

enum Variant { NEUTRAL, START, ACCENT }

@export var label_text: String = "CANCEL" :
	set(v):
		label_text = v
		text = v

@export var variant: Variant = Variant.NEUTRAL :
	set(v):
		variant = v
		_apply_style()


func _ready() -> void:
	text = label_text
	custom_minimum_size = Vector2(160, 56)
	_apply_style()
	pressed.connect(_bounce)


func _apply_style() -> void:
	var bg: Color
	var border: Color
	var font_col: Color
	match variant:
		Variant.START:
			bg = GameTheme.COLOR_START
			border = GameTheme.COLOR_START_DARK
			font_col = GameTheme.COLOR_TEXT_LIGHT
		Variant.ACCENT:
			bg = GameTheme.COLOR_ACCENT
			border = GameTheme.COLOR_WOOD_DARK
			font_col = GameTheme.COLOR_TEXT
		_:
			bg = GameTheme.COLOR_CARD
			border = GameTheme.COLOR_CARD_BORDER
			font_col = GameTheme.COLOR_TEXT

	add_theme_font_size_override("font_size", GameTheme.FONT_SIZE_MD)
	add_theme_color_override("font_color", font_col)
	add_theme_color_override("font_pressed_color", font_col)
	add_theme_color_override("font_hover_color", font_col)

	add_theme_stylebox_override("normal", GameTheme.panel(bg, border, GameTheme.RADIUS_MD, 2))
	add_theme_stylebox_override("hover", GameTheme.panel(bg.lightened(0.06), border, GameTheme.RADIUS_MD, 2))
	add_theme_stylebox_override("pressed", GameTheme.panel(bg.darkened(0.15), border, GameTheme.RADIUS_MD, 2))
	add_theme_stylebox_override("focus", GameTheme.panel(bg, border, GameTheme.RADIUS_MD, 2))


func _bounce() -> void:
	pivot_offset = size / 2
	scale = Vector2(0.94, 0.94)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
