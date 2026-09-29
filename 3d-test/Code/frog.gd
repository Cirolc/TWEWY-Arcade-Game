extends CharacterBody3D

var speed = 6
const jump = 6
const gravity = 20
var direction = Vector3.ZERO
var mode

var timer = 0
var land = false
var frame = 0
var random = 0
var delay = 0
var start = 0
var turn = 0

var player
var dist = 0

func initialize(s, t, px, pz, flip, m) -> void:
	$AnimationPlayer.current_animation="Idle"
	$Static/Sprite3D.flip_h = flip
	start = s
	turn = t
	position.x = px
	position.z = pz
	position.y = 0.64
	scale *= 0.8
	mode = m

func _physics_process(delta: float) -> void:
	velocity.y -= gravity * delta
	if start != 0:
		if start <= 81:
			$AnimationPlayer.current_animation="Croak"
		else:
			$AnimationPlayer.current_animation="Blink"
		start -= 1
		if turn != 0:
			turn -= 1
		else:
			$Static/Sprite3D.rotation.y -= deg_to_rad(5)
			if rad_to_deg($Static/Sprite3D.rotation.y) < 0:
				$Static/Sprite3D.rotation.y = deg_to_rad(0)
	else:
		if timer == 0 and delay == 0:
			random = randi() % 100

		if random == 99 and mode == 0:
			if timer == 0:
				timer = 52
			timer -= 1

			if land == false:
				$AnimationPlayer.current_animation="Leap"
				if timer <= 39 and timer >= 5:
					if $Static/Sprite3D.flip_h == true:
						velocity.x = -speed
					elif $Static/Sprite3D.flip_h == false:
						velocity.x = speed
				else:
					velocity.x = 0
				if timer == 39:
					velocity.y = jump

			else:
				$AnimationPlayer.current_animation="Land"
				if timer <= 57 and timer >= 9:
					velocity.z = 0
					set_collision_layer_value(2, true)
					if timer > 35:
						if $Static/Sprite3D.flip_h == true:
							velocity.x = -speed
						elif $Static/Sprite3D.flip_h == false:
							velocity.x = speed
					else:
						if $Static/Sprite3D.flip_h == false:
							velocity.x = -speed
						elif $Static/Sprite3D.flip_h == true:
							velocity.x = speed
				else:
					velocity.x = 0
					velocity.z = 0
					if timer > 9:
						player = get_node("../Player")
						var offset = global_position - player.global_position
						global_position = player.global_position + offset
						global_position.z = player.global_position.z
						velocity.y = 0
				if timer == 57:
					velocity.y = jump
					HitSignals.hit.emit(7, 0)
				elif timer == 35:
					$Static/Sprite3D.flip_h = not $Static/Sprite3D.flip_h

			if timer == 0:
				$AnimationPlayer.current_animation="Idle"
				land = false
			frame = 0
		elif random >= 94 and mode == 0:
			if timer == 0:
				timer = 33

			$AnimationPlayer.current_animation="Jump"
			timer -= 1
			if timer <= 28 and timer >= 16:
				if timer == 28:
					direction = get_node("../Player").global_position
					if direction.x <= global_position[0]:
						direction.x = -90
					elif direction.x > global_position[0]:
						direction.x = 90
					if direction.z <= global_position[2]:
						direction.z = -90
					elif direction.z > global_position[2]:
						direction.z = 90
				look_at(direction, Vector3.UP)
				rotation.x = 0
				rotation.z = 0
				$Static.rotation.y = -rotation.y
				velocity = -transform.basis.z * speed
			else:
				velocity = Vector3.ZERO

			if timer == 0:
				$AnimationPlayer.current_animation="Idle"
			frame = 0

		elif random >= 98 and mode == 1:
			player = get_node("../Partner")
			if timer == 0:
				timer = 52
				dist = position.distance_to(player.position) * 5
			timer -= 1

			look_at(direction, Vector3.UP)
			rotation.x = 0
			rotation.z = 0
			$Static/Sprite3D.rotation.y = -rotation.y

			if land == false and timer <= 52:
				$AnimationPlayer.current_animation="Leap"
				if timer <= 39 and timer >= 5:
					velocity.x = -transform.basis.z.x * speed * dist
					velocity.z = -transform.basis.z.y * speed * dist
				else:
					velocity.x = 0
				if timer == 39:
					velocity.y = jump

			elif land:
				$AnimationPlayer.current_animation="Land"
				if timer <= 57 and timer >= 9:
					velocity.x = transform.basis.z.x * speed * dist / 2
					velocity.z = transform.basis.z.y * speed * dist / 2
					set_collision_layer_value(2, true)
				else:
					velocity.x = 0
					velocity.z = 0
					if timer > 9:
						velocity.y = 0
				if timer == 57:
					velocity.y = jump
					HitSignals.hit.emit(7, 1)
				elif timer == 35:
					$Static/Sprite3D.flip_h = not $Static/Sprite3D.flip_h

			else:
				$AnimationPlayer.current_animation="Idle"

			if timer == 0:
				$AnimationPlayer.current_animation="Idle"
				land = false
			frame = 0

		else:
			velocity.x = 0
			velocity.z = 0
			if frame >= 30:
				if random <= 50:
					$AnimationPlayer.current_animation="Blink"
					delay = 60
				else:
					$AnimationPlayer.current_animation="Croak"
					delay = 125
				frame = 0
			else:
				if delay == 0 or $AnimationPlayer.current_animation == "":
					$AnimationPlayer.current_animation="Idle"
					frame += 1
			if delay != 0:
				delay -= 1

		for index in range(get_slide_collision_count()):
			var collision = get_slide_collision(index)
			if collision.get_collider() == null:
				continue
			if collision.get_collider().is_in_group("Player"):
				if $AnimationPlayer.current_animation == "Leap" and timer <= 39 and timer >= 13 and land == false:
					$AnimationPlayer.current_animation = "Land"
					$Static/Sprite3D.flip_h = not $Static/Sprite3D.flip_h
					timer = 88
					land = true
					set_collision_layer_value(2, false)
				else:
					collision = collision.get_position()

	if $AnimationPlayer.current_animation != "Land" and mode == 0:
		if direction.x <= global_position[0]:
			$Static/Sprite3D.flip_h = true
		elif direction.x > global_position[0]:
			$Static/Sprite3D.flip_h = false
	if $AnimationPlayer.current_animation != "Land" and mode == 1:
		player = get_node("../Partner")
		if player.position.x <= position.x:
			$Static/Sprite3D.flip_h = true
		elif player.position.x > position.x:
			$Static/Sprite3D.flip_h = false
	if mode == 0:
		global_position.x = clamp(global_position.x, -8, 8)
		global_position.z = clamp(global_position.z, -3, 4)
	else:
		position.x = clamp(position.x, -3, 3)
	move_and_slide()
