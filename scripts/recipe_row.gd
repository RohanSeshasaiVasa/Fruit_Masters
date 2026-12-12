class_name RecipeRow
extends HBoxContainer

signal blended(recipe: JuiceRecipe)

@export var recipe: JuiceRecipe

@onready var color_swatch: ColorRect = $ColorSwatch
@onready var name_label: Label = $Info/NameLabel
@onready var ingredients_label: Label = $Info/IngredientsLabel
@onready var blend_button: Button = $BlendButton


func _ready() -> void:
	if recipe == null:
		hide()
		return
	color_swatch.color = recipe.color
	name_label.text = recipe.display_name
	blend_button.pressed.connect(_on_blend_pressed)
	GameManager.inventory_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	var can_make: int = GameManager.how_many_can_make(recipe)
	blend_button.disabled = can_make == 0
	blend_button.text = "BLEND x%d" % can_make if can_make > 0 else "NEED MORE"
	ingredients_label.text = _ingredients_text() + "   →   " + recipe.get_buff_text()
	ingredients_label.modulate = Color.WHITE if can_make > 0 else Color(1, 1, 1, 0.45)


func _ingredients_text() -> String:
	var parts := PackedStringArray()
	for fruit in recipe.ingredients:
		var have: int = GameManager.get_fruit_count(fruit.id)
		parts.append("%s %d/%d" % [fruit.display_name, have, recipe.ingredients[fruit]])
	return "   ".join(parts)


func _on_blend_pressed() -> void:
	if GameManager.spend(recipe):
		blended.emit(recipe)
