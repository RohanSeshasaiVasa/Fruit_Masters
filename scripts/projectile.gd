class_name Projectile
extends Hitbox

@export var speed: float = 240.0
@export var lifetime: float = 4.0

var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	add_to_group("projectiles") 
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)
	hit_landed.connect(_on_hit_landed)
	
func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
	
func _on_body_entered(_body: Node2D) -> void:
	queue_free()
	
func _on_hit_landed(_hurtbox: Area2D) -> void:
	queue_free()
