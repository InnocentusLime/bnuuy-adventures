extends Node2D

func _on_enter(hittable: Node):
	if hittable.has_method("_on_hit"):
		hittable.call("_on_hit", self, Vector2.UP)
