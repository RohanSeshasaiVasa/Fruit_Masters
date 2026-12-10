extends Node

signal inventory_changed

var inventory: Dictionary[StringName, int] = {}

func add_fruit(fruit_id: StringName, amount: int = 1) -> void:
	inventory[fruit_id] = get_fruit_count(fruit_id) + amount
	inventory_changed.emit()
	print("Collected %s! Inventory: %s" % [fruit_id, inventory])
	
func get_fruit_count(fruit_id: StringName) -> int:
	return inventory.get(fruit_id, 0)
	
