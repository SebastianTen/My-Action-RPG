extends CharacterBody3D

@export var move_speed: float = 4.0
@export var acceleration: float = 8.0
@export var stop_distance: float = 1.5
@export var target_path: NodePath # drag the player (Node3D) here in the inspector
@export var min_dir_threshold: float = 0.05
@export var enemy_name: String = "Default Enemy"
@onready var damageable: Damageable = $Damageable
@onready var agent: NavigationAgent3D = $NavigationAgent3D
var target: Node3D = null

func _ready() -> void:
	
	if target_path != NodePath():
		target = get_node_or_null(target_path)
	agent.target_desired_distance = stop_distance
	agent.path_desired_distance = 0.5
	if agent.avoidance_enabled:
		agent.velocity_computed.connect(Callable(self, "_on_agent_velocity_computed"))
	
	add_to_group("enemies")
	set_meta("hover_name", enemy_name)
	damageable.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	
	if not target:
		return
		
	agent.target_position = target.global_transform.origin
	var desired_vel: Vector3 = Vector3.ZERO
	
	if not agent.is_navigation_finished():
		var next_pos: Vector3 = agent.get_next_path_position()
		var dir: Vector3 = next_pos - global_transform.origin
		dir.y = 0
		
		var frame_threshold = max(min_dir_threshold, move_speed * delta * 0.5)
		var frame_threshold_sq = frame_threshold * frame_threshold
		
		if dir.length_squared() <= frame_threshold_sq:
			dir = agent.target_position - global_transform.origin
			dir.y = 0
			
		if dir.length_squared() > frame_threshold_sq:
				desired_vel = dir.normalized() * move_speed
	
	var t = clamp(acceleration * delta, 0.0, 1.0)
	var smoothed = self.velocity.lerp(desired_vel, t)

	if agent.avoidance_enabled:
		agent.set_velocity(smoothed)
	else:
		self.velocity = smoothed
		move_and_slide()
	
func _on_agent_velocity_computed(safe_velocity: Vector3) -> void:
	self.velocity = safe_velocity
	move_and_slide()
	
func take_damage(amount: int) -> void:
	damageable.take_damage(amount)
	
func _on_died() -> void:
	print(enemy_name, " died")
	# Play death animation, drop loot, etc.
		
