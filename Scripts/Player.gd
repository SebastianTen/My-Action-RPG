extends CharacterBody3D

@onready var pivot = $Pivot_Point

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			pivot.start_sweep()
func _attack() -> void:
	pivot.start_sweep()
