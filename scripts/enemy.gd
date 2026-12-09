class_name enemy
extends CharacterBody2D

const KNOCKBACK_FRICTION: float = 500.0

@export var move_speed: float = 120.0
@export var max_health: float = 30.0

@onready var sprite: Sprite2D = $Visual/Sprite2D
@onready var hurtbox: Hurtbox = $Hurtbox

var target: Node2D
var health: float
var knockback: Vector2 = Vector2.ZERO

func _ready() -> void:
	target = get_tree().get_first_node_in_group("player")
	move_speed *= randf_range(0.9, 1.1)
	health = max_health
	hurtbox.hurt.connect(_on_hurt)
	
func _physics_process(delta: float) -> void:
	var desired := _get_desired_velocity()
	knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)
	velocity = desired + knockback
	move_and_slide()
	if absf(desired.x) > 5.0:
		sprite.flip_h = desired.x < 0.0
		
func _get_desired_velocity() -> Vector2:
	if target == null:
		return Vector2.ZERO
	return global_position.direction_to(target.global_position) * move_speed
	
func _on_hurt(hitbox: Hitbox) -> void:
	var attacker := hitbox.owner as Node2D
	if attacker == null:
		attacker = hitbox
	knockback = attacker.global_position.direction_to(global_position) * hitbox.knockback_force
	take_damage(hitbox.damage)

func take_damage(amount: float) -> void:
	health -= amount
	print("%s took %d damage → %d HP left" % [name, amount, health])
	if health <= 0.0:
		die()
		
func die() -> void:
	queue_free()
