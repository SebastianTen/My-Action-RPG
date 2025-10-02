extends Node3D
# Attach this script to the child object that should rotate once.

@export var sweep_angle: float = 90.0    # degrees
@export var sweep_time: float = 0.5      # seconds to complete the sweep
@export var sweep_axis: Vector3 = Vector3(0, 1, 0) # rotation axis (default Y)

@onready var collision_shape: CollisionShape3D = $Area3D/CollisionShape3D

var _sweeping: bool = false
var _elapsed: float = 0.0
var _start_rotation: Basis
var _target_rotation: Basis
var _angle_in_rad: float = 0.0

func _ready() -> void:
	_angle_in_rad = deg_to_rad(sweep_angle)
	_sweeping = false
	disable_collider()
	
func _process(delta: float) -> void:
	
	if not _sweeping:
		return
	_elapsed += delta
	var t : float = clamp(_elapsed / sweep_time, 0.0, 1.0)
		# Smoothly interpolate between start and target
	var new_basis := _start_rotation.slerp(_target_rotation, t)
	transform = Transform3D(new_basis, transform.origin)

	if t >= 1.0:
		transform.basis = _start_rotation
		_sweeping = false # stop after one sweep
		disable_collider()

func start_sweep() -> void:
	if _sweeping:
		return # ignore if already sweeping
	_elapsed = 0.0
	_sweeping = true
	_start_rotation = transform.basis
	enable_collider()
	
	
	var parent_node := get_parent() as Node3D
	if parent_node == null:
		push_error("start_sweep(): parent is not a Node3D")
		_target_rotation = _start_rotation
		return
		
	var parent_axis : Vector3 = parent_node.global_transform.basis * sweep_axis.normalized()
	var local_axis : Vector3 =  global_transform.basis.inverse() * parent_axis
	local_axis = local_axis.normalized()
	_target_rotation = _start_rotation.rotated(local_axis, _angle_in_rad)
	
func disable_collider() -> void:
	collision_shape.disabled = true

func enable_collider() -> void:
	collision_shape.disabled = false
