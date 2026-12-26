class_name BnuuyWalk extends CharacterBody2D

@onready var ears: Node2D = $Ears

var look_dir: Vector2
var rot_speed: float = 0.0
var ear_rot: Vector2 = Vector2.RIGHT
var ear_rot_speed: float = 0.0
var accel: Vector2 = Vector2.ZERO

const SPEED = 300.0
const EAR_LENGTH = 800.0
const RES_K = 2.0
const TSPEED = 4*PI

var attacking: bool = false

func _physics_process(delta: float):
	var dir := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	if dir: look_dir = dir
	velocity = SPEED * dir
	
	accel = (velocity / delta * 2.0)
	var best_dir := ear_rot.rotated(PI/2.0)
	if absf(accel.angle_to(best_dir)) < PI/4.0:
		accel = best_dir * accel.length()

	if Input.is_action_just_pressed("attack"): attacking = true
	elif Input.is_action_just_released("attack"): attacking = false

	if attacking:
		ears.visible = true
		var k := 0.0
		var damp := 0.0
		if roundf(ear_rot_speed) < 10:
			k = 1.5
			damp = 2.0
		elif roundf(ear_rot_speed) < 15:
			k = 1.0
			damp = 1.0
		else:
			k = 0.6
			damp = 0.5
		#if absf(ear_rot_speed) < TSPEED: 
			#var kk :=(TSPEED-absf(ear_rot_speed))/TSPEED
			#kk = pow(k, 0.5)
			#k = 1.0 + 2.0*kk
		#else: k = 1.0
		var rot_accel := 3.0/(2.0*EAR_LENGTH) * accel.cross(ear_rot) / k - ear_rot_speed*damp
		ear_rot_speed += delta*rot_accel
		ear_rot = ear_rot.rotated(ear_rot_speed*delta / 2.0)
	else:
		ears.visible = false
		ear_rot_speed = 0.0
		ear_rot = look_dir
	ears.rotation = ear_rot.angle()

	move_and_slide()
