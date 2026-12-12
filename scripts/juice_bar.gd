class_name JuiceBar
extends CanvasLayer

signal closed

@onready var message: Label = $Dim/Panel/Margin/VBox/Message
@onready var recipe_list: VBoxContainer = $Dim/Panel/Margin/VBox/RecipeList
@onready var next_button: Button = $Dim/Panel/Margin/VBox/NextButton

func _ready() -> void:
	hide()
	next_button.pressed.connect(close)
	for child in recipe_list.get_children():
		var row := child as RecipeRow
		if row:
			row.blended.connect(_on_blended)

func open() -> void:
	message.text = "Blend your fruits into juice !"
	show()
	get_tree().paused = true
	
func close() -> void:
	hide()
	get_tree().paused = false
	closed.emit()
	
func _on_blended(recipe: JuiceRecipe) -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.drink(recipe)
	message.text = "Gop Gop Gop ! %s: %s" % [recipe.display_name, recipe.get_buff_text()]
