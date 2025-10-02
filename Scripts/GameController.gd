extends Node3D

@onready var camera = $Camera3D
@onready var nav_region = $NavigationRegion3D
@onready var player = $Player
@onready var marker = $TargetMarker

var target_position: Vector3
var enemy: Node3D
var has_target:= false
var speed: float = 5.0
var stop_distance: float = 1.5
var error_margin: float = 0.0005
var is_target_enemy = false

#func _ready():
	#marker.visible = false
	
func _process(_delta):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if not player.pivot._sweeping:
			_update_target_from_mouse_position()

func _physics_process(_delta):
	if not player.pivot._sweeping:
		_navigate_and_attack()
	
func _update_target_from_mouse_position():
		var mouse_pos = get_viewport().get_mouse_position()	
		var from = camera.project_ray_origin(mouse_pos)
		var to = from + camera.project_ray_normal(mouse_pos) * 1000
		
		var space_state = get_world_3d().direct_space_state
		var params = PhysicsRayQueryParameters3D.new()
		params.from = from
		params.to = to
		params.exclude = [player]
		var result = space_state.intersect_ray(params)
		
		if result and result.has("position"):
			
			if result.has("collider") and result.collider.is_in_group("enemies"):
				enemy = result.collider
				is_target_enemy = true
				
			var hit_pos = result.position
			var current_pos = player.global_transform.origin
			
			if current_pos.distance_to(hit_pos) < stop_distance:
				has_target = false
				player.velocity = Vector3.ZERO
				#marker.visible = false
				return
			
			target_position = hit_pos
			has_target = true
			#marker.position = hit_pos + Vector3(0,0.1,0) # Slightly elevated to prevent sinking in ground
			#marker.visible = true
			
				
func _navigate_and_attack() -> void:
	if has_target:
		var current_pos = player.global_transform.origin
		var nav = nav_region.get_navigation_map()
		var path = NavigationServer3D.map_get_path(nav, current_pos, target_position, true)
		if is_target_enemy and current_pos.distance_to(enemy.global_position) <= stop_distance:
			player.velocity = Vector3.ZERO
			has_target = false
			is_target_enemy = false
			#marker.visible = false
			player._attack()
			return
		
		if path.size() >= 1:
			var next_point = path[-1]
			var move_dir = (next_point - current_pos).normalized()
			
			player.velocity.x = move_dir.x * speed
			player.velocity.z = move_dir.z * speed
			player.velocity.y = 0
			player.move_and_slide()
			
			if move_dir.length() > 0.001:
				var look_target = current_pos - Vector3(move_dir.x, 0, move_dir.z)
				player.look_at(look_target, Vector3.UP)
			
			# Stop if close enough
			if current_pos.distance_to(next_point) <= stop_distance + error_margin:
				has_target = false
				player.velocity = Vector3.ZERO
				#marker.visible = false
