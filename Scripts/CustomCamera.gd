extends Camera3D

@export var target: NodePath
@export var offset: Vector3 = Vector3(0,19, 10)
@export var smooth_speed: float = 5.0
@export var ray_length: float = 1000.0
@export var hover_hide_delay: float = 1.0 # seconds before hiding the label

@onready var hover_label = $"../UI_Canvas/HoverLabel"
@onready var enemy_health_bar = $"../UI_Canvas/Control"
@onready var player = $"../Player"

var _is_hovering: bool = false
var _target_node: Node3D
var _hover_time_left: float = 0.0

func _ready():
	if target != NodePath():
		_target_node = get_node(target)
		
	# ensure consistent initial state
	hover_label.visible = false
	enemy_health_bar.visible = false
	_hover_time_left = 0.0

func _process(delta: float) -> void:
	if _target_node:
		var desired_position = _target_node.global_transform.origin + offset
		global_transform.origin = global_transform.origin.lerp(desired_position, delta * smooth_speed)

	var mouse_pos = get_viewport().get_mouse_position()	
	var from = project_ray_origin(mouse_pos)
	var to = from + project_ray_normal(mouse_pos) * 1000
		
	var space_state = get_world_3d().direct_space_state
	var params = PhysicsRayQueryParameters3D.new()
	params.from = from
	params.to = to
	params.exclude = [player]
	var result = space_state.intersect_ray(params)
	
	# Show hover label if hit object has "hover_name"
	if result and result.collider and result.collider.has_meta("hover_name"):
		hover_label.text = str(result.collider.get_meta("hover_name"))
		enemy_health_bar.connect_enemy(result.collider.damageable)
		if not _is_hovering:
			_is_hovering = true
			hover_label.visible = true
			enemy_health_bar.visible = true
		_hover_time_left = hover_hide_delay
	else:
		if _is_hovering:
			_hover_time_left -= delta
			if _hover_time_left <= 0.0:
				hover_label.visible = false
				enemy_health_bar.visible = false
				_is_hovering = false
