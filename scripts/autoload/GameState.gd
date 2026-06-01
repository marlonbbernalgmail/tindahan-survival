extends Node
## GameState - Mutable run-time state for the current Level 1 playthrough.
## Holds cash, trust, day, stock, and per-day stats. Emits signals on change.

signal cash_changed(new_cash: int)
signal trust_changed(new_trust: int)
signal stock_changed(product_id: String, new_qty: int)
signal day_changed(new_day: int)

var cash: int = 500
var trust: int = 100
var current_day: int = 1
var total_days: int = 3

# Stock: { product_id: qty }
var stock: Dictionary = {}

# Per-day tally — reset each new day
var day_sales: int = 0           # gross pesos sold today
var day_profit: int = 0          # profit today (sell - buy)
var day_units_sold: int = 0
var day_missed: int = 0
var day_extra_sales: int = 0
var day_smart_buys: int = 0

# Per-day buy log (to compute profit): list of {product_id, buy_price}
var purchase_log: Array = []

# All-time tally
var total_profit: int = 0
var total_sales: int = 0
var badges_earned: Array = []

# Buy stage tracking — used to detect Smart Buy moments
var session_spent: int = 0

# Convenience for Level 1
const LEVEL_PROFIT_GOAL := 50


func reset_level() -> void:
	cash = int(GameData.level1.get("startingCash", 500))
	trust = int(GameData.level1.get("startingTrust", 100))
	current_day = 1
	total_days = int(GameData.level1.get("totalDays", 3))
	stock.clear()
	purchase_log.clear()
	total_profit = 0
	total_sales = 0
	badges_earned.clear()
	_reset_day_stats()
	cash_changed.emit(cash)
	trust_changed.emit(trust)
	day_changed.emit(current_day)


func _reset_day_stats() -> void:
	day_sales = 0
	day_profit = 0
	day_units_sold = 0
	day_missed = 0
	day_extra_sales = 0
	day_smart_buys = 0
	session_spent = 0


## --- Cash / trust ---
func add_cash(amount: int) -> void:
	cash += amount
	cash_changed.emit(cash)


func spend_cash(amount: int) -> bool:
	if amount > cash:
		return false
	cash -= amount
	cash_changed.emit(cash)
	return true


func add_trust(amount: int) -> void:
	trust = clamp(trust + amount, 0, 200)
	trust_changed.emit(trust)


## --- Stock ---
func add_stock(product_id: String, qty: int, buy_price: int) -> void:
	stock[product_id] = int(stock.get(product_id, 0)) + qty
	for i in qty:
		purchase_log.append({"product_id": product_id, "buy_price": buy_price})
	stock_changed.emit(product_id, stock[product_id])


func remove_stock(product_id: String, qty: int = 1) -> bool:
	var have: int = int(stock.get(product_id, 0))
	if have < qty:
		return false
	stock[product_id] = have - qty
	stock_changed.emit(product_id, stock[product_id])
	return true


func get_stock(product_id: String) -> int:
	return int(stock.get(product_id, 0))


func total_stock_units() -> int:
	var n := 0
	for k in stock.keys():
		n += int(stock[k])
	return n


## --- Selling ---
## Sell one unit of product_id. Returns the profit earned (0 if can't sell).
func sell_one(product_id: String) -> int:
	if not remove_stock(product_id, 1):
		return 0
	var product: Dictionary = GameData.get_product(product_id)
	var sell_price: int = int(product.get("sellPrice", 0))
	# pop one matching purchase to compute profit
	var buy_price: int = int(product.get("baseBuyPrice", 0))
	for i in purchase_log.size():
		if String(purchase_log[i].get("product_id", "")) == product_id:
			buy_price = int(purchase_log[i].get("buy_price", buy_price))
			purchase_log.remove_at(i)
			break
	var profit: int = sell_price - buy_price
	add_cash(sell_price)
	day_sales += sell_price
	day_profit += profit
	day_units_sold += 1
	total_sales += sell_price
	total_profit += profit
	return profit


func record_missed(product_id: String) -> void:
	day_missed += 1


func record_extra_sale() -> void:
	day_extra_sales += 1


func record_smart_buy() -> void:
	day_smart_buys += 1


## --- Day flow ---
func advance_day() -> void:
	current_day += 1
	_reset_day_stats()
	day_changed.emit(current_day)


func is_level_complete() -> bool:
	return current_day > total_days


func is_failed() -> bool:
	return cash <= 0 and total_stock_units() == 0


func earn_badge(badge: String) -> void:
	if badge not in badges_earned:
		badges_earned.append(badge)


## Star rating for level complete: 1-3 based on profit.
func get_stars() -> int:
	if total_profit >= LEVEL_PROFIT_GOAL * 2:
		return 3
	elif total_profit >= LEVEL_PROFIT_GOAL:
		return 2
	elif total_profit > 0:
		return 1
	return 0
