class_name Fighter
extends CharacterBody2D
## BASE de todos os lutadores: mecanica identica para todos.
## Cada personagem (Goku.gd, Superman.gd...) so estende esta classe e preenche `id` e `data` no _init().
## Cena: Fighter.tscn = CharacterBody2D > CollisionShape2D, Sprite (AnimatedSprite2D),
##                      PlayerInput (PlayerController), AI (AIController)

signal died(fighter: Fighter)

enum S { IDLE, RUN, AIR, DASH, ATTACK, HEAVY, SPECIAL, HURT, DEAD }

const GRAVITY := 900.0
const MAX_FALL := 420.0
const BODY_W := 20.0
const BODY_H := 52.0
const METER_MAX := 100.0
const NO_INTENT := {"move": 0.0, "down": false, "jump": false, "dash": false,
	"attack": false, "heavy": false, "special": false}

var id := ""
var data: Dictionary = {}
var controller = null          # PlayerInput ou AI (qualquer no com get_intent())
var opponent: Fighter = null
var active := false            # false = sem input (intro / fim de round)
var floor_y := 216.0

var facing := 1
var hp := 100.0
var max_hp := 100.0
var meter := 0.0
var state: int = S.IDLE
var state_time := 0.0
var invuln := false
var freeze := 0.0              # hit-stop
var flash := 0.0
var hit_done := false
var cur_move: Dictionary = {}
var dash_dir := 1
var dash_cd := 0.0
var air_jumps_left := 0
var drop_timer := 0.0
var hitstun := 0.0
var _lunged := false

var _anim := ""

# Animacoes lidas de res://assets/characters/<id>/<anim>/*.png  [fps, loop]
const ANIMS := {
	"idle": [8.0, true], "run": [12.0, true], "jump": [10.0, false],
	"dash": [12.0, false], "attack": [14.0, false], "heavy": [12.0, false],
	"special": [12.0, false], "hurt": [10.0, false], "death": [8.0, false],
}

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var player_input: PlayerController = $PlayerInput
@onready var ai: AIController = $AI


## Cada personagem (Goku.gd...) sobrescreve esta funcao e preenche `id` e `data`.
func _define() -> void:
	pass


func _ready() -> void:
	_define()
	if data.is_empty():
		push_error("Fighter sem dados: a cena '%s' precisa usar o script do personagem (Goku.gd, Superman.gd...), nao o Fighter.gd." % scene_file_path)
		set_physics_process(false)
		return
	max_hp = data.hp
	hp = max_hp
	# Se voce montou o SpriteFrames no editor, ele e respeitado. Senao le das pastas.
	if sprite.sprite_frames == null:
		sprite.sprite_frames = _build_frames()
	var sc: float = data.sprite_scale
	sprite.scale = Vector2(sc, sc)
	_play("idle")


## Chamados pelo Fight.gd depois de instanciar o lutador.
func use_player(prefix: String) -> void:
	player_input.prefix = prefix
	controller = player_input


func use_ai(level: int) -> void:
	ai.level = level
	controller = ai


func _build_frames() -> SpriteFrames:
	var base := "res://assets/characters/%s/" % id
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	var found := false
	for k in ANIMS.keys():
		var anim: String = k
		var dir_path := base + anim
		if not DirAccess.dir_exists_absolute(dir_path):
			continue
		var files: Array[String] = []
		for fl in DirAccess.get_files_at(dir_path):
			var fname: String = fl.trim_suffix(".import")
			if fname.ends_with(".png") and not files.has(fname):
				files.append(fname)
		if files.is_empty():
			continue
		files.sort()
		frames.add_animation(anim)
		frames.set_animation_speed(anim, ANIMS[anim][0])
		frames.set_animation_loop(anim, ANIMS[anim][1])
		for fname in files:
			frames.add_frame(anim, load(dir_path + "/" + fname))
		found = true
	if not found:
		return null
	return frames


func reset_for_round(pos: Vector2, face: int) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	facing = face
	hp = max_hp
	invuln = false
	freeze = 0.0
	flash = 0.0
	drop_timer = 0.0
	dash_cd = 0.0
	set_collision_mask_value(2, true)
	_set_state(S.IDLE, true)
	_anim = ""


func reach_of(key: String) -> float:
	return float(data.moves[key].reach)


