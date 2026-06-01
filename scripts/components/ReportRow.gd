extends HBoxContainer
class_name ReportRow
## A "Total Sales ... ₱240" style report line. Animates count-up.

@export var label_text: String = "Label"
@export var value_text: String = "0"
@export var value_color: Color = Color("#2C1810")

var _label: Label
var _value: Label


func setup(lbl: String, val: String, col: Color = Color("#2C1810")) -> void:
	label_text = lbl
	value_text = val
	value_color = col
	if is_inside_tree():
		_apply()


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	if _label == null:
		_build()
	_apply()


func _build() -> void:
	_label = Label.new()
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameTheme.style_label(_label, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT)
	add_child(_label)

	_value = Label.new()
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	GameTheme.style_label(_value, GameTheme.FONT_SIZE_MD, value_color, true)
	add_child(_value)


func _apply() -> void:
	if _label:
		_label.text = label_text
	if _value:
		_value.text = value_text
		_value.add_theme_color_override("font_color", value_color)


## Count-up animation: tweens from 0 → final integer value, with "₱" prefix optional.
func play_count_up(final_value: int, prefix: String = "₱", duration: float = 0.7) -> void:
	if _value == null:
		_build()
	var start_v := 0
	var t := create_tween()
	t.tween_method(func(v: float):
		_value.text = "%s%d" % [prefix, int(round(v))]
	, float(start_v), float(final_value), duration).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
