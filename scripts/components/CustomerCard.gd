extends Control
class_name CustomerCard
## Customer avatar + name + dialogue bubble. Slides in from the right.

@export var buyer_id: String = ""

var _avatar_label: Label
var _name_label: Label
var _bubble: PanelContainer
var _bubble_label: Label
var _avatar_bg: PanelContainer


func setup(bid: String) -> void:
	buyer_id = bid
	if is_inside_tree():
		_rebuild()


func _ready() -> void:
	custom_minimum_size = Vector2(0, 220)
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	var b: Dictionary = GameData.get_buyer(buyer_id)
	if b.is_empty():
		return

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(row)

	# Avatar block
	var av_col := VBoxContainer.new()
	av_col.alignment = BoxContainer.ALIGNMENT_BEGIN
	av_col.add_theme_constant_override("separation", 4)
	row.add_child(av_col)

	_avatar_bg = PanelContainer.new()
	_avatar_bg.custom_minimum_size = Vector2(110, 110)
	var c := Color(String(b.get("color", "#FAD79A")))
	_avatar_bg.add_theme_stylebox_override("panel", GameTheme.panel(c, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_LG, 3))
	_avatar_label = Label.new()
	_avatar_label.text = String(b.get("avatarEmoji", "🙂"))
	_avatar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_avatar_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	GameTheme.style_label(_avatar_label, 64, GameTheme.COLOR_TEXT)
	_avatar_bg.add_child(_avatar_label)
	av_col.add_child(_avatar_bg)

	_name_label = Label.new()
	_name_label.text = String(b.get("name", buyer_id))
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.custom_minimum_size = Vector2(110, 0)
	GameTheme.style_label(_name_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT, true)
	av_col.add_child(_name_label)

	# Dialogue bubble
	_bubble = PanelContainer.new()
	_bubble.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_CARD, GameTheme.COLOR_CARD_BORDER, GameTheme.RADIUS_MD, 2))
	_bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bubble.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bubble_label = Label.new()
	_bubble_label.text = String(b.get("dialogue", "Pabili po..."))
	_bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	GameTheme.style_label(_bubble_label, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	_bubble.add_child(_bubble_label)
	row.add_child(_bubble)


func play_slide_in() -> void:
	modulate.a = 0.0
	position.x += 180
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 1.0, 0.25)
	t.tween_property(self, "position:x", position.x - 180, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func play_slide_out() -> Tween:
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "modulate:a", 0.0, 0.18)
	t.tween_property(self, "position:x", position.x - 200, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	return t
