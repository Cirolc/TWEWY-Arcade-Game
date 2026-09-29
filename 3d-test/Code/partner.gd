extends CharacterBody3D

var speed = 5
const jump = 9
const gravity = 20
var block = 0

var frame = 0
var start = 300
var delay = 0
var notjump = false

var s = randi() % 20
var sreact = false
var hurt = false
var GO = false

signal PartnerDamage

func _ready() -> void:
	HitSignals.hit.connect(_on_hit)

func _physics_process(delta: float) -> void:
	velocity.y -= gravity * delta
	if $AnimationPlayer.current_animation == "HitBack" or  $AnimationPlayer.current_animation == "HitFront":
		pass
	elif start == 0 and GO == false:
		if Input.is_action_just_pressed("Up") and is_on_floor() and delay == 0:
			$AnimationPlayer.current_animation="Jumpup"
		elif Input.is_action_just_pressed("Down") and is_on_floor() and delay == 0:
			$AnimationPlayer.current_animation="Guard"
			block = 32
			delay = 35

		if $AnimationPlayer.current_animation == "Jumpup":
			if delay == 0 and notjump == false:
				delay = 7
			delay -= 1
			if delay == 0:
				velocity.y = jump
				notjump = true
		if velocity.y < 0 and ($AnimationPlayer.current_animation == "Jumpdown" or $AnimationPlayer.current_animation == "Jumpup") and notjump == true:
			$AnimationPlayer.current_animation="Jumpdown"
			delay = 15
			notjump = false

		if velocity.y > -0.32 or velocity.y < -0.34:
			frame = 0
			sreact = false
		else:
			position.x = 0
			position.z = 0
			if block != 0:
					block -= 1
			if block == 0 and $AnimationPlayer.current_animation == "Guard":
				$AnimationPlayer.current_animation="Idle"
			if delay == 0 and hurt == false:
				frame += 1
				if frame > 250:
					if sreact == false:
						s = randi() % 20
						sreact = true
					if s <= 10:
						if frame < 261:
							$AnimationPlayer.current_animation="Idle start1"
						else:
							$AnimationPlayer.current_animation="Start1"
							frame -= 1
					else:
						$AnimationPlayer.current_animation="Start2"
						frame -= 1
				else:
					$AnimationPlayer.current_animation="Idle"
			elif hurt:
				$AnimationPlayer.current_animation="Hurt"
			else:
				delay -= 1
				frame = 0
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)
	else:
		start-=1
		if GO:
			$AnimationPlayer.current_animation="GameOver"
			position.x = 0
			position.y = 0
			position.z = 0
		elif start != 0:
			if s <= 10:
				$AnimationPlayer.current_animation="Start1"
			else:
				$AnimationPlayer.current_animation="Start2"
		else:
			$AnimationPlayer.current_animation="Idle"

	move_and_slide()

func _on_mis_partnerhurt() -> void:
	hurt = true

func _on_mis_game_over() -> void:
	GO = true

func _on_hit(a, b) -> void:
	if b == 1 and GO == false:
		if block <= 0:
			frame = 0
			PartnerDamage.emit(a)
			if $Sprite3D.flip_h:
				$AnimationPlayer.current_animation="HitBack"
			else:
				$AnimationPlayer.current_animation="HitFront"
		else:
			if block == 1:
				delay += 1
				block += 1
