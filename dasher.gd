extends CharacterBody2D

const DASH_SPEED: float = 360.0
const HIT_TOLERANCE: float = 80.0

var state: State = State.WINDUP
var dash_dir: Vector2

enum State {
	WINDUP = 0,
	DASH = 1,
	COOLDOWN = 2,
}

func _physics_process(delta: float) -> void:
	if state == State.DASH: velocity = dash_dir*DASH_SPEED
	else: velocity = Vector2.ZERO
	if state == State.DASH: $AttackBox.process_mode = Node.PROCESS_MODE_INHERIT
	else: $AttackBox.process_mode = Node.PROCESS_MODE_DISABLED
	move_and_slide()

func _on_windup_over(): 
	state = State.DASH
	$Dash.start()

func _on_dash_over():
	state = State.COOLDOWN
	$Cooldown.start()

func _on_cooldown_over():
	dash_dir = global_position.direction_to(Global.player_pos)
	state = State.WINDUP
	$Windup.start()
	$SndWindup.play()

func _on_hit(hitter: Node, dir: Vector2):
	if state != State.COOLDOWN: return
	var hit_angle := absf(dir.angle_to(dash_dir))
	if hit_angle > deg_to_rad(HIT_TOLERANCE): return
	queue_free()

func _on_bump(hittable: Node):
	if hittable.has_method("_on_hit"):
		hittable.call("_on_hit", self, Vector2.UP)
