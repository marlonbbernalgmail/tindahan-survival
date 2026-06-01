extends PanelContainer
class_name ProductCard
## Product card. Shows emoji icon, name, sell/buy price, stock badge.
## Two modes:
##   MODE_SHOP   - shows buy price + qty stepper (for BuyStockScreen)
##   MODE_SELL   - shows sell price + stock count + tap-to-sell
##   MODE_REPORT - read-only (unsold list)

signal qty_changed(product_id: String, qty: int)
signal sold(product_id: String)

enum Mode { SHOP, SELL, REPORT }

@export var product_id: String = ""
@export var mode: Mode = Mode.SHOP

var _supplier_price: int = -1  # used by SHOP mode (override of base)
var _supplier_available: int = -1
var _qty: int = 0
var _qty_label: Label
var _stock_label: Label
var _price_label: Label
var _sold_stamp: Label
var _bg_panel: StyleBoxFlat


func setup_shop(pid: String, supplier_price: int, available: int) -> void:
	product_id = pid
	mode = Mode.SHOP
	_supplier_price = supplier_price
	_supplier_available = available
	_qty = 0
	if is_inside_tree():
		_rebuild()


func setup_sell(pid: String) -> void:
	product_id = pid
	mode = Mode.SELL
	if is_inside_tree():
		_rebuild()


func setup_report(pid: String) -> void:
	product_id = pid
	mode = Mode.REPORT
	if is_inside_tree():
		_rebuild()


func get_qty() -> int:
	return _qty


func reset_qty() -> void:
	_qty = 0
	if _qty_label:
		_qty_label.text = "0"


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	custom_minimum_size = Vector2(100, 150)
	_bg_panel = GameTheme.card_style()
	add_theme_stylebox_override("panel", _bg_panel)

	var product: Dictionary = GameData.get_product(product_id)
	if product.is_empty():
		return

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	add_child(vb)

	# Emoji icon
	var icon := Label.new()
	icon.text = String(product.get("emoji", "📦"))
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(icon, 44, GameTheme.COLOR_TEXT)
	vb.add_child(icon)

	# Name
	var name_lbl := Label.new()
	name_lbl.text = String(product.get("name", product_id))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(name_lbl, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT, true)
	vb.add_child(name_lbl)

	match mode:
		Mode.SHOP:
			var price := _supplier_price if _supplier_price >= 0 else int(product.get("baseBuyPrice", 0))
			_price_label = Label.new()
			_price_label.text = "₱%d" % price
			_price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			GameTheme.style_label(_price_label, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_WOOD_DARK, true)
			vb.add_child(_price_label)

			var avail_lbl := Label.new()
			avail_lbl.text = "Available: %d" % _supplier_available
			avail_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			GameTheme.style_label(avail_lbl, 14, GameTheme.COLOR_TEXT_MUTED)
			vb.add_child(avail_lbl)

			var stepper := HBoxContainer.new()
			stepper.alignment = BoxContainer.ALIGNMENT_CENTER
			stepper.add_theme_constant_override("separation", 6)
			vb.add_child(stepper)

			var minus := Button.new()
			minus.text = "−"
			minus.custom_minimum_size = Vector2(38, 38)
			_style_step(minus)
			minus.pressed.connect(func(): _change_qty(-1))
			stepper.add_child(minus)

			_qty_label = Label.new()
			_qty_label.text = "0"
			_qty_label.custom_minimum_size = Vector2(34, 0)
			_qty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			GameTheme.style_label(_qty_label, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
			stepper.add_child(_qty_label)

			var plus := Button.new()
			plus.text = "+"
			plus.custom_minimum_size = Vector2(38, 38)
			_style_step(plus, true)
			plus.pressed.connect(func(): _change_qty(1))
			stepper.add_child(plus)

		Mode.SELL:
			_price_label = Label.new()
			_price_label.text = "₱%d" % int(product.get("sellPrice", 0))
			_price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			GameTheme.style_label(_price_label, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_GOOD, true)
			vb.add_child(_price_label)

			_stock_label = Label.new()
			_stock_label.text = "x%d" % GameState.get_stock(product_id)
			_stock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			GameTheme.style_label(_stock_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED, true)
			vb.add_child(_stock_label)

			# whole card is tap-to-sell (guard against double-connect on rebuild)
			if not gui_input.is_connected(_on_card_input):
				gui_input.connect(_on_card_input)
			if not GameState.stock_changed.is_connected(_on_stock_changed):
				GameState.stock_changed.connect(_on_stock_changed)

			# sold stamp overlay (centered)
			var stamp_holder := CenterContainer.new()
			stamp_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			stamp_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(stamp_holder)
			_sold_stamp = Label.new()
			_sold_stamp.text = "SOLD!"
			GameTheme.style_label(_sold_stamp, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_PRIMARY, true)
			_sold_stamp.modulate.a = 0.0
			_sold_stamp.rotation = -0.2
			stamp_holder.add_child(_sold_stamp)

		Mode.REPORT:
			_stock_label = Label.new()
			_stock_label.text = "x%d unsold" % GameState.get_stock(product_id)
			_stock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			GameTheme.style_label(_stock_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
			vb.add_child(_stock_label)


func _style_step(b: Button, accent: bool = false) -> void:
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", GameTheme.COLOR_TEXT_LIGHT)
	var bg: Color = GameTheme.COLOR_PRIMARY if accent else GameTheme.COLOR_TEXT_MUTED
	var br: Color = GameTheme.COLOR_PRIMARY_DARK if accent else GameTheme.COLOR_WOOD_DARK
	b.add_theme_stylebox_override("normal", GameTheme.panel(bg, br, GameTheme.RADIUS_SM, 2))
	b.add_theme_stylebox_override("hover", GameTheme.panel(bg.lightened(0.06), br, GameTheme.RADIUS_SM, 2))
	b.add_theme_stylebox_override("pressed", GameTheme.panel(bg.darkened(0.15), br, GameTheme.RADIUS_SM, 2))
	b.add_theme_stylebox_override("focus", GameTheme.panel(bg, br, GameTheme.RADIUS_SM, 2))


func _change_qty(delta: int) -> void:
	var new_qty: int = _qty + delta
	if new_qty < 0:
		new_qty = 0
	if _supplier_available >= 0 and new_qty > _supplier_available:
		new_qty = _supplier_available
	if new_qty == _qty:
		return
	_qty = new_qty
	_qty_label.text = str(_qty)
	qty_changed.emit(product_id, _qty)


func _on_card_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState.get_stock(product_id) <= 0:
			return
		sold.emit(product_id)


func play_sold_stamp() -> void:
	if _sold_stamp == null:
		return
	_sold_stamp.scale = Vector2(0.4, 0.4)
	_sold_stamp.modulate.a = 1.0
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(_sold_stamp, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_sold_stamp, "modulate:a", 0.0, 0.5).set_delay(0.3)


func _on_stock_changed(pid: String, new_qty: int) -> void:
	if pid != product_id or _stock_label == null:
		return
	_stock_label.text = "x%d" % new_qty
