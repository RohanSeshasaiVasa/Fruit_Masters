class_name Orange
extends Enemy

enum State { CHASE, WINDUP, CHARGE, TIRED }

@export_group("Orange")
@export var charge_range: float = 300.0
@export var windup_time: float = 0.7
@export var charge_speed: float = 650.0
@export var charge_time: float = 0.6
@export var tired_time: float = 0.8
@export var charge_damage: float = 20.0

@onready var aim_line: Line2D = $AimLine
@onready var contact_hitbox: Hitbox = $ContactHitbox

var _state: State = State.CHASE
var _state_time: float = 0.0
var _charge_dir: Vector2 = Vector2.RIGHT
var _normal_damage: float = 0.0

func _ready() -> void:
	super._ready()
	_normal_damage = contact_hitbox.damage
	_enter_state(State.CHASE)
	
func _physics_process(delta: float) -> void:
	_state_time -= delta
	_update_state()
	super._physics_process(delta)
	if _state == State.CHARGE and _hit_wall():
		_enter_state(State.TIRED)

func _update_state() -> void:
	match _state:
		State.CHASE:
			if target and _state_time <= 0.0 \
					and global_position.distance_to(target.global_position) < charge_range:
				_enter_state(State.WINDUP)
		State.WINDUP:
			if target:
				_charge_dir = global_position.direction_to(target.global_position)
			aim_line.rotation = _charge_dir.angle()
			sprite.position = Vector2(randf_range(-2, 2), randf_range(-2, 2))
			if _state_time <= 0.0:
				_enter_state(State.CHARGE)
		State.CHARGE:
			if _state_time <= 0.0:
				_enter_state(State.TIRED)
		State.TIRED:
			if _state_time <= 0.0:
				_enter_state(State.CHASE)

func _enter_state(new_state: State) -> void:
	_state = new_state
	sprite.position = Vector2.ZERO
	aim_line.hide()
	contact_hitbox.damage = _normal_damage
	match new_state:
		State.CHASE:
			_state_time = 0.5
		State.WINDUP:
			_state_time = windup_time
			aim_line.show()
		State.CHARGE:
			_state_time = charge_time
			contact_hitbox.damage = charge_damage
		State.TIRED:
			_state_time = tired_time
			
func _get_desired_velocity() -> Vector2:
	match _state:
		State.CHASE:
			return super._get_desired_velocity()
		State.CHARGE:
			return _charge_dir * charge_speed
	return Vector2.ZERO
		
func _hit_wall() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_collider() is StaticBody2D:
			return true
	return false
