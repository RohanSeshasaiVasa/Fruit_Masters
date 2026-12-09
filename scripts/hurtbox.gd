class_name Hurtbox
extends Area2D

signal hurt (hitbox: Hitbox)

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
func _on_area_entered(area: Node2D) -> void:
	if area is Hitbox:
		hurt.emit(area)
