class_name FruitCounter
extends HBoxContainer

@export var fruit: FruitData

@onready var icon: TextureRect = $Icon
@onready var count_label: Label = $Count

func _ready() -> void:
	if fruit:
		icon.modulate = fruit.color
	GameManager.inventory_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	if fruit:
		count_label.text = str(GameManager.get_fruit_count(fruit.id))
