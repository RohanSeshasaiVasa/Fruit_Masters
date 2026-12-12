class_name FruitPickup
extends Node2D

@export var fruit: FruitData
@export var magnet_radius: float = 110.0
@export var collect_distance: float = 20.0

@onready var sprite: Sprite2D = $Sprite

var _player: Node2D
var _pop_velocity: Vector2 = Vector2.ZERO
var _magnet_speed: float = 0.0
var _wait: float = 0.4

func _ready() -> void:
	add_to_group("pickups")
	_player = get_tree().get_first_node_in_group("player")
	if fruit:
		sprite.modulate = fruit.color
		
	_pop_velocity = Vector2.from_angle(randf() * TAU) * randf_range(100.0, 220.0)
	
func _physics_process(delta: float) -> void:
	position += _pop_velocity * delta
	_pop_velocity = _pop_velocity.move_toward(Vector2.ZERO, 600.0 * delta)
	
	_wait -= delta
	if _wait > 0.0 or _player == null:
		return
		
	var distance := global_position.distance_to(_player.global_position)
	if distance < magnet_radius:
		_magnet_speed += 1800.0 * delta
		global_position = global_position.move_toward(_player.global_position, _magnet_speed * delta)
		if global_position.distance_to(_player.global_position) < collect_distance:
			_collect()
	else:
		_magnet_speed = 0.0
		
func _collect() -> void:
	GameManager.add_fruit(fruit.id)
	queue_free()

func vaccum() -> void:
	magnet_radius = 99999.0
