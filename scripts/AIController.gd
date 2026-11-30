class_name AIController
extends Node
## No "AI" do Fighter.tscn. IA simples. level: 0 (facil) a 2 (dificil) -> pensa mais rapido e erra menos.

var level := 0      # definido pelo Fight.gd

@onready var me: Fighter = get_parent()

var _think := 0.0
var _move := 0.0
var _act := ""


func get_intent() -> Dictionary:
	var it := {"move": 0.0, "down": false, "jump": false, "dash": false,
		"attack": false, "heavy": false, "special": false}
	if me == null or me.opponent == null:
		return it
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	_think -= dt
	if _think <= 0.0:
		_think = maxf(0.08, 0.32 - 0.08 * level) * randf_range(0.7, 1.3)
		_decide(me.opponent)
	it.move = _move
	match _act:
		"attack": it.attack = true
		"heavy": it.heavy = true
		"special": it.special = true
		"jump": it.jump = true
		"dash": it.dash = true
		"drop":
			it.down = true
			it.jump = true
	_act = ""
	return it


func _decide(t: Fighter) -> void:
	var dx := t.global_position.x - me.global_position.x
	var dy := t.global_position.y - me.global_position.y
	var dist := absf(dx)
	var dir := signf(dx)
	if dir == 0.0:
		dir = 1.0
	_act = ""
	_move = dir

	# erro humano
	if randf() < 0.10 - 0.03 * level:
		_move = 0.0
		return

	var on_floor := me.is_on_floor()
	var on_platform := me.global_position.y < me.floor_y - 3.0

	# alvo em outro andar
	if dy < -45.0 and on_floor:
		_act = "jump"
		return
	if dy > 45.0 and on_floor and on_platform:
		_act = "drop"
		return

	# esquiva: atravessa/foge de golpe do oponente com dash (invulneravel)
	var t_attacking := t.state == Fighter.S.ATTACK or t.state == Fighter.S.HEAVY or t.state == Fighter.S.SPECIAL
	if t_attacking and dist < 70.0 and me.dash_cd <= 0.0 and randf() < 0.18 + 0.12 * level:
		_act = "dash"
		_move = dir if randf() < 0.5 else -dir
		return

	var near := absf(dy) < 36.0
	if near and dist <= me.reach_of("attack") + 14.0:
		var r := randf()
		if t.state == Fighter.S.HURT:
			_act = "attack" if r < 0.7 else "heavy"
		elif me.meter >= Fighter.METER_MAX and dist <= me.reach_of("special") + 14.0 and r < 0.6:
			_act = "special"
		elif r < 0.55:
			_act = "attack"
		elif r < 0.85:
			_act = "heavy"
		else:
			_move = -dir          # recua
		if _act != "special" and _act != "":
			_move = 0.0
		return

	if near and me.meter >= Fighter.METER_MAX and dist <= me.reach_of("special") + 14.0:
		_act = "special"
		_move = 0.0
		return
	if near and dist <= me.reach_of("heavy") + 14.0 and randf() < 0.5:
		_act = "heavy"
		_move = 0.0
		return

	# aproxima
	if dist > 120.0 and me.dash_cd <= 0.0 and randf() < 0.30:
		_act = "dash"
	elif randf() < 0.08 and on_floor:
		_act = "jump"
