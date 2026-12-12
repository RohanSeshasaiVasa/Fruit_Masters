class_name Hud
extends CanvasLayer

@onready var health_bar: ProgressBar = $TopLeft/HealthBar
@onready var health_label: Label = $TopLeft/HealthBar/HealthLabel
@onready var banner: Control = $Banner
@onready var banner_title: Label = $Banner/BannerTitle
@onready var banner_subtitle: Label = $Banner/BannerSubtitle

var _banner_tween: Tween

func _ready() -> void:
	banner.hide()
	var player := get_tree().get_first_node_in_group("player") as Player
	if player:
		player.health_changed.connect(_on_health_changed)
		_on_health_changed(player.health, player.max_health)
			
func _on_health_changed(current: float , maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current
	health_label.text = "%d / %d" % [current, maximum]

func show_banner(title: String, subtitle: String = "", duration: float = 2.0) -> void:
	banner_title.text = title
	banner_subtitle.text = subtitle
	banner.show()
	banner.modulate.a = 0.0
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(banner, "modulate:a", 1.0, 0.25)
	_banner_tween.tween_interval(duration)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 0.4)
	_banner_tween.tween_callback(banner.hide)
