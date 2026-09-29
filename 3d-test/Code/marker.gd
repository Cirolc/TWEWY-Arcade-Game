extends MeshInstance3D

var comp
var dodge = 0
signal dodged
signal moved

func _process(_delta):
	comp = get_node("../Player").global_position.distance_to(global_position)
	if comp <= 1 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		visible = false
		moved.emit()
	if comp >= 2.5 and dodge == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		dodged.emit()
		dodge = 90
	if dodge != 0:
		dodge -= 1
