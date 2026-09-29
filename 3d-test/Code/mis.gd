extends Node

func _ready():
	$ColorRect.visible = true
	$Back.play("start")

var hp = 1000
var dmg = 0
var mdmg = 982 / float(hp)
var rdmg = 0
var timerNeku = 0
var timerPartner = 0
var damageNeku = 1131
var damagePartner = -1202
var GO = false

signal Nekuhurt
signal Partnerhurt
signal GameOver

func _physics_process(_delta):
	if Input.is_action_just_pressed("Test2"):
		timerNeku = 30
		dmg = 250
		rdmg = mdmg * dmg
		hp -= dmg
		if hp < 0:
			hp += dmg
			rdmg = mdmg * hp
			hp = 0
		damageNeku -= rdmg
	if Input.is_action_just_pressed("Test1"):
		timerPartner = 30
		dmg = 250
		rdmg = mdmg * dmg
		hp -= dmg
		if hp < 0:
			hp += dmg
			rdmg = mdmg * hp
			hp = 0
		damagePartner += rdmg

	if $Normal/Down/Missing.global_position.x != damageNeku and timerNeku == 0:
		$Normal/Down/Missing.global_position.x -= 4
	if $Normal/Up/Missing.global_position.x != damagePartner and timerPartner == 0:
		$Normal/Up/Missing.global_position.x += 4

	if timerNeku != 0:
		timerNeku -= 1
	if timerPartner != 0:
		timerPartner -= 1
	if damageNeku <= 640:
		Nekuhurt.emit()
	if damagePartner >= -711:
		Partnerhurt.emit()

	if hp <= 250 and hp != 0:
		$Normal/Bar.current_animation="Blink"
	else:
		$Normal/Bar.current_animation="Fine"
	if hp == 0 and GO == false:
		$Back.current_animation="GameOver"
		GameOver.emit()
		get_node("../Music").playing=false
		GO = true

	if GO:
		var statict = $Off/Static.global_position.x
		statict += 20
		if statict >= 1280:
			statict -= 1280
		$Off/Static.global_position.x = statict

	$Normal/Down/Damage.global_position.x = damageNeku
	$Normal/Down/Missing.global_position.x = clamp($Normal/Down/Missing.global_position.x, damageNeku, 1134)
	$Normal/Up/Damage.global_position.x = damagePartner
	$Normal/Up/Missing.global_position.x = clamp($Normal/Up/Missing.global_position.x, -1202, damagePartner)


func _on_player_neku_damage(a) -> void:
	timerNeku = 30
	dmg = a
	rdmg = mdmg * dmg
	hp -= dmg
	if hp < 0:
		hp += dmg
		rdmg = mdmg * hp
		hp = 0
	damageNeku -= rdmg

func _on_partner_partner_damage(a) -> void:
	timerPartner = 30
	dmg = a
	rdmg = mdmg * dmg
	hp -= dmg
	if hp < 0:
		hp += dmg
		rdmg = mdmg * hp
		hp = 0
	damagePartner += rdmg
