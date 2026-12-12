class_name SpawnWarning
extends Node2D

@export var radius: float = 26.0
@export var duration: float = 0.8
@export var color: Color = Color(1, 0.25, 0.35)

var enemy_scene: PackedScene
var _time: float = 0.0

func _ready() -> void:
	add_to_group("spawn_warnings")
	
func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _time >= duration:
		_spawn()
		
func _draw() -> void:
	var progress := clampf(_time / duration, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius, Color(color, 0.15))
	draw_circle(Vector2.ZERO, radius * progress, Color(color, 0.45))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, color, 3.0)
		
func _spawn() -> void:
	var enemy := enemy_scene.instantiate() as Node2D
	enemy.position = position
	get_parent().add_child(enemy)
	queue_free()
