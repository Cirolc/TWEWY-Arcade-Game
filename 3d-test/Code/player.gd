extends CharacterBody3D

var speed = 4
var Dodge_speed = 10
var fall_acceleration = 20
var jump_impulse = 10
var bounce_impulse = 16

var frame = 0
var comp
var hurt = false
var GO = false

var start = 300
var dodge = 0
var direction = Vector3.ZERO

signal NekuDamage

func _ready() -> void:
	HitSignals.hit.connect(_on_hit)

func _physics_process(delta):
	if start == 0 and GO == false:
		velocity.y -= fall_acceleration * delta
		if $AnimationPlayer.current_animation == "Hit":
			frame = 0
			velocity.z = 0
			if $Sprite3D.flip_h:
				velocity.x = -0.1
			else:
				velocity.x = 0.1
		elif direction:
			frame = 0
			look_at(direction, Vector3.UP)
			rotation.x = 0
			rotation.z = 0
			$Sprite3D.rotation.y = -rotation.y
			comp = global_position.distance_to(get_node("../Marker").global_position)

			if dodge != 0:
				if dodge < 38 and dodge > 6:
					if comp < 2:
						velocity = -transform.basis.z * (Dodge_speed + comp * 5)
					else:
						velocity = -transform.basis.z * Dodge_speed * 2
				else:
					velocity.x = 0
					velocity.z = 0
				$AnimationPlayer.current_animation="Dodge"
				dodge -= 1
			else:
				$AnimationPlayer.current_animation="Run"
				if comp < 2:
					velocity = -transform.basis.z * (speed + comp * 2)
				else:
					velocity = -transform.basis.z * speed * 2

			if transform.origin.distance_to(direction) < 1:
				velocity = Vector3.ZERO
		else:
			velocity.x = 0
			velocity.z = 0
			if not hurt:
				frame += 1
				if frame > 240:
					if frame < 251:
						$AnimationPlayer.current_animation="Idle start"
					else:
						$AnimationPlayer.current_animation="Start"
						frame -= 1
				else:
					$AnimationPlayer.current_animation="Idle"
			else:
				$AnimationPlayer.current_animation="Hurt"

		if $AnimationPlayer.current_animation != "Hit":
			if direction.x < global_position[0]:
				$Sprite3D.flip_h = false
			elif direction.x > global_position[0]:
				$Sprite3D.flip_h = true

		for index in range(get_slide_collision_count()):
			var collision = get_slide_collision(index)
			if collision.get_collider() == null:
				continue
	else:
		start-=1
		if GO:
			$AnimationPlayer.current_animation="GameOver"
		elif start != 0:
			$AnimationPlayer.current_animation="Start"
		else:
			$AnimationPlayer.current_animation="Idle"
	global_position.x = clamp(global_position.x, -8, 8)
	global_position.z = clamp(global_position.z, -3, 4)
	move_and_slide()

func _on_marker_moved():
	direction = Vector3.ZERO
	velocity.x = 0
	velocity.z = 0

func _on_marker_dodged() -> void:
	dodge = 46

func _on_mis_nekuhurt() -> void:
	hurt = true

func _on_mis_game_over() -> void:
	GO = true

func _on_hit(a, b):
	if b == 0 and GO == false:
		if dodge == 0:
			NekuDamage.emit(a)
			$AnimationPlayer.current_animation="Hit"
