extends Control
## BuyStockScreen - Pick a supplier, set quantities, checkout.
## Smart Buy detection: if a cheaper-than-base price was used, fire toast.

var _selected_supplier_id: String = ""
var _supplier_cards: Array[SupplierCard] = []
var _product_cards: Array[ProductCard] = []
var _total_label: Label
var _checkout_btn: PrimaryButton
var _hint_label: Label


func _ready() -> void:
	_build()
	_select_supplier(GameData.suppliers[0]["id"])
	_maybe_show_day_hint()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = GameTheme.COLOR_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 16)
	root.add_theme_constant_override("margin_right", 16)
	root.add_theme_constant_override("margin_top", 18)
	root.add_theme_constant_override("margin_bottom", 18)
	add_child(root)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	root.add_child(col)

	# Top status bar
	var bar := TopStatusBar.new()
	bar.stage_label_text = "Morning"
	col.add_child(bar)

	# Header sign: BUY STOCK
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_WOOD, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_MD, 3))
	var head_lbl := Label.new()
	head_lbl.text = "🛒  BUY STOCK"
	head_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(head_lbl, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_COIN, true)
	header.add_child(head_lbl)
	col.add_child(header)

	# Sub-label
	var sub := Label.new()
	sub.text = "Choose a supplier to buy stocks"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(sub, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
	col.add_child(sub)

	# Supplier row
	var supplier_row := HBoxContainer.new()
	supplier_row.alignment = BoxContainer.ALIGNMENT_CENTER
	supplier_row.add_theme_constant_override("separation", 10)
	col.add_child(supplier_row)
	for s in GameData.suppliers:
		var card := SupplierCard.new()
		card.setup(String(s["id"]))
		card.selected.connect(_select_supplier)
		_supplier_cards.append(card)
		supplier_row.add_child(card)

	# Hint
	_hint_label = Label.new()
	_hint_label.text = ""
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	GameTheme.style_label(_hint_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_ACCENT, true)
	col.add_child(_hint_label)

	# Section label
	var prod_label := Label.new()
	prod_label.text = "Tap + / − to set quantities"
	prod_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(prod_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
	col.add_child(prod_label)

	# Products grid (3 cards horizontal)
	var prod_row := HBoxContainer.new()
	prod_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prod_row.add_theme_constant_override("separation", 10)
	col.add_child(prod_row)
	for p in GameData.products:
		var pc := ProductCard.new()
		pc.qty_changed.connect(func(_pid, _q): _update_total())
		_product_cards.append(pc)
		prod_row.add_child(pc)

	# Spacer push
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)

	# Total + checkout
	var bottom := PanelContainer.new()
	bottom.add_theme_stylebox_override("panel", GameTheme.card_style())
	var bottom_col := VBoxContainer.new()
	bottom_col.add_theme_constant_override("separation", 8)
	bottom.add_child(bottom_col)
	col.add_child(bottom)

	var total_row := HBoxContainer.new()
	bottom_col.add_child(total_row)
	var t_lbl := Label.new()
	t_lbl.text = "TOTAL COST:"
	t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameTheme.style_label(t_lbl, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	total_row.add_child(t_lbl)
	_total_label = Label.new()
	_total_label.text = "₱0"
	GameTheme.style_label(_total_label, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_WOOD_DARK, true)
	total_row.add_child(_total_label)

	_checkout_btn = PrimaryButton.new()
	_checkout_btn.label_text = "CHECKOUT"
	_checkout_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_checkout_btn.pressed.connect(_on_checkout_pressed)
	bottom_col.add_child(_checkout_btn)


func _select_supplier(sid: String) -> void:
	_selected_supplier_id = sid
	for c in _supplier_cards:
		c.is_selected = (c.supplier_id == sid)
	# Re-setup product cards with this supplier's prices/availability
	var supplier := GameData.get_supplier(sid)
	var stock_map: Dictionary = supplier.get("stock", {})
	for i in _product_cards.size():
		var pid: String = String(GameData.products[i]["id"])
		var entry: Dictionary = stock_map.get(pid, {})
		var price: int = int(entry.get("price", GameData.products[i].get("baseBuyPrice", 0)))
		var available: int = int(entry.get("available", 0))
		_product_cards[i].setup_shop(pid, price, available)
	_update_total()


func _maybe_show_day_hint() -> void:
	var day_cfg := GameData.get_day_config(GameState.current_day)
	var hint: String = String(day_cfg.get("tutorialHint", ""))
	if hint != "":
		_hint_label.text = "💡  " + hint


func _update_total() -> void:
	var total := 0
	var supplier := GameData.get_supplier(_selected_supplier_id)
	var stock_map: Dictionary = supplier.get("stock", {})
	for pc in _product_cards:
		var price: int = int(stock_map.get(pc.product_id, {}).get("price", 0))
		total += price * pc.get_qty()
	_total_label.text = "₱%d" % total
	_total_label.add_theme_color_override(
		"font_color",
		GameTheme.COLOR_BAD if total > GameState.cash else GameTheme.COLOR_WOOD_DARK
	)
	_checkout_btn.disabled = total <= 0 or total > GameState.cash


func _on_checkout_pressed() -> void:
	var supplier := GameData.get_supplier(_selected_supplier_id)
	var stock_map: Dictionary = supplier.get("stock", {})
	var total := 0
	var smart_savings := 0
	for pc in _product_cards:
		var qty: int = pc.get_qty()
		if qty <= 0:
			continue
		var pid: String = pc.product_id
		var entry: Dictionary = stock_map.get(pid, {})
		var price: int = int(entry.get("price", 0))
		var base: int = int(GameData.get_product(pid).get("baseBuyPrice", 0))
		if price < base:
			smart_savings += (base - price) * qty
		total += price * qty
		GameState.add_stock(pid, qty, price)

	if total > 0 and GameState.spend_cash(total):
		if smart_savings > 0:
			GameState.record_smart_buy()
			_show_toast("Smart Buy!", "You saved ₱%d." % smart_savings, NotificationToast.Tone.GOOD)
		# Brief delay to let toast show, then go to serving
		await get_tree().create_timer(0.4).timeout
		SceneRouter.goto_serve()


func _show_toast(title: String, sub: String, tone: int) -> void:
	var main_node := get_tree().root.get_node_or_null("Main")
	if main_node == null:
		return
	var layer: Node = main_node.get_node_or_null("ToastLayer")
	if layer == null:
		return
	var toast := NotificationToast.new()
	layer.add_child(toast)
	toast.position = Vector2((get_viewport_rect().size.x - 280) / 2, 100)
	toast.custom_minimum_size = Vector2(280, 0)
	toast.show_toast(title, sub, tone)
