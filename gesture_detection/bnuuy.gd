extends CharacterBody2D

@onready var ears: Node2D = $Ears
@onready var swing_timer: Timer = $Swing

var swinging: bool = false
var swing_start: Vector2 = Vector2.ZERO
var curr_dir: Vector2 = Vector2.ZERO

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	curr_dir = get_local_mouse_position().normalized()
	ears.rotation = curr_dir.angle()

func _on_swing_timeout():
	stop_swinging()

func stop_swinging():
	print("swing stop")
	swing_timer.stop()
	swinging = false
	ears.self_modulate = Color.WHITE
	$SwingDebug/Start.rotation = swing_start.angle()
	$SwingDebug/End.rotation = curr_dir.angle()

func _input(e):
	if e is InputEventMouseButton:
		if e.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			if e.pressed and not swinging:
				print("swing start")
				swinging = true
				swing_timer.start()
				swing_start = curr_dir
				ears.self_modulate = Color.RED
			elif not e.pressed and swinging:
				stop_swinging()
