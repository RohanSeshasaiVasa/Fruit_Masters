class_name Player
extends CharacterBody2D

const MAX_SIZE: float = 1.5

signal health_changed(current: float, maximum: float)

@export_group("Health")
@export var max_health: float = 100.0

@export_group("Movement")
@export var move_speed: float = 260.0
@export var acceleration: float = 2200.0
@export var friction: float = 2600.0

@export_group("Attack")
@export var attack_cooldown: float = 0.35

@export_group("Dash")
@export var dash_speed: float = 760.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.8

@onready var visual: Node2D = $Visual
@onready var sprite: AnimatedSprite2D = $Visual/Sprite
@onready var weapon_point: Node2D = $WeaponPoint
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var sword_hitbox: Hitbox = $WeaponPoint/SwordHitbox

var aim_direction: Vector2 = Vector2.RIGHT
var health: float
var is_dead: bool = false
var _attack_cooldown_left: float = 0.0
var _swing_down: bool = true
var _dash_time_left: float = 0.0
var _dash_cooldown_left: float = 0.0
var _dash_direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	health = max_health
	hurtbox.hurt.connect(_on_hurt)
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_aim()
	_update_dash(delta)
	if not is_dashing():
		_move(delta)
	move_and_slide()

	
	_attack_cooldown_left -= delta
	if Input.is_action_pressed("attack") and _attack_cooldown_left <= 0.0:
		_attack()
	
func _process(_delta: float) -> void:
	if is_dead:
		return
	if hurtbox.is_invincible() and not is_dashing():
		visual.modulate.a = 0.3 if Engine.get_process_frames() % 8 < 4 else 1.0
	else:
		visual.modulate.a = 1.0
	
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
	_attack_cooldown_left = attack_cooldown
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
			hurtbox.invincible = false
			
func _start_dash() -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_dash_direction = input.normalized() if input != Vector2.ZERO else aim_direction
	_dash_time_left = dash_duration
	_dash_cooldown_left = dash_cooldown
	hurtbox.invincible = true
	
func is_dashing() -> bool:
	return _dash_time_left > 0.0

func _on_hurt(hitbox: Hitbox) -> void:
	if is_dead:
		return
	var attacker := hitbox.owner as Node2D
	if attacker == null:
		attacker = hitbox
	velocity += attacker.global_position.direction_to(global_position) * hitbox.knockback_force
	take_damage(hitbox.damage)
	
func take_damage(amount: float) -> void:
	health = maxf(health - amount, 0.0)
	health_changed.emit(health, max_health)
	print("Ahhh ! %d HP left" % health)
	if health <= 0.0:
		die()
		
func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	weapon_point.hide()
	hurtbox.set_deferred("monitoring", false)
	visual.modulate.a = 1.0
	print("Fahhhhh !")
	var tween := create_tween()
	tween.tween_property(visual, "scale", Vector2.ZERO, 0.5) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	get_tree().create_timer(1.5).timeout.connect(get_tree().reload_current_scene)

func drink(recipe: JuiceRecipe) -> void:
	max_health += recipe.max_health_bonus
	health = minf(health + recipe.max_health_bonus + max_health * recipe.heal_percent, max_health)
	sword_hitbox.damage += recipe.damage_bonus
	move_speed += recipe.move_speed_bonus
	attack_cooldown = maxf(0.15, attack_cooldown / (1.0 + recipe.attack_speed_bonus))
	var new_size := minf(visual.scale.x + recipe.growth, MAX_SIZE)
	visual.scale = Vector2.ONE * new_size
	weapon_point.scale = Vector2.ONE * new_size
	health_changed.emit(health, max_health)
