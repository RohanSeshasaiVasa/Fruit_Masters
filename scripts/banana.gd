class_name Banana
extends Enemy

const BOOMERANG_SCENE: PackedScene = preload("res://scenes/boomerang.tscn")

@export_group("Banana")
@export var preferred_distance: float = 250.0
@export var throw_interval: float = 2.5
@export var windup_time: float = 0.4

var _throw_timer: float = 0.0
var _windup_left: float = 0.0
var _circle_dir: float = 1.0

func _ready() -> void:
	super._ready()
	_throw_timer = randf_range(1.0, throw_interval)
	_circle_dir = [-1.0, 1.0].pick_random()
	
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if get_slide_collision_count() > 0:
		_circle_dir *= -1.0
	_update_throw(delta)
	
func _get_desired_velocity() -> Vector2:
	if target == null or _windup_left > 0.0:
		return Vector2.ZERO
	var to_target := target.global_position - global_position
	var distance := to_target.length()
	var toward := to_target.normalized()
	var move := Vector2.ZERO
	if distance > preferred_distance + 40.0:
		move = toward
	elif distance < preferred_distance - 40.0:
		move = -toward
	move += toward.orthogonal() * _circle_dir * 0.6
	return move.normalized() * move_speed

func _update_throw(delta: float) -> void:
	if target == null:
		return
	if _windup_left > 0.0:
		_windup_left -= delta
		sprite.position = Vector2(randf_range(-2, 2), randf_range(-2, 2))
		if _windup_left <= 0.0:
			sprite.position = Vector2.ZERO
			_throw()
		return
	_throw_timer -= delta
	if _throw_timer <= 0.0:
		_windup_left = windup_time
		_throw_timer = throw_interval * randf_range(0.8, 1.2)
		
func _throw() -> void:
	var boomerang := BOOMERANG_SCENE.instantiate() as Boomerang
	boomerang.position = position
	boomerang.direction = global_position.direction_to(target.global_position)
	boomerang.thrower = self
	get_parent().add_child(boomerang)
