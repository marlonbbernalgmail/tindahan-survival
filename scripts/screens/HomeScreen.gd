extends Control
## HomeScreen - Title, "Tindahan Survival" sign, Start Day button, day progress dots.

func _ready() -> void:
	GameState.reset_level()
	_build()


func _build() -> void:
	# Background tint
	var bg := ColorRect.new()
	bg.color = GameTheme.COLOR_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 28)
	root.add_theme_constant_override("margin_right", 28)
	root.add_theme_constant_override("margin_top", 36)
	root.add_theme_constant_override("margin_bottom", 36)
	add_child(root)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 18)
	root.add_child(col)

	# Wooden title sign
	var sign := PanelContainer.new()
	sign.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_WOOD, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_MD, 4))
	var title := Label.new()
	title.text = "TINDAHAN\nSURVIVAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(title, GameTheme.FONT_SIZE_HERO, GameTheme.COLOR_COIN, true)
	sign.add_child(title)
	col.add_child(sign)

	# Storefront illustration card
	var storefront := PanelContainer.new()
	storefront.custom_minimum_size = Vector2(0, 260)
	storefront.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_BG_DEEP, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_LG, 3))
	var sf_col := VBoxContainer.new()
	sf_col.alignment = BoxContainer.ALIGNMENT_CENTER
	sf_col.add_theme_constant_override("separation", 6)
	storefront.add_child(sf_col)
	var emoji := Label.new()
	emoji.text = "🏪"
	emoji.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(emoji, 140, GameTheme.COLOR_TEXT)
	sf_col.add_child(emoji)
	var subtitle := Label.new()
	subtitle.text = "Level 1: First Profit"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(subtitle, GameTheme.FONT_SIZE_MD, GameTheme.COLOR_TEXT, true)
	sf_col.add_child(subtitle)
	col.add_child(storefront)

	# Cash + Trust pills
	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 12)
	col.add_child(stats_row)
	stats_row.add_child(_pill("💰", "₱%d" % GameState.cash, GameTheme.COLOR_COIN.lightened(0.25)))
	stats_row.add_child(_pill("❤", str(GameState.trust), GameTheme.COLOR_TOAST_BAD))

	# Day progress dots
	var dots := ProgressDots.new()
	dots.set_progress(GameState.current_day, GameState.total_days)
	col.add_child(dots)

	# Spacer
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 18)
	col.add_child(sp)

	# Start Day button (green)
	var start_btn := SecondaryButton.new()
	start_btn.label_text = "START DAY %d" % GameState.current_day
	start_btn.variant = SecondaryButton.Variant.START
	start_btn.custom_minimum_size = Vector2(280, 72)
	start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_btn.add_theme_font_size_override("font_size", GameTheme.FONT_SIZE_LG)
	start_btn.pressed.connect(_on_start_pressed)
	col.add_child(start_btn)

	var hint := Label.new()
	hint.text = "Run your tindahan. Serve with heart.\nSurvive and grow!"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameTheme.style_label(hint, GameTheme.FONT_SIZE_SM, GameTheme.COLOR_TEXT_MUTED)
	col.add_child(hint)


func _pill(icon: String, val: String, bg: Color) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", GameTheme.panel(bg, GameTheme.COLOR_WOOD_DARK, GameTheme.RADIUS_SM, 2))
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	pc.add_child(hb)
	var i := Label.new()
	i.text = icon
	GameTheme.style_label(i, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_TEXT)
	hb.add_child(i)
	var v := Label.new()
	v.text = val
	GameTheme.style_label(v, GameTheme.FONT_SIZE_LG, GameTheme.COLOR_TEXT, true)
	hb.add_child(v)
	return pc


func _on_start_pressed() -> void:
	SceneRouter.goto_buy()
