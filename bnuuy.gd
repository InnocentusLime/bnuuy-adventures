extends CharacterBody2D

@onready var ears: Node2D = $Ears

var rot_speed: float = 0.0
var ear_rot: Vector2 = Vector2.RIGHT
var ear_rot_speed: float = 0.0
var accel: Vector2 = Vector2.ZERO

const SPEED = 300.0
const EAR_LENGTH = 800.0

func _physics_process(delta: float):
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var dir := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	velocity = SPEED * dir
	accel = (velocity / delta * 2.0)

	var rot_accel := 3.0/(2.0*EAR_LENGTH) * accel.cross(ear_rot) - ear_rot_speed*2.0
	ear_rot_speed += delta*rot_accel
	ear_rot = ear_rot.rotated(ear_rot_speed*delta / 2.0)
	ears.rotation = ear_rot.angle()

	move_and_slide()
