extends Control
class_name CoinPopup
## "+₱14" yellow coin text that floats up and fades.

func show_at(parent: Node, world_pos: Vector2, text_value: String, color: Color = Color.TRANSPARENT) -> void:
	parent.add_child(self)
	if color == Color.TRANSPARENT:
		color = GameTheme.COLOR_COIN_DARK
	position = world_pos
	z_index = 100

	var bg := PanelContainer.new()
	bg.add_theme_stylebox_override("panel", GameTheme.panel(GameTheme.COLOR_COIN, GameTheme.COLOR_COIN_DARK, GameTheme.RADIUS_SM, 2))
	add_child(bg)

	var lbl := Label.new()
	lbl.text = text_value
	GameTheme.style_label(lbl, GameTheme.FONT_SIZE_MD, color, true)
	bg.add_child(lbl)

	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "position:y", world_pos.y - 60, 0.7).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 0.0, 0.7).set_delay(0.2)
	t.chain().tween_callback(queue_free)
