extends Node

var position
var clickstart
var clickend
var scale
var frames = 0

func initialize(s, rot, cs, ce) -> void:
	$AnimationPlayer.play("ON")
	$Sprite2D.rotation = rot
	clickstart = cs
	clickend = ce
	scale = s

func _process(_delta: float) -> void:
	position = ((clickend - clickstart) / 2) + clickstart
	if frames > 0 and frames < 5:
		position = ((clickend - clickstart) / 10 * 5.5) + clickstart
		if frames == 1:
			scale = scale / 10 * 9
	elif frames > 4 and frames < 9:
		position = ((clickend - clickstart) / 10 * 7) + clickstart
		if frames == 5:
			scale = scale / 9 * 8
	elif frames > 8 and frames < 12:
		position = ((clickend - clickstart) / 10 * 8.5) + clickstart
		if frames == 9:
			scale = scale / 8 * 5
	elif frames > 11 and frames < 14:
		position = ((clickend - clickstart) / 10 * 9) + clickstart
		if frames == 12:
			scale = scale / 5 * 4
	elif frames > 13 and frames < 17:
		position = ((clickend - clickstart) / 10 * 9.75) + clickstart
		if frames == 14:
			scale = scale / 4 * 2
	$Sprite2D.global_position = position
	$Sprite2D.global_scale.y = scale
	frames += 1

func _on_timer_timeout() -> void:
	queue_free()
