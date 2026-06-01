extends PanelContainer
class_name TopStatusBar
## Top bar showing Day, Stage, Cash, Trust. Listens to GameState signals.

@export var stage_label_text: String = "Morning"

var _cash_label: Label
var _trust_label: Label
var _day_label: Label
var _stage_label: Label


func _ready() -> void:
	add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_WOOD_LIGHT, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_MD, 3))
	custom_minimum_size = Vector2(0, 86)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(row)

	# Day pill
	var day_pill := _pill("📅", "Day 1", GameTheme.COLOR_CARD)
	row.add_child(day_pill["root"])
	_day_label = day_pill["value"]

	# Stage pill
	var stage_pill := _pill("⏰", stage_label_text, GameTheme.COLOR_CARD)
	row.add_child(stage_pill["root"])
	_stage_label = stage_pill["value"]

	# Cash pill
	var cash_pill := _pill("💰", "₱500", GameTheme.COLOR_COIN.lightened(0.25))
	row.add_child(cash_pill["root"])
	_cash_label = cash_pill["value"]

	# Trust pill
	var trust_pill := _pill("❤", "100", GameTheme.COLOR_TOAST_BAD)
	row.add_child(trust_pill["root"])
	_trust_label = trust_pill["value"]

	# Initial sync + signal hookup
	_on_cash_changed(GameState.cash)
	_on_trust_changed(GameState.trust)
	_on_day_changed(GameState.current_day)
	GameState.cash_changed.connect(_on_cash_changed)
	GameState.trust_changed.connect(_on_trust_changed)
	GameState.day_changed.connect(_on_day_changed)


func set_stage(s: String) -> void:
	if _stage_label:
		_stage_label.text = s


func _pill(icon: String, value: String, bg: Color) -> Dictionary:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", GameTheme.panel(bg, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_SM, 2))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	pc.add_child(hb)
	var icon_lbl := Label.new()
	icon_lbl.text = icon
	GameTheme.style_label(icon_lbl, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT)
	hb.add_child(icon_lbl)
	var val_lbl := Label.new()
	val_lbl.text = value
	GameTheme.style_label(val_lbl, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	hb.add_child(val_lbl)
	return {"root": pc, "value": val_lbl}


func _on_cash_changed(v: int) -> void:
	if _cash_label:
		_cash_label.text = "₱%d" % v


func _on_trust_changed(v: int) -> void:
	if _trust_label:
		_trust_label.text = str(v)


func _on_day_changed(v: int) -> void:
	if _day_label:
		_day_label.text = "Day %d/%d" % [v, GameState.total_days]
