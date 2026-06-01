extends Control
## EndOfDayReportScreen - Numbers count up, badge unlocks, NEXT DAY button.

func _ready() -> void:
	_build()


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = GameTheme.COLOR_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 22)
	root.add_theme_constant_override("margin_right", 22)
	root.add_theme_constant_override("margin_top", 24)
	root.add_theme_constant_override("margin_bottom", 24)
	add_child(root)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	root.add_child(col)

	# Header
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_WOOD, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_MD, 3))
	var title := Label.new()
	title.text = "📋  REPORT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(title, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_COIN, true)
	header.add_child(title)
	col.add_child(header)

	var subtitle := Label.new()
	subtitle.text = "Day %d" % GameState.current_day
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(subtitle, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	col.add_child(subtitle)

	# Report panel
	var report_panel := PanelContainer.new()
	report_panel.add_theme_stylebox_override("panel", GameTheme.card_style())
	var report_col := VBoxContainer.new()
	report_col.add_theme_constant_override("separation", 8)
	report_panel.add_child(report_col)
	col.add_child(report_panel)

	var row_sales := ReportRow.new()
	row_sales.setup("Total Sales", "₱0", GameTheme.COLOR_TEXT)
	report_col.add_child(row_sales)

	var row_profit := ReportRow.new()
	row_profit.setup("Total Profit", "₱0", GameTheme.COLOR_GOOD)
	report_col.add_child(row_profit)

	var row_units := ReportRow.new()
	row_units.setup("Items Sold", "0", GameTheme.COLOR_TEXT)
	report_col.add_child(row_units)

	var row_cash := ReportRow.new()
	row_cash.setup("Cash Left", "₱0", GameTheme.COLOR_WOOD_DARK)
	report_col.add_child(row_cash)

	var row_trust := ReportRow.new()
	row_trust.setup("Trust", str(GameState.trust), GameTheme.COLOR_TRUST)
	report_col.add_child(row_trust)

	# Unsold preview
	var unsold_units := GameState.total_stock_units()
	if unsold_units > 0:
		var unsold_lbl := Label.new()
		unsold_lbl.text = "Unsold items can still be sold tomorrow."
		unsold_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		unsold_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		GameTheme.style_label(unsold_lbl, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
		report_col.add_child(unsold_lbl)

		var unsold_row := HBoxContainer.new()
		unsold_row.alignment = BoxContainer.ALIGNMENT_CENTER
		unsold_row.add_theme_constant_override("separation", 8)
		report_col.add_child(unsold_row)
		for p in GameData.products:
			var pid := String(p["id"])
			if GameState.get_stock(pid) > 0:
				var pc := ProductCard.new()
				pc.setup_report(pid)
				pc.custom_minimum_size = Vector2(90, 110)
				unsold_row.add_child(pc)

	# Badge
	var badge_title: String = String(GameData.get_day_config(GameState.current_day).get("badge", "Good Day"))
	GameState.earn_badge(badge_title)
	var badge_holder := CenterContainer.new()
	col.add_child(badge_holder)
	var badge := RewardBadge.new()
	badge.setup(badge_title)
	badge_holder.add_child(badge)

	# Spacer
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)

	# Next button
	var next_btn := PrimaryButton.new()
	var is_last_day := GameState.current_day >= GameState.total_days
	next_btn.label_text = "FINISH LEVEL" if is_last_day else "NEXT DAY"
	next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_btn.pressed.connect(_on_next_pressed)
	col.add_child(next_btn)

	# Kick off count-up animations
	row_sales.play_count_up(GameState.day_sales, "₱")
	row_profit.play_count_up(GameState.day_profit, "₱")
	row_units.play_count_up(GameState.day_units_sold, "")
	row_cash.play_count_up(GameState.cash, "₱")
	# Badge unlock after numbers
	await get_tree().create_timer(0.6).timeout
	badge.play_unlock()


func _on_next_pressed() -> void:
	if GameState.current_day >= GameState.total_days:
		SceneRouter.goto_complete()
	else:
		GameState.advance_day()
		SceneRouter.goto_buy()
