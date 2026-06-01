extends Node
## SceneRouter - Swaps screens inside the Main scene's "ScreenContainer".
## Each "screen" is a Control packed scene living under res://scenes/screens/

signal screen_changed(screen_name: String)

const SCREEN_HOME := "res://scenes/screens/HomeScreen.tscn"
const SCREEN_BUY := "res://scenes/screens/BuyStockScreen.tscn"
const SCREEN_SERVE := "res://scenes/screens/ServeCustomersScreen.tscn"
const SCREEN_REPORT := "res://scenes/screens/EndOfDayReportScreen.tscn"
const SCREEN_COMPLETE := "res://scenes/screens/LevelCompleteScreen.tscn"

var container: Node = null
var current_screen: Node = null
var current_path: String = ""


func register_container(node: Node) -> void:
	container = node


func goto(path: String) -> void:
	if container == null:
		push_error("SceneRouter: no container registered")
		return
	if current_screen != null:
		current_screen.queue_free()
		current_screen = null
	var scene: PackedScene = load(path)
	if scene == null:
		push_error("SceneRouter: cannot load %s" % path)
		return
	current_screen = scene.instantiate()
	container.add_child(current_screen)
	current_path = path
	screen_changed.emit(path)


func goto_home() -> void: goto(SCREEN_HOME)
func goto_buy() -> void: goto(SCREEN_BUY)
func goto_serve() -> void: goto(SCREEN_SERVE)
func goto_report() -> void: goto(SCREEN_REPORT)
func goto_complete() -> void: goto(SCREEN_COMPLETE)
