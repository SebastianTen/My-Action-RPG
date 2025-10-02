extends Node
class_name Damageable

signal health_changed(current, max)
signal died

@export var max_health: int = 10
var current_health: int

func _ready() -> void:
	current_health = max_health
	emit_signal("health_changed", current_health, max_health)
	add_to_group("damageable")
	
func take_damage(amount: int) -> void:
	current_health = max(current_health - amount, 0)
	emit_signal("health_changed", current_health, max_health)
	if current_health <= 0:
		die()

func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)
	emit_signal("health_changed", current_health, max_health)

func die() -> void:
	emit_signal("died")
	owner.queue_free()
