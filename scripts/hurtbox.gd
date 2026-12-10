class_name Hurtbox
extends Area2D

signal hurt (hitbox: Hitbox)

@export var invincibilty_time: float = 0.0

var invincible: bool = false:
	set(value):
		invincible = value
		if not invincible:
			_check_overlaps()
var _iframes_left: float = 0.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
func _physics_process(delta: float) -> void:
	if _iframes_left > 0.0:
		_iframes_left -= delta
		if _iframes_left <= 0.0:
			_check_overlaps()
	
func _on_area_entered(area: Node2D) -> void:
	if area is Hitbox:
		hurt.emit(area)

func _check_overlaps() -> void:
	if not monitoring:
		return
	for area in get_overlapping_areas():
		var hitbox := area as Hitbox
		if hitbox:
			_try_hurt(hitbox)
			return
			
func _try_hurt(hitbox: Hitbox) -> void:
	if is_invincible():
		return
	hurt.emit(hitbox)
	if invincibilty_time > 0.0:
		_iframes_left = invincibilty_time
		
func is_invincible() -> bool:
	return invincible or _iframes_left > 0.0
