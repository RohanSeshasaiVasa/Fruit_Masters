class_name Boomerang
extends Hitbox

@export var speed: float = 420.0
@export var max_distance: float = 360.0
@export var spin_speed: float = 14.0

var direction: Vector2 = Vector2.RIGHT
var thrower: Node2D

var _start_position: Vector2
var _travelled: float = 0.0
var _returning: bool = false
var _return_speed: float = 0.0

func _ready() -> void:
	add_to_group("projectiles") 
	_start_position = global_position
	body_entered.connect(_on_body_entered)
	
func _physics_process(delta: float) -> void:
	rotation += spin_speed * delta
	
	if not _returning:
		var slow := lerpf(1.0, 0.25, _travelled / max_distance)
		var step := speed * slow * delta
		position += direction * step
		_travelled += step
		if _travelled >= max_distance:
			_returning = true
	else:
		if not is_instance_valid(thrower):
			queue_free()
			return
		var home := thrower.global_position if is_instance_valid(thrower) else _start_position
		_return_speed = minf(_return_speed + 900.0 * delta, speed * 1.2)
		global_position = global_position.move_toward(home, _return_speed * delta)
		if global_position.distance_to(home) < 16.0:
			queue_free()
		
func _on_body_entered(_body: Node2D) -> void:
	_returning = true
