extends Label

@export var ears: Ears
@export var radians: bool

func _process(_delta):
	if radians: text = "Rot speed: %+05.2f" % ears.rot_speed
	else:  text = "Rot speed: %+06.2f" % rad_to_deg(ears.rot_speed)
