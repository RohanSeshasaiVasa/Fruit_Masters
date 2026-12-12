extends Node

signal inventory_changed

var inventory: Dictionary[StringName, int] = {}

func add_fruit(fruit_id: StringName, amount: int = 1) -> void:
	inventory[fruit_id] = get_fruit_count(fruit_id) + amount
	inventory_changed.emit()
	print("Collected %s! Inventory: %s" % [fruit_id, inventory])
	
func get_fruit_count(fruit_id: StringName) -> int:
	return inventory.get(fruit_id, 0)
	
func can_afford(recipe: JuiceRecipe) -> bool:
	if recipe.ingredients.is_empty():
		return false
	for fruit in recipe.ingredients:
		if get_fruit_count(fruit.id) < recipe.ingredients[fruit]:
			return false
	return true
	
func spend(recipe: JuiceRecipe) -> bool:
	if not can_afford(recipe):
		return false
	for fruit in recipe.ingredients:
		inventory[fruit.id] -= recipe.ingredients[fruit]
	inventory_changed.emit()
	return true

func how_many_can_make(recipe: JuiceRecipe) -> int:
	if recipe.ingredients.is_empty():
		return 0
	var times := 999
	for fruit in recipe.ingredients:
		var needed: int = recipe.ingredients[fruit]
		if needed > 0:
			times = mini(times, floori(float(get_fruit_count(fruit.id)) / needed))
	return times
