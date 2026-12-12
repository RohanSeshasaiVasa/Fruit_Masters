class_name Enemy
extends CharacterBody2D

const KNOCKBACK_FRICTION: float = 1200.0
const FRUIT_PICKUP_SCENE: PackedScene = preload("res://scenes/fruit_pickup.tscn")

@export var move_speed: float = 120.0
@export var max_health: float = 30.0
@export_range(0.0, 1.0) var knockback_resistance: float = 0.0

@export_group("Drops")
@export var drop_fruit: FruitData
@export var drop_count: int = 1

@onready var sprite: AnimatedSprite2D = $Visual/Sprite2D
@onready var hurtbox: Hurtbox = $Hurtbox

var target: Node2D
var health: float
var knockback: Vector2 = Vector2.ZERO

func die() -> void:
	_drop_fruit()
	queue_free()

func _ready() -> void:
	add_to_group("enemies")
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
	var to_target := target.global_position - global_position
	if to_target.length() < 6.0:
		return Vector2.ZERO
	return to_target.normalized() * move_speed
	
func _on_hurt(hitbox: Hitbox) -> void:
	var attacker := hitbox.owner as Node2D
	if attacker == null:
		attacker = hitbox
	knockback = attacker.global_position.direction_to(global_position) \
		* hitbox.knockback_force * (1.0 - knockback_resistance)
	take_damage(hitbox.damage)
	
func take_damage(amount: float) -> void:
	health -= amount
	print("%s took %d damage → %d HP left" % [name, amount, health])
	if health <= 0.0:
		die()

func _drop_fruit() -> void:
	if drop_fruit == null:
		return
	for i in drop_count:
		var pickup := FRUIT_PICKUP_SCENE.instantiate() as FruitPickup
		pickup.fruit = drop_fruit
		pickup.position = position
		get_parent().add_child.call_deferred(pickup)