func is_free() -> bool:
	return state == S.IDLE or state == S.RUN or state == S.AIR


func hurt_rect() -> Rect2:
	return Rect2(global_position.x - BODY_W / 2.0, global_position.y - BODY_H, BODY_W, BODY_H)


func hit_rect() -> Rect2:
	var w: float = cur_move.reach
	var h: float = cur_move.height
	var x0 := global_position.x + (BODY_W / 2.0 if facing > 0 else -BODY_W / 2.0 - w)
	var y0 := global_position.y - BODY_H + float(cur_move.y)
	return Rect2(x0, y0, w, h)


func _in_active_phase() -> bool:
	if not (state == S.ATTACK or state == S.HEAVY or state == S.SPECIAL):
		return false
	var su: float = cur_move.startup
	var ac: float = cur_move.active
	return state_time >= su and state_time < su + ac


# ------------------------------------------------------------------
func _physics_process(delta: float) -> void:
	if freeze > 0.0:
		freeze -= delta
		return
	state_time += delta
	dash_cd = maxf(0.0, dash_cd - delta)
	flash = maxf(0.0, flash - delta)
	if drop_timer > 0.0:
		drop_timer -= delta
		if drop_timer <= 0.0:
			set_collision_mask_value(2, true)

	var it := _intent()

	if opponent != null and is_free():
		facing = 1 if opponent.global_position.x >= global_position.x else -1

	match state:
		S.IDLE, S.RUN, S.AIR:
			_free_state(it, delta)
		S.DASH:
			_dash_state()
		S.ATTACK, S.HEAVY, S.SPECIAL:
			_move_state(delta)
		S.HURT:
			_hurt_state(delta)
		S.DEAD:
			velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)

	if state != S.DASH:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

	move_and_slide()

	if is_on_floor():
		air_jumps_left = int(data.air_jumps)
	global_position.x = clampf(global_position.x, 12.0, Game.W - 12.0)

	_update_visual()
	queue_redraw()


func _intent() -> Dictionary:
	if not active or state == S.DEAD or controller == null:
		return NO_INTENT
	return controller.get_intent()


func _free_state(it: Dictionary, delta: float) -> void:
	var mv: float = it.move
	var spd: float = data.speed
	var accel := 2600.0 if is_on_floor() else 1400.0
	velocity.x = move_toward(velocity.x, mv * spd, accel * delta)

	if it.jump:
		if is_on_floor():
			if it.down and global_position.y < floor_y - 3.0:
				drop_timer = 0.22
				set_collision_mask_value(2, false)
				velocity.y = 60.0
			else:
				velocity.y = -float(data.jump)
		elif air_jumps_left > 0:
			air_jumps_left -= 1
			velocity.y = -float(data.jump) * 0.9

	if it.dash and dash_cd <= 0.0:
		_start_dash(mv)
	elif it.special and meter >= METER_MAX:
		meter = 0.0
		_start_move("special", S.SPECIAL)
	elif it.heavy:
		_start_move("heavy", S.HEAVY)
	elif it.attack:
		_start_move("attack", S.ATTACK)

	if is_free():
		if is_on_floor() and velocity.y >= 0.0:
			_set_state(S.RUN if (absf(velocity.x) > 10.0 and absf(mv) > 0.1) else S.IDLE)
		else:
			_set_state(S.AIR)


func _start_dash(mv: float) -> void:
	dash_dir = int(signf(mv)) if absf(mv) > 0.1 else facing
	_set_state(S.DASH, true)
	invuln = true
	velocity.y = 0.0
	dash_cd = 0.55
	_play("dash")


func _dash_state() -> void:
	velocity.x = dash_dir * float(data.dash_speed)
	velocity.y = 0.0
	if state_time >= float(data.dash_time):
		invuln = false
		velocity.x *= 0.3
		_set_state(S.IDLE if is_on_floor() else S.AIR)


func _start_move(key: String, st: int) -> void:
	cur_move = data.moves[key]
	hit_done = false
	_lunged = false
	_set_state(st, true)
	var total: float = float(cur_move.startup) + float(cur_move.active) + float(cur_move.recover)
	_play(key, total)


