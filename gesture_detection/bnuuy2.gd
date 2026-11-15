extends CharacterBody2D

@onready var ears: Node2D = $Ears
@onready var cooldown: Timer = $Cooldown

const SPEED = 300.0

var swinging: bool = false
var swing_start: Vector2 = Vector2.ZERO
var prev_pos: Vector2 = Vector2.ZERO
var curr_pos: Vector2 = Vector2.ZERO

var history : Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var history_pos : Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var locked: bool = false

func _physics_process(delta: float):
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var dir := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	velocity = SPEED * dir
	
	move_and_slide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	curr_pos = get_local_mouse_position()
	ears.rotation = curr_pos.normalized().angle()

func _on_tick():
	if locked: return
	history.pop_front()
	history_pos.pop_front()
	history.push_back(curr_pos-prev_pos)
	history_pos.push_back(curr_pos)
	
			
	#if not Input.is_action_pressed("attack"):
		#history.fill(Vector2.ZERO)
		#history_pos.fill(curr_pos)
		#return
	
	prev_pos = curr_pos
	var start: Vector2 = history_pos.front()
	
	var s: float = history.reduce(func(acc: float, dr: Vector2) -> float: return acc+dr.length(), 0.0)
	var end: Vector2 = history_pos.back()
	if s > 320.0 and absf(start.angle_to(end)) > PI/3: 
		print("swing %.2f" % absf(start.angle_to(end)))
		history.fill(Vector2.ZERO)
		history_pos.fill(curr_pos)
		locked = true
		cooldown.start()
	elif s > 4.0 and all_offsets_aligned(start):
		print("stab")
		history.fill(Vector2.ZERO)
		history_pos.fill(curr_pos)
		locked = true
		cooldown.start()


func all_vecs_not_cool(start: Vector2) -> bool:
	var dir := start.normalized()
	return history_pos.all(func(v: Vector2) -> bool: return v.normalized().dot(dir) > -0.01)

func all_offsets_aligned(start: Vector2) -> bool:
	var dir := start.normalized()
	return history.all(func(v: Vector2) -> bool: return v.normalized().dot(dir) > 0.1)
	
func _on_cooldown_timeout(): locked = false
