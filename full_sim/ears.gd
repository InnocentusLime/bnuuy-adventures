class_name Ears extends Area2D

const ROT_INC: float = 2*PI/360.0

@export var compute_koeff: float = 0.8
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()

var rot_speed: float = 0.0

const ROT_ACCEL: float = 0.1
const ROT_DECEL: float = 0.8
const ROT_LIMIT_INIT: float = 0.1
var rot_limit: float = 0.0

func set_dir(dir: Vector2, dt: float):
	var my_dir := Vector2.from_angle(rotation)
	var traveled := 0.0
	var ang_delta := my_dir.angle_to(dir)
	var sig := signf(ang_delta)
	#ang_delta = minf(absf(ang_delta), maxf(2.0 * ROT_INC, rot_speed))*sig
	
	if absf(ang_delta) > rot_limit:
		ang_delta = min(absf(ang_delta), rot_limit)*sig
		rot_limit += dt * ROT_ACCEL
	else:
		rot_limit -= dt * ROT_DECEL
	
	var tmp_dir := my_dir
	while absf(ang_delta) > ROT_INC:
		if not rotate_by_delta(traveled+ROT_INC*sig, tmp_dir, sig):
			rot_limit = ROT_LIMIT_INIT
			break
		ang_delta -= ROT_INC*sig
		traveled += ROT_INC*sig
		tmp_dir = my_dir.rotated(traveled)
	
	rot_speed = compute_koeff*absf(traveled) + (1-compute_koeff)*rot_speed
	#rot_speed += absf(ang_delta)
	rotate(traveled)
	

func rotate_by_delta(d: float, m_dir: Vector2, sig: float) -> bool:
	var space := get_world_2d().direct_space_state
	query.shape = shape.shape
	query.transform = global_transform * shape.transform.rotated(d)
	query.collision_mask = collision_mask
	query.margin = 3.0
	
	var hits := space.intersect_shape(query)
	for hit in hits:
		hit.collider.call("_on_kick", m_dir, rot_speed, sig)
	return len(hits) == 0

func on_angle_check(): pass
	#var ang_delta := last_dir.angle_to(curr_dir)
	#rot_speed = compute_koeff*ang_delta + (1-compute_koeff)*rot_speed

func _on_body_entered(body: Node2D): pass
	#body.call("_on_kick", curr_dir, rot_speed)
