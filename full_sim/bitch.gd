extends RigidBody2D

func _on_kick(dir: Vector2, speed: float, sig: float):
	var force_dir := -dir.orthogonal()
	if speed < 0.03:
		print("HA! ONLY: ", speed)
		apply_force(force_dir * 20 * pow(2.0, speed*10) * sig)
	else:
		print("OUCH")
		apply_impulse(force_dir * speed * sig * 2000)
