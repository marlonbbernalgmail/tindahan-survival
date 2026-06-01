extends Control
## LevelCompleteScreen - Stars, total profit, badges, Level 2 preview.

func _ready() -> void:
	# Persist progress
	var stars := GameState.get_stars()
	SaveManager.mark_level1_complete(GameState.total_profit, stars, GameState.badges_earned.duplicate())
	_build(stars)


func _build(stars: int) -> void:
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
	col.add_theme_constant_override("separation", 16)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(col)

	# Header
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_PRIMARY, GameTheme.COLOR_PRIMARY_DARK, GameTheme.RADIUS_MD, 3))
	var title := Label.new()
	title.text = "🎉  LEVEL COMPLETE!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(title, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_COIN, true)
	header.add_child(title)
	col.add_child(header)

	# Stars row
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 12)
	col.add_child(stars_row)
	var star_labels: Array[Label] = []
	for i in range(3):
		var s := Label.new()
		s.text = "★"
		s.modulate.a = 0.0
		GameTheme.style_label(s, 72, GameTheme.COLOR_COIN_DARK if i >= stars else GameTheme.COLOR_COIN, true)
		stars_row.add_child(s)
		star_labels.append(s)

	# Total profit card
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", GameTheme.card_style())
	var card_col := VBoxContainer.new()
	card_col.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(card_col)
	col.add_child(card)

	var sub := Label.new()
	sub.text = "Total Profit"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(sub, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	card_col.add_child(sub)

	var big := Label.new()
	big.text = "₱0"
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(big, GameTheme.FONT_SIZE_HERO, GameTheme.COLOR_GOOD, true)
	card_col.add_child(big)

	var goal_lbl := Label.new()
	goal_lbl.text = "Goal: ₱%d" % GameState.LEVEL_PROFIT_GOAL
	goal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(goal_lbl, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
	card_col.add_child(goal_lbl)

	# Final badge (from final day)
	var badge_title: String = "First Profit Achieved"
	if GameState.total_profit < GameState.LEVEL_PROFIT_GOAL:
		badge_title = "Day Survivor"
	var badge_holder := CenterContainer.new()
	col.add_child(badge_holder)
	var badge := RewardBadge.new()
	badge.setup(badge_title)
	badge_holder.add_child(badge)
	badge.play_unlock()

	# Level 2 preview
	var preview := PanelContainer.new()
	preview.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_TOAST_INFO, GameTheme.COLOR_ACCENT, GameTheme.RADIUS_MD, 2))
	var preview_col := VBoxContainer.new()
	preview.add_child(preview_col)
	var preview_title := Label.new()
	preview_title.text = "🔓  Level 2 Unlocked"
	preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(preview_title, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	preview_col.add_child(preview_title)
	var preview_body := Label.new()
	preview_body.text = "More buyers, more choices.\nSome buyers may order 2 products.\nWatch out for shifting demand."
	preview_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	GameTheme.style_label(preview_body, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
	preview_col.add_child(preview_body)
	col.add_child(preview)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)

	# Continue button -> Home (replays Level 1 since L2 isn't built)
	var continue_btn := PrimaryButton.new()
	continue_btn.label_text = "PLAY AGAIN"
	continue_btn.pressed.connect(_on_continue_pressed)
	continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(continue_btn)

	# Sequenced reveal: stars one by one, then count-up profit
	for i in range(stars):
		await get_tree().create_timer(0.25).timeout
		_pop_star(star_labels[i])
	await get_tree().create_timer(0.2).timeout
	_count_up_label(big, GameState.total_profit, "₱", 1.0)


func _pop_star(lbl: Label) -> void:
	lbl.pivot_offset = lbl.size / 2
	lbl.scale = Vector2(0.3, 0.3)
	lbl.modulate.a = 1.0
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(lbl, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(lbl, "modulate:a", 1.0, 0.2)


func _count_up_label(lbl: Label, final_value: int, prefix: String, duration: float) -> void:
	var t := create_tween()
	t.tween_method(func(v: float):
		lbl.text = "%s%d" % [prefix, int(round(v))]
	, 0.0, float(final_value), duration).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)


func _on_continue_pressed() -> void:
	SceneRouter.goto_home()
