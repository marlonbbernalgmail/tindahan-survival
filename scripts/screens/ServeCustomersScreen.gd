extends Control
## ServeCustomersScreen - Customers arrive one by one. Player taps product to sell.
## Handles: Sold/profit coin pop, Extra Sale, Missed Sale, Suki Customer, day end.

var _customer_slot: Control
var _product_row: HBoxContainer
var _product_cards: Array[ProductCard] = []
var _skip_btn: SecondaryButton
var _customers_left_label: Label
var _current_buyer_id: String = ""
var _current_customer_card: CustomerCard = null
var _current_demand_extra: bool = false       # this buyer wants 2 items
var _served_count: int = 0
var _total_buyers: int = 5
var _resolving: bool = false                  # block input during sell animation


func _ready() -> void:
	_total_buyers = int(GameData.level1.get("buyersPerDay", 5))
	_build()
	_next_customer()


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

	var bar := TopStatusBar.new()
	bar.stage_label_text = "Open Store"
	col.add_child(bar)

	# Header sign
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_WOOD, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_MD, 3))
	var head_lbl := Label.new()
	head_lbl.text = "🛎  SERVE CUSTOMERS"
	head_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(head_lbl, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_COIN, true)
	header.add_child(head_lbl)
	col.add_child(header)

	# Customers left
	_customers_left_label = Label.new()
	_customers_left_label.text = "Customer 1 of %d" % _total_buyers
	_customers_left_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(_customers_left_label, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED, true)
	col.add_child(_customers_left_label)

	# Customer slot (will get CustomerCard added)
	_customer_slot = Control.new()
	_customer_slot.custom_minimum_size = Vector2(0, 220)
	col.add_child(_customer_slot)

	# Your stocks label
	var stock_lbl := Label.new()
	stock_lbl.text = "YOUR STOCKS · tap to sell"
	stock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(stock_lbl, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED, true)
	col.add_child(stock_lbl)

	# Product row (sell mode)
	_product_row = HBoxContainer.new()
	_product_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_product_row.add_theme_constant_override("separation", 10)
	col.add_child(_product_row)
	for p in GameData.products:
		var pc := ProductCard.new()
		pc.setup_sell(String(p["id"]))
		pc.sold.connect(_on_product_tapped)
		_product_cards.append(pc)
		_product_row.add_child(pc)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)

	_skip_btn = SecondaryButton.new()
	_skip_btn.label_text = "SKIP CUSTOMER"
	_skip_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_skip_btn.pressed.connect(_on_skip_pressed)
	col.add_child(_skip_btn)


## --- Customer flow ---
func _next_customer() -> void:
	if _served_count >= _total_buyers:
		# day complete
		_finish_day()
		return

	_customers_left_label.text = "Customer %d of %d" % [_served_count + 1, _total_buyers]
	_current_buyer_id = _pick_buyer_id()
	var day_cfg := GameData.get_day_config(GameState.current_day)
	_current_demand_extra = randf() < float(day_cfg.get("extraSaleChance", 0.0))

	if _current_customer_card and is_instance_valid(_current_customer_card):
		_current_customer_card.queue_free()
	_current_customer_card = CustomerCard.new()
	_current_customer_card.setup(_current_buyer_id)
	_current_customer_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_customer_slot.add_child(_current_customer_card)
	# Apply dialogue tweak if "extra" demand
	if _current_demand_extra:
		var buyer := GameData.get_buyer(_current_buyer_id)
		var dialogue := String(buyer.get("dialogue", ""))
		_current_customer_card._bubble_label.text = dialogue + " (x2 po!)"
	_current_customer_card.play_slide_in()
	_resolving = false


func _pick_buyer_id() -> String:
	# Day 1: skew toward easy products player likely has
	var day := GameState.current_day
	var day_cfg := GameData.get_day_config(day)
	var miss_chance: float = float(day_cfg.get("missChance", 0.0))
	# Build a shortlist of buyers whose preferred product is in stock if RNG says don't miss
	var in_stock_buyers: Array = []
	var oos_buyers: Array = []
	for b in GameData.buyers:
		var has_stock := false
		for pid in b.get("preferredProducts", []):
			if GameState.get_stock(String(pid)) > 0:
				has_stock = true
				break
		(in_stock_buyers if has_stock else oos_buyers).append(b)
	var pool: Array = in_stock_buyers
	if oos_buyers.size() > 0 and randf() < miss_chance:
		pool = oos_buyers
	if pool.is_empty():
		pool = GameData.buyers
	return String(pool[randi() % pool.size()]["id"])


