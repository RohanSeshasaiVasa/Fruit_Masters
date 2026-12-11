class_name Pineapple
extends Enemy

const SPIKE_SCENE: PackedScene = preload("res://scenes/spike.tscn")

@export_group("Pineapple")
@export var burst_interval: float = 3.0
@export var windup_time: float = 0.6
@export var spike_count: int = 10
@export var spike_speed: float = 240.0

@onready var visual: Node2D = $Visual

var _burst_timer: float = 0.0
var _windup_left: float = 0.0
var _ring_offset: float = 0.0

func _ready() -> void:
	super._ready()
	_burst_timer = randf_range(1.0, burst_interval)
	
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_update_burst(delta)
	
func _get_desired_velocity() -> Vector2:
	if _windup_left > 0.0:
		return Vector2.ZERO
	return super._get_desired_velocity()
	
func _update_burst(delta: float) -> void:
	if _windup_left > 0.0:
		_windup_left -= delta
		var progress := 1.0 - _windup_left / windup_time
		visual.scale = Vector2.ONE * (1.0 + 0.3 * progress)
		if _windup_left <= 0.0:
			visual.scale = Vector2.ONE
			_fire_ring()
		return
	_burst_timer -= delta
	if _burst_timer <= 0.0 and target:
		_windup_left = windup_time
		_burst_timer = burst_interval
		
func _fire_ring() -> void:
	for i in spike_count:
		var angle := _ring_offset  + TAU * i / spike_count
		var spike := SPIKE_SCENE.instantiate() as Projectile
		spike.direction = Vector2.from_angle(angle)
		spike.speed = spike_speed
		spike.position = position + spike.direction * 30.0
		get_parent().add_child(spike)
	_ring_offset += PI / spike_count
