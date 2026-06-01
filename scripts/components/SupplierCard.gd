extends PanelContainer
class_name SupplierCard
## Avatar + name + tag. Press to select. Highlights when selected.

signal selected(supplier_id: String)

@export var supplier_id: String = ""
@export var is_selected: bool = false :
	set(v):
		is_selected = v
		_update_visual()

var _name_label: Label
var _tag_label: Label
var _bg: StyleBoxFlat


func setup(sid: String) -> void:
	supplier_id = sid
	if is_inside_tree():
		_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	custom_minimum_size = Vector2(110, 130)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_update_visual()

	var s: Dictionary = GameData.get_supplier(supplier_id)
	if s.is_empty():
		return

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	add_child(vb)

	var avatar_bg := PanelContainer.new()
	avatar_bg.custom_minimum_size = Vector2(64, 64)
	var avatar_color := Color(String(s.get("color", "#F4E6D3")))
	avatar_bg.add_theme_stylebox_override("panel", GameTheme.panel(avatar_color, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_LG, 2))
	var avatar := Label.new()
	avatar.text = String(s.get("avatarEmoji", "🧑"))
	avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	avatar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	GameTheme.style_label(avatar, 36, GameTheme.COLOR_TEXT)
	avatar_bg.add_child(avatar)
	var avatar_holder := CenterContainer.new()
	avatar_holder.add_child(avatar_bg)
	vb.add_child(avatar_holder)

	_name_label = Label.new()
	_name_label.text = String(s.get("name", supplier_id))
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(_name_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT, true)
	vb.add_child(_name_label)

	_tag_label = Label.new()
	var t: String = String(s.get("type", ""))
	_tag_label.text = _tag_text(t)
	_tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(_tag_label, 14, GameTheme.COLOR_TEXT_MUTED)
	vb.add_child(_tag_label)

	# tap handling (guard against double-connect on rebuild)
	if not gui_input.is_connected(_on_input):
		gui_input.connect(_on_input)


func _tag_text(type_id: String) -> String:
	match type_id:
		"balanced": return "Balanced"
		"cheap_limited": return "Cheap • Limited"
		"expensive_reliable": return "Reliable"
		_: return ""


func _update_visual() -> void:
	var border: Color = GameTheme.COLOR_PRIMARY if is_selected else GameTheme.COLOR_CARD_BORDER
	var width: int = 4 if is_selected else 2
	var bg: Color = GameTheme.COLOR_CARD if not is_selected else GameTheme.COLOR_CARD.lightened(0.05)
	add_theme_stylebox_override("panel", GameTheme.panel(bg, border, GameTheme.RADIUS_MD, width))


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected.emit(supplier_id)
