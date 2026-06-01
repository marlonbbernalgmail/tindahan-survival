extends Control
## Main - Root scene. Owns the ScreenContainer and the global ToastLayer.

@onready var screen_container: Control = $ScreenContainer
@onready var toast_layer: Control = $ToastLayer


func _ready() -> void:
	SceneRouter.register_container(screen_container)
	SceneRouter.set_meta("toast_layer", toast_layer)
	SceneRouter.goto_home()
