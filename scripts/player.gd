class_name Player
extends CharacterBody2D

@export var move_speed: float = 260.0
@export var acceleration: float = 2200.0
@export var friction: float = 2600.0

@onready var sprite: Sprite2D = $Visual/Sprite
@onready var weapon_point: Node2D = $WeaponPoint

var aim_direction: Vector2 = Vector2.RIGHT

func _physics_process(delta: float) -> void:
	_move(delta)
	_aim()
	
func _move(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := input * move_speed
	var rate := acceleration if input != Vector2.ZERO else friction
	velocity = velocity.move_toward(target_velocity, rate * delta)
	move_and_slide()
	
func _aim() -> void:
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length() > 4.0:
		aim_direction = to_mouse.normalized()
	weapon_point.rotation = aim_direction.angle()
	sprite.flip_h = aim_direction.x < 0.0
