class_name Player
extends CharacterBody2D

@export_group("Movement")
@export var move_speed: float = 260.0
@export var acceleration: float = 2200.0
@export var friction: float = 2600.0

@export_group("Attack")
@export var attack_dooldown: float = 0.35

@export_group("Dash")
@export var dash_speed: float = 760.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.8

@onready var sprite: Sprite2D = $Visual/Sprite
@onready var weapon_point: Node2D = $WeaponPoint
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var aim_direction: Vector2 = Vector2.RIGHT
var _attack_cooldwon_left: float = 0.0
var _swing_down: bool = true
var _dash_time_left: float = 0.0
var _dash_cooldown_left: float = 0.0
var _dash_direction: Vector2 = Vector2.RIGHT

func _physics_process(delta: float) -> void:
	_aim()
	_update_dash(delta)
	if not is_dashing():
		_move(delta)
	move_and_slide()
	
	_attack_cooldwon_left -= delta
	if Input.is_action_pressed("attack") and _attack_cooldwon_left <= 0.0:
		_attack()
	
func _move(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := input * move_speed
	var rate := acceleration if input != Vector2.ZERO else friction
	velocity = velocity.move_toward(target_velocity, rate * delta)
	
func _aim() -> void:
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length() > 4.0:
		aim_direction = to_mouse.normalized()
	weapon_point.rotation = aim_direction.angle()
	sprite.flip_h = aim_direction.x < 0.0

func _attack() -> void:
	_attack_cooldwon_left = attack_dooldown
	animation_player.play("swing_down" if _swing_down else "swing_up")
	_swing_down = not _swing_down

func _update_dash(delta: float) -> void:
	_dash_cooldown_left -= delta
	if Input.is_action_just_pressed("dash") and _dash_cooldown_left <= 0.0:
		_start_dash()
		
	if is_dashing():
		_dash_time_left -= delta
		velocity = _dash_direction * dash_speed
		if _dash_time_left <= 0.0:
			velocity = _dash_direction * move_speed
			
func _start_dash() -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_dash_direction = input.normalized() if input != Vector2.ZERO else aim_direction
	_dash_time_left = dash_duration
	_dash_cooldown_left = dash_cooldown
	
func is_dashing() -> bool:
	return _dash_time_left > 0.0
	
