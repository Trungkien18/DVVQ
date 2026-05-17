extends Node

signal responsive_changed

var screen_size := Vector2.ZERO
var ui_scale := 1.0
var is_small_screen := false
var is_tablet := false


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_update()


func _on_viewport_size_changed() -> void:
	_update()


func _update() -> void:
	screen_size = get_viewport().get_visible_rect().size

	var width := screen_size.x

	is_small_screen = width < 1280
	is_tablet = width > 2200

	ui_scale = clamp(width / 1920.0, 0.75, 1.25)

	emit_signal("responsive_changed")
