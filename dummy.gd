extends AnimatableBody2D

func _on_hit(hitter: Node, dir: Vector2):
	position += dir*8.0
