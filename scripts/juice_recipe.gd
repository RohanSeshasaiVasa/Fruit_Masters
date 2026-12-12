class_name JuiceRecipe
extends Resource

@export var display_name: String = "Grape Rush"
@export_multiline var description: String = ""
@export var color: Color = Color.WHITE
@export var ingredients: Dictionary[FruitData, int] = {}

@export_group("Buffs")
@export var max_health_bonus: float = 0.0
@export var damage_bonus: float = 0.0
@export var move_speed_bonus: float = 0.0
@export_range(0.0, 1.0) var attack_speed_bonus: float = 0.0
@export_range(0.0, 1.0) var heal_percent: float = 0.3
@export var growth: float = 0.06

func get_buff_text() -> String:
	var parts := PackedStringArray()
	if max_health_bonus > 0.0:
		parts.append("+%d Max HP" % max_health_bonus)
	if damage_bonus > 0.0:
		parts.append("+%d Damage" % damage_bonus)
	if move_speed_bonus > 0.0:
		parts.append("+%d Speed" % move_speed_bonus)
	if attack_speed_bonus > 0.0:
		parts.append("+%d%% Swing Speed" % roundi(attack_speed_bonus * 100.0))
	if heal_percent > 0.0:
		parts.append("Heal %d%%" % roundi(heal_percent * 100.0))
	return "  ".join(parts)
