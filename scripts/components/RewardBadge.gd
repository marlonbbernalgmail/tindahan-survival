extends PanelContainer
class_name RewardBadge
## Star-shaped reward badge: "First Sale", "Smart Buyer", etc.

@export var title: String = "First Sale"

var _title_label: Label


func setup(t: String) -> void:
	title = t
	if is_inside_tree():
		_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	custom_minimum_size = Vector2(180, 90)
	add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_COIN, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_LG, 3))

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	add_child(vb)

	var star := Label.new()
	star.text = "⭐"
	star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(star, 32, GameTheme.COLOR_WOOD_DARK)
	vb.add_child(star)

	_title_label = Label.new()
	_title_label.text = title
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(_title_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_WOOD_DARK, true)
	vb.add_child(_title_label)


func play_unlock() -> void:
	pivot_offset = size / 2
	scale = Vector2(0.2, 0.2)
	modulate.a = 0.0
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, 0.25)