func _move_state(delta: float) -> void:
	var su: float = cur_move.startup
	var ac: float = cur_move.active
	var rc: float = cur_move.recover
	if not _lunged and state_time >= su:
		_lunged = true
		velocity.x = facing * float(cur_move.lunge)
	velocity.x = move_toward(velocity.x, 0.0, (700.0 if _lunged else 900.0) * delta)
	if state_time >= su and state_time < su + ac and not hit_done:
		_check_hit()
	if state_time >= su + ac + rc:
		_set_state(S.IDLE if is_on_floor() else S.AIR)


func _check_hit() -> void:
	if opponent == null or opponent.invuln or opponent.state == S.DEAD:
		return
	if hit_rect().intersects(opponent.hurt_rect()):
		hit_done = true
		meter = minf(METER_MAX, meter + float(cur_move.dmg) * 1.2)
		opponent.take_hit(self, cur_move)


func take_hit(attacker: Fighter, m: Dictionary) -> void:
	var dmg: float = m.dmg
	hp = maxf(0.0, hp - dmg)
	meter = minf(METER_MAX, meter + dmg * 0.6)
	flash = 0.12
	var hs := 0.04 + dmg * 0.004
	freeze = hs
	attacker.freeze = hs
	invuln = false
	hitstun = m.stun
	var kx: float = attacker.facing * float(m.kb_x)
	var ky: float = float(m.kb_y)
	if hp <= 0.0:
		velocity = Vector2(kx * 1.5, -ky * 1.5)
		_set_state(S.DEAD, true)
		_play("death")
		died.emit(self)
	else:
		velocity = Vector2(kx, -ky)
		_set_state(S.HURT, true)
		_play("hurt")


func _hurt_state(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, 300.0 * delta)
	if state_time >= hitstun:
		_set_state(S.IDLE if is_on_floor() else S.AIR)


func _set_state(s: int, force: bool = false) -> void:
	if s != state or force:
		state = s
		state_time = 0.0


# ------------------------------------------------------------------ visual
func _update_visual() -> void:
	sprite.flip_h = facing < 0
	if state == S.ATTACK or state == S.HEAVY or state == S.SPECIAL:
		return
	var a := "idle"
	match state:
		S.RUN: a = "run"
		S.AIR: a = "jump"
		S.DASH: a = "dash"
		S.HURT: a = "hurt"
		S.DEAD: a = "death"
	if a != _anim:
		_play(a)


func _play(anim: String, fit_time: float = 0.0) -> void:
	_anim = anim
	if sprite.sprite_frames == null:
		return
	var use := anim
	if not sprite.sprite_frames.has_animation(use):
		use = "idle"
		if not sprite.sprite_frames.has_animation(use):
			return
	var t: Texture2D = sprite.sprite_frames.get_frame_texture(use, 0)
	if t != null:
		sprite.offset = Vector2(0, -t.get_height() / 2.0)   # pes na origem
	var speed := 1.0
	if fit_time > 0.0:
		var n := sprite.sprite_frames.get_frame_count(use)
		var fps := sprite.sprite_frames.get_animation_speed(use)
		if n > 0 and fps > 0.0:
			speed = (float(n) / fps) / fit_time
	sprite.speed_scale = speed
	sprite.play(use)


func _draw() -> void:
	if sprite.sprite_frames == null:
		# placeholder ate os sprites entrarem
		var col: Color = data.color
		if flash > 0.0:
			col = Color.WHITE
		if state == S.DEAD:
			col = col.darkened(0.5)
		col.a = 0.45 if invuln else 1.0
		draw_rect(Rect2(-BODY_W / 2.0, -BODY_H, BODY_W, BODY_H), col)
		draw_circle(Vector2(0, -BODY_H - 4.0), 5.0, col.lightened(0.2))
		draw_rect(Rect2(facing * 3.0 - 1.0, -BODY_H - 6.0, 3.0, 2.0), Color.BLACK)
		Game.text(self, data.name, Vector2(-24, -BODY_H - 12.0), 8, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 48.0)
		if _in_active_phase():
			var r := hit_rect()
			r.position -= global_position
			draw_rect(r, Color(1, 1, 1, 0.55))
	if Game.debug:
		draw_rect(Rect2(-BODY_W / 2.0, -BODY_H, BODY_W, BODY_H), Color(0, 1, 0, 0.9), false)
		if _in_active_phase():
			var r2 := hit_rect()
			r2.position -= global_position
			draw_rect(r2, Color(1, 0, 0, 0.9), false)
