extends Node
## GameData - Loads and exposes static game content (products, suppliers, buyers, level config).
## Data lives in JSON so we can tweak prices/dialogue without touching code.

const PRODUCTS_PATH := "res://data/products.json"
const SUPPLIERS_PATH := "res://data/suppliers.json"
const BUYERS_PATH := "res://data/buyers.json"
const LEVEL1_PATH := "res://data/level1.json"

var products: Array = []        # Array of Dictionary
var suppliers: Array = []
var buyers: Array = []
var level1: Dictionary = {}

var products_by_id: Dictionary = {}
var suppliers_by_id: Dictionary = {}
var buyers_by_id: Dictionary = {}


func _ready() -> void:
	_load_all()


func _load_all() -> void:
	products = _load_json(PRODUCTS_PATH).get("products", [])
	suppliers = _load_json(SUPPLIERS_PATH).get("suppliers", [])
	buyers = _load_json(BUYERS_PATH).get("buyers", [])
	level1 = _load_json(LEVEL1_PATH)

	for p in products:
		products_by_id[p["id"]] = p
	for s in suppliers:
		suppliers_by_id[s["id"]] = s
	for b in buyers:
		buyers_by_id[b["id"]] = b


func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("GameData: missing %s" % path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("GameData: invalid JSON in %s" % path)
		return {}
	return parsed


func get_product(id: String) -> Dictionary:
	return products_by_id.get(id, {})


func get_supplier(id: String) -> Dictionary:
	return suppliers_by_id.get(id, {})


func get_buyer(id: String) -> Dictionary:
	return buyers_by_id.get(id, {})


func get_day_config(day: int) -> Dictionary:
	var days: Array = level1.get("days", [])
	for d in days:
		if int(d.get("day", 0)) == day:
			return d
	return {}
