extends Label

@export var b: BnuuyWalk
@export var radians: bool

func _process(_delta):
	if radians: text = "Rot speed: %+05.2f" % b.ear_rot_speed
	else:  text = "Rot speed: %+06.2f" % rad_to_deg(b.ear_rot_speed)
