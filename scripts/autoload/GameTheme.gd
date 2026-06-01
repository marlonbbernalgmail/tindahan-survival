extends Node
## GameTheme - Centralized colors, fonts, and style helpers for the sari-sari look.

# Palette (matches ui-assets.png handoff board)
const COLOR_BG = Color("#F4E6D3")           # warm cream background
const COLOR_BG_DEEP = Color("#E8D2B0")
const COLOR_WOOD = Color("#8B4513")
const COLOR_WOOD_LIGHT = Color("#C8884D")
const COLOR_WOOD_DARK = Color("#5C2A0E")
const COLOR_CARD = Color("#FFF8EE")
const COLOR_CARD_BORDER = Color("#C8A985")
const COLOR_PRIMARY = Color("#D7263D")      # red CONFIRM button
const COLOR_PRIMARY_DARK = Color("#A41B2D")
const COLOR_START = Color("#2E8B3D")        # green START DAY
const COLOR_START_DARK = Color("#1F6A2A")
const COLOR_ACCENT = Color("#F1A02C")       # orange / coin highlight
const COLOR_COIN = Color("#F1C40F")
const COLOR_COIN_DARK = Color("#B8860B")
const COLOR_TRUST = Color("#E14B5A")
const COLOR_TEXT = Color("#2C1810")
const COLOR_TEXT_MUTED = Color("#7A5C40")
const COLOR_TEXT_LIGHT = Color("#FFFFFF")
const COLOR_GOOD = Color("#27AE60")
const COLOR_BAD = Color("#C0392B")
const COLOR_TOAST_GOOD = Color("#D4F0CE")
const COLOR_TOAST_BAD = Color("#F8D6D2")
const COLOR_TOAST_INFO = Color("#FCE6B8")
const COLOR_TOAST_SUKI = Color("#FFD6E7")

# Sizes
const RADIUS_SM := 6
const RADIUS_MD := 12
const RADIUS_LG := 20
const PAD_SM := 8
const PAD_MD := 14
const PAD_LG := 22

const FONT_SIZE_SM := 18
const FONT_SIZE_MD := 24
const FONT_SIZE_LG := 32
const FONT_SIZE_XL := 48
const FONT_SIZE_HERO := 64


func _ready() -> void:
	# Solid background fallback
	RenderingServer.set_default_clear_color(COLOR_BG)


## Build a rounded StyleBoxFlat. Returns ready-to-use stylebox.
static func panel(bg: Color, border_col: Color = Color.TRANSPARENT, radius: int = RADIUS_MD, border_w: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = PAD_MD
	sb.content_margin_right = PAD_MD
	sb.content_margin_top = PAD_SM
	sb.content_margin_bottom = PAD_SM
	if border_w > 0:
		sb.border_color = border_col
		sb.set_border_width_all(border_w)
	# subtle drop shadow
	sb.shadow_color = Color(0, 0, 0, 0.12)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	return sb


static func card_style() -> StyleBoxFlat:
	return panel(COLOR_CARD, COLOR_CARD_BORDER, RADIUS_MD, 2)


static func wood_style() -> StyleBoxFlat:
	return panel(COLOR_WOOD_LIGHT, COLOR_WOOD_DARK, RADIUS_MD, 3)


## Apply consistent label styling
static func style_label(lbl: Label, size: int = FONT_SIZE_MD, color: Color = COLOR_TEXT, bold: bool = false) -> void:
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if bold:
		# Godot doesn't ship bold variants by default; emulate with thin outline for weight feel.
		lbl.add_theme_color_override("font_outline_color", color)
		lbl.add_theme_constant_override("outline_size", 2)
