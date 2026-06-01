extends HBoxContainer
class_name ProgressDots
## Row of dots for day progress: ● ○ ○

@export var total: int = 3 :
	set(v):
		total = v
		_rebuild()

@export var current: int = 1 :
	set(v):
		current = v
		_rebuild()


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	alignment = BoxContainer.ALIGNMENT_CENTER
	_rebuild()


func set_progress(cur: int, tot: int) -> void:
	total = tot
	current = cur
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	for i in range(total):
		var dot := PanelContainer.new()
		dot.custom_minimum_size = Vector2(32, 32)
		var col: Color = GameTheme.COLOR_PRIMARY if i + 1 == current else (
			GameTheme.COLOR_START if i + 1 < current else GameTheme.COLOR_CARD_BORDER
		)
		dot.add_theme_stylebox_override("panel", GameTheme.panel(col, GameTheme.COLOR_WOOD_DARK, 16, 2))
		var lbl := Label.new()
		lbl.text = str(i + 1)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		GameTheme.style_label(lbl, 14, GameTheme.COLOR_TEXT_LIGHT, true)
		dot.add_child(lbl)
		add_child(dot)
