class_name Spawner
extends Node2D

signal wave_cleared

const SPAWN_WARNING_SCENE: PackedScene = preload("res://scenes/spawn_warning.tscn")

@export var min_distance_from_player: float = 220.0

@onready var spawn_area: ReferenceRect = $SpawnArea

var _player: Node2D
var _enemy_scene: Array[PackedScene] = []
var _spawn_interval: float = 1.5
var _max_alive: int = 8
var _to_spawn: int = 0
var _running: bool = false
var _timer: float = 0.0

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	
func start_wave(wave: WaveData) -> void:
	_enemy_scene = wave.enemy_scenes
	_spawn_interval = wave.spawn_interval
	_max_alive = wave.max_alive
	_to_spawn = wave.enemy_count
	_timer = 0.5
	_running = true
	
func _process(delta: float) -> void:
	if not _running:
		return
	if _to_spawn == 0 and _count_alive() == 0:
		_running = false
		wave_cleared.emit()
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = _spawn_interval
	if _to_spawn > 0 and _count_alive() < _max_alive and not _enemy_scene.is_empty():
		spawn(_enemy_scene.pick_random())
		_to_spawn -= 1
		
func spawn(enemy_scene: PackedScene) -> void:
	var warning := SPAWN_WARNING_SCENE.instantiate() as SpawnWarning
	warning.enemy_scene = enemy_scene
	warning.position = _pick_spawn_point()
	get_parent().add_child(warning)
	
func _pick_spawn_point() -> Vector2:
	var area := Rect2(spawn_area.global_position, spawn_area.size)
	var point := Vector2.ZERO
	for i in 20: 
		point = Vector2(randf_range(area.position.x, area.end.x),
				randf_range(area.position.y, area.end.y))
		if _player == null or point.distance_to(_player.global_position) >= min_distance_from_player:
			break
	return point
	
func _count_alive() -> int:
	return get_tree().get_nodes_in_group("enemies").size() \
		+ get_tree().get_nodes_in_group("spawn_warnings").size()
