extends CharacterBody2D

@export var rot_k: float
@export var attacking: bool = false
@export var hp: int = 3

@onready var swing_pivot: Node2D = $SPivot
@onready var animator: AnimationPlayer = $Animator 
@onready var attack_box: Area2D = $SPivot/AttackBox

var swing_dir: Vector2 = Vector2.UP
var swing_left: bool = false

const SPEED = 75.0
const JUMP_VELOCITY = -400.0

var wAnims: Array[StringName] = [
	"BunWalkR",
	"BunWalkU",
	"BunWalkL",
	"BunWalkD",
]
var sAnims: Array[StringName] = [
	"BunStR",
	"BunStU",
	"BunStL",
	"BunStD",
]
var last_dir: int = 3

func _process(_delta: float) -> void:
	if not attacking:
		if Input.is_action_just_pressed("attack_left"):
			swing_left = true
			animator.play("AtkL")
		if Input.is_action_just_pressed("attack_right"):
			swing_left = false
			animator.play("AtkR")

func _on_attack_anim_end(anim_name: StringName):
	if anim_name == "AtkL" or anim_name == "AtkR":
		attacking = false

func _physics_process(_delta: float) -> void:
	Global.player_pos = global_position
	if attacking: attack_box.process_mode = Node.PROCESS_MODE_INHERIT
	else: attack_box.process_mode = Node.PROCESS_MODE_DISABLED
	swing_pivot.visible = attacking
	if attacking:
		if swing_left: swing_pivot.rotation = (-swing_dir).rotated(rot_k * PI).angle()
		else: swing_pivot.rotation = (-swing_dir).rotated(-rot_k * PI).angle()
		return
	swing_dir = get_local_mouse_position().normalized()
	
	var dir_vec := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	velocity = dir_vec * SPEED

	var dir: int = -1
	var angle := dir_vec.angle()
	if -PI/4.0 <= angle and angle < PI/4.0: dir = 0
	if -3.0*PI/4.0 < angle and angle <= -PI/4.0: dir = 1
	if angle <= -3.0*PI/4.0: dir = 2
	if 3.0*PI/4.0 <= angle: dir = 2
	if PI/4.0 <= angle and angle < 3.0*PI/4.0: dir = 3
	if dir_vec and dir != -1: 
		var pos := 0.0
		if animator.current_animation:
			pos = animator.current_animation_position
		if animator.current_animation != wAnims[dir]:
			animator.play(wAnims[dir])
			animator.seek(pos, true)
			last_dir = dir
	elif not dir_vec and last_dir != -1:
		animator.play(sAnims[last_dir])

	move_and_slide()

func _on_hit(attacker: Node, _hitdir: Vector2):
	if not $Invince.is_stopped(): return
	$Ouch.play()
	$Invince.start()
	$Flicker.start()
	hp -= 1
	if hp <= 0: queue_free()

func _on_something_hit(hittable: Node2D):
	animator.play("RESET")
	var hitdir := Vector2.from_angle(swing_pivot.global_rotation)
	if swing_left: hitdir = hitdir.rotated(PI / 2.0)
	else: hitdir = hitdir.rotated(-PI / 2.0)
	if hittable.has_method("_on_hit"): 
		hittable.call("_on_hit", self, hitdir)


func _on_invince_timeout() -> void:
	$Flicker.stop()
	visible = true


func _on_flicker_timeout() -> void:
	visible = not visible
