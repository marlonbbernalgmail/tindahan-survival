extends Node
## SaveManager - Persists progress to user://save.json (Android-safe path).

const SAVE_PATH := "user://save.json"

var data: Dictionary = {
	"level1_completed": false,
	"best_profit": 0,
	"best_stars": 0,
	"badges": [],
}


func _ready() -> void:
	load_save()


func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: cannot open save file for write")
		return
	f.store_string(JSON.stringify(data, "  "))
	f.close()


func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY:
		# merge over defaults to keep new keys when added
		for k in parsed.keys():
			data[k] = parsed[k]


func mark_level1_complete(profit: int, stars: int, badges: Array) -> void:
	data["level1_completed"] = true
	if profit > int(data.get("best_profit", 0)):
		data["best_profit"] = profit
	if stars > int(data.get("best_stars", 0)):
		data["best_stars"] = stars
	var existing: Array = data.get("badges", [])
	for b in badges:
		if b not in existing:
			existing.append(b)
	data["badges"] = existing
	save()
