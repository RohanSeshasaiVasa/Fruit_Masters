class_name Hitbox
extends Area2D

signal hit_landed(hurtbox: Area2D)

@export var damage: float = 10.0
@export var knockback_force: float = 350.0
