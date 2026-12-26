class_name WasdBnuuy extends CharacterBody2D

@onready var ears: Node2D = $Ears
@onready var swing: Timer = $Swing	

const SPEED = 300.0
const ROT_SPEED = PI*1.5

var look_dir: Vector2
var swing_dir_target: Vector2
var swinging: bool = false
var ear_dir: Vector2

func _physics_process(dt: float):
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var dir := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	
	if dir: look_dir = dir
	if swinging: velocity = Vector2.ZERO
	#else: 
	velocity = SPEED * dir

	if not swinging:
		ears.visible = false
		if Input.is_action_just_pressed("attack_right"):
			swinging = true
			swing.start()
			ear_dir = look_dir.rotated(-PI/2.0*1.2)
			swing_dir_target = look_dir
		if Input.is_action_just_pressed("attack_left"):
			swinging = true
			swing.start()
			ear_dir = look_dir.rotated(PI/2.0*1.2)	
			swing_dir_target = look_dir
	if swinging:
		ears.visible = true
		var angle := ear_dir.angle_to(swing_dir_target)
		var k := swing.time_left/swing.wait_time
		k = 1.0-cubic_bezier(k, .39,-0.76,.29,1.01)
		ears.rotation = ear_dir.angle()+angle*k
	move_and_slide()
	
func _on_swing_timeout():
	swinging = false
	ears.rotation = swing_dir_target.angle()
	
func cubic_bezier(t: float, x1: float, y1: float, x2: float, y2: float) -> float:
	# Find the parameter u for which Bezier X(u) == t.
	var low := 0.0
	var high := 1.0
	var u := t

	for i in range(20):
		u = (low + high) * 0.5
		var x := 3.0 * (1.0 - u) * (1.0 - u) * u * x1 \
			+ 3.0 * (1.0 - u) * u * u * x2 \
			+ u * u * u

		if x < t: low = u
		else: high = u

	# Evaluate Bezier Y at the solved parameter.
	var inv := 1.0 - u
	return 3.0 * inv * inv * u * y1 \
		+ 3.0 * inv * u * u * y2 \
		+ u * u * u
