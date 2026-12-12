class_name WaveManager
extends Node

@export var waves: Array[WaveData] = []
@export var spawner: Spawner
@export var hud: Hud
@export var juice_bar: JuiceBar
@export var start_delay: float = 1.5
@export var break_time: float = 3.0
@export var juice_bar_delay: float = 2.8

var current_wave: int = -1

func _ready() -> void:
	spawner.wave_cleared.connect(_on_wave_cleared)
	juice_bar.closed.connect(_on_juice_bar_closed)
	get_tree().create_timer(start_delay).timeout.connect(_start_next_wave)
	
func _start_next_wave() -> void:
	current_wave += 1
	if current_wave >= waves.size():
		hud.show_banner("All Waves cleared !", "You are a Fruit Master... for now.")
		return
	var wave := waves[current_wave]
	hud.show_banner(wave.title, wave.subtitle)
	spawner.start_wave(wave)
	
func _on_wave_cleared() -> void:
	hud.show_banner("Wave cleared !!", "Get ready....")
	get_tree().call_group("pickups", "vaccum")
	get_tree().call_group("projectiles", "queue_free")
	if current_wave >= waves.size() - 1:
		get_tree().create_timer(break_time).timeout.connect(_start_next_wave)
	else:
		get_tree().create_timer(juice_bar_delay).timeout.connect(juice_bar.open)
		
func _on_juice_bar_closed() -> void:
	get_tree().create_timer(1.0).timeout.connect(_start_next_wave)