func _on_product_tapped(product_id: String) -> void:
	if _resolving:
		return
	var buyer := GameData.get_buyer(_current_buyer_id)
	var prefs: Array = buyer.get("preferredProducts", [])
	if product_id not in prefs:
		# Wrong product — don't waste stock. Gentle nudge.
		_toast("Not what they want", "%s wants %s." % [String(buyer.get("name", "Buyer")), _name_list(prefs)], NotificationToast.Tone.INFO, 1.3)
		return

	_resolving = true
	# First sale
	_perform_sale(product_id)

	if _current_demand_extra:
		# Try to sell a second one — same product if available
		await get_tree().create_timer(0.35).timeout
		if GameState.get_stock(product_id) > 0:
			_perform_sale(product_id)
			GameState.record_extra_sale()
			_toast("Extra Sale!", "Buyer took 2 items.", NotificationToast.Tone.GOOD, 1.4)

	# Suki Customer milestone (every 3 sales total)
	if GameState.day_units_sold > 0 and GameState.day_units_sold % 3 == 0:
		GameState.add_trust(1)
		_toast("Suki Customer!", "Trust +1", NotificationToast.Tone.SUKI, 1.4)

	await _exit_current_customer()
	_served_count += 1
	_next_customer()


func _on_skip_pressed() -> void:
	if _resolving or _current_customer_card == null:
		return
	_resolving = true
	# count as missed sale
	var buyer := GameData.get_buyer(_current_buyer_id)
	var prefs: Array = buyer.get("preferredProducts", [])
	if prefs.size() > 0:
		var miss_p := String(prefs[0])
		var sell_p := int(GameData.get_product(miss_p).get("sellPrice", 0))
		var base_p := int(GameData.get_product(miss_p).get("baseBuyPrice", 0))
		GameState.record_missed(miss_p)
		_toast("Missed Sale", "You could have earned ₱%d profit." % max(0, sell_p - base_p), NotificationToast.Tone.BAD, 1.6)
	await _exit_current_customer()
	_served_count += 1
	_next_customer()


func _perform_sale(product_id: String) -> void:
	var profit := GameState.sell_one(product_id)
	# find the product card to anchor effects
	var card: ProductCard = null
	for pc in _product_cards:
		if pc.product_id == product_id:
			card = pc
			break
	if card:
		card.play_sold_stamp()
		# coin popup over the card
		var coin := CoinPopup.new()
		var card_center := card.global_position + card.size / 2 - global_position
		coin.show_at(self, card_center + Vector2(0, -10), "+₱%d" % int(GameData.get_product(product_id).get("sellPrice", 0)))
		# profit text slightly offset
		var profit_text := CoinPopup.new()
		profit_text.show_at(self, card_center + Vector2(0, 20), "Profit +₱%d" % profit, GameTheme.COLOR_GOOD)
	_toast("Sold!", "Profit +₱%d" % profit, NotificationToast.Tone.GOOD, 1.0)


func _exit_current_customer() -> void:
	if _current_customer_card == null:
		return
	var t := _current_customer_card.play_slide_out()
	await t.finished
	if is_instance_valid(_current_customer_card):
		_current_customer_card.queue_free()
		_current_customer_card = null


func _finish_day() -> void:
	# Bankruptcy fail check
	if GameState.cash <= 0 and GameState.total_stock_units() == 0:
		_toast("Try Again", "You ran out of cash.", NotificationToast.Tone.BAD, 2.0)
		await get_tree().create_timer(2.0).timeout
		SceneRouter.goto_home()
		return
	SceneRouter.goto_report()


func _toast(title: String, sub: String, tone: int, duration: float = 1.4) -> void:
	var main_node := get_tree().root.get_node_or_null("Main")
	if main_node == null:
		return
	var layer: Node = main_node.get_node_or_null("ToastLayer")
	if layer == null:
		return
	var toast := NotificationToast.new()
	layer.add_child(toast)
	toast.position = Vector2((get_viewport_rect().size.x - 280) / 2, 80)
	toast.custom_minimum_size = Vector2(280, 0)
	toast.show_toast(title, sub, tone, duration)


func _name_list(ids: Array) -> String:
	var names: Array[String] = []
	for id in ids:
		names.append(String(GameData.get_product(String(id)).get("name", id)))
	return ", ".join(names)
