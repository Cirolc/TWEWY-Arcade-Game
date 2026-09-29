extends Node

var wait = 51
var stop = false
var x = 0
var z = 0
var start = 300

var move = 0
var startmove = false
var complexcalc = 0
var lock = false

@export var slh: PackedScene
@export var frg: PackedScene

var click2d = Vector2.ZERO
var clickstart = Vector2.ZERO
var clickend = Vector2.ZERO
var atktype = 0
var comp

func _process(_delta):
	if not stop:
		if wait == 0:
			$Top/Camera3D.global_position.z += 0.1
		else:
			wait -= 1
			$Top/Camera3D.global_position.y = 40
			$Top/Camera3D.global_position.z = 30.81
	if $Top/Camera3D.global_position.z > 38.2 and not stop:
		$Top/Camera3D.global_position.z = 38.2
		stop=true
	if stop:
		$Top/Camera3D.global_position = $Player.global_position
		$Top/Camera3D.global_position.y += 40
		$Top/Camera3D.global_position.z += 39

	$Top/Camera3D.global_position.x = clamp($Top/Camera3D.global_position.x,-4.6,4.6)
	$Top/Camera3D.global_position.z = clamp($Top/Camera3D.global_position.z,-7,41.6)

	if startmove:
		if start != 0:
			if start < 283:
				$Top/Camera3D/Topper.position.x -= 0.016
				if $Top/Camera3D/Topper.position.x < -4.8:
					$Top/Camera3D/Topper.position.x = -4.8
					startmove = false
		else:
			complexcalc = $Top/Camera3D/Topper/Partner.position.y - 6.17
			if $Top/Camera3D/Topper.position.x != complexcalc:
				if $Top/Camera3D/Topper.position.x < complexcalc:
					$Top/Camera3D/Topper.position.x += 0.04
				elif $Top/Camera3D/Topper.position.x - complexcalc < 0.04 and $Top/Camera3D/Topper.position.x - complexcalc > -0.04:
					lock = true
				else:
					$Top/Camera3D/Topper.position.x -= 0.04
			if lock:
				$Top/Camera3D/Topper.position.x = complexcalc
			$Top/Camera3D/Topper.position.x = clamp($Top/Camera3D/Topper.position.x, -4.8, -4)

	if $Top/Camera3D/Topper/Partner.is_on_floor() == false:
		if move == 0 and startmove == false:
			move = 16
		move -= 1
		if move == 0:
			startmove = true
	elif startmove:
		move = 0
		startmove = false
		lock = false

	if start != 0:
		if start == 300:
			var frog = frg.instantiate()
			frog.initialize(300, 120, 2.6, 0, true, 0)
			frog.name="frog"
			add_child(frog)
			frog = frg.instantiate()
			frog.initialize(300, 130, -2.6, 0, false, 0)
			frog.name="frog2"
			add_child(frog)

			frog = frg.instantiate()
			frog.initialize(300, 120, 2.6, 0, true, 1)
			frog.name="tfrog"
			$Top/Camera3D/Topper.add_child(frog)
			frog = frg.instantiate()
			frog.initialize(300, 130, -2.6, 0, false, 1)
			frog.name="tfrog2"
			$Top/Camera3D/Topper.add_child(frog)
		start -= 1
		$Top/Camera3D/Topper/Sprite3D/AnimationPlayer.current_animation = "ye"
		startmove = true

func _input(_event: InputEvent) -> void:
	click2d = get_viewport().get_mouse_position()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if atktype == 0:
			clickstart = click2d
		clickend = click2d
		atktype += 1
	elif atktype != 0 and atktype <= 10 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		comp = clickend.distance_to(clickstart)
		if comp <= 10:
			pass
		else:
			var scale = comp
			var slash = slh.instantiate()
			comp = clickend - clickstart
			var rot = 0
			var angle = atan(comp[0]/comp[1])
			rot -= angle
			if comp[1] < 0:
				rot += deg_to_rad(180)
			slash.initialize(scale/64,rot,clickstart,clickend)
			add_child(slash)
		atktype = 0
	else:
		atktype = 0

func _on_floor_input_event(_camera, _event, click_position, _click_normal, _shape_idx):
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and start == 0:
		$Marker.transform.origin = click_position
		$Marker.visible = true
		$Marker.transform.origin[0] = clamp($Marker.transform.origin[0], -8, 8)
		$Marker.transform.origin[0] = clamp($Marker.transform.origin[0], $Top/Camera3D.global_position[0]-3.3, $Top/Camera3D.global_position[0]+3.3)
		$Marker.transform.origin[2] = clamp($Marker.transform.origin[2], -3, 4)
		$Marker.transform.origin[2] = clamp($Marker.transform.origin[2], $Top/Camera3D.global_position[2]-43, $Top/Camera3D.global_position[2]-36.5)
		click_position = ($Marker.transform.origin)
		$Player.direction = click_position
