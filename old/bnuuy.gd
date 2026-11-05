extends CharacterBody2D

@onready var ears: Ears = $Ears

const SPEED = 300.0

func _physics_process(delta: float):
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var x_dir := Input.get_axis("ui_left", "ui_right")
	var y_dir := Input.get_axis("ui_up", "ui_down")
	velocity = SPEED * Vector2(x_dir, y_dir).normalized()
	
	var dir := get_local_mouse_position().normalized()
	ears.set_dir(dir, delta)
	
	move_and_slide()
