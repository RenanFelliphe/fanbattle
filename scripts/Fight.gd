extends Node2D
## Raiz de Fight.tscn (Node2D). Filhos, NESTA ORDEM:
##   ArenaSlot (Node2D) -> FightersSlot (Node2D) -> HUD (opcional, depois)
## A arena vai dentro do ArenaSlot e os dois lutadores dentro do FightersSlot (cenas dos personagens).

const ROUND_TIME := 60.0
const ROUNDS_TO_WIN := 2

signal round_over(winner: Fighter)

@onready var arena_slot: Node2D = $ArenaSlot
@onready var fighters_slot: Node2D = $FightersSlot

var hud = null            # nó "HUD", se existir
var arena: Arena
var f1: Fighter
var f2: Fighter
var wins1 := 0
var wins2 := 0
var round_no := 0
var time_left := 0.0
var fighting := false


func _ready() -> void:
	Engine.time_scale = 1.0
	hud = get_node_or_null("HUD")
	_load_arena()

	f1 = _spawn_fighter(Game.p1_id)
	f2 = _spawn_fighter(Game.p2_id)
	f1.use_player("p1")
	if Game.mode == "arcade":
		f2.use_ai(clampi(Game.ladder_idx, 0, 2))
	else:
		f2.use_player("p2")
	f1.opponent = f2
	f2.opponent = f1
	f1.died.connect(_on_died)
	f2.died.connect(_on_died)

	if hud != null:
		hud.setup(Game.CHARS[Game.p1_id].name, Game.CHARS[Game.p2_id].name)

	_reset_round()
	_run_match()


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _load_arena() -> void:
	var path: String = Game.ARENAS[Game.pick_arena()].scene
	if not ResourceLoader.exists(path):
		push_warning("Arena '%s' ainda nao existe. Usando Budokai." % path)
		path = Game.ARENAS["budokai"].scene
	var ps: PackedScene = load(path)
	arena = ps.instantiate() as Arena
	arena_slot.add_child(arena)


func _spawn_fighter(char_id: String) -> Fighter:
	var ps: PackedScene = load(Game.CHARS[char_id].scene)
	var f := ps.instantiate() as Fighter
	fighters_slot.add_child(f)
	f.floor_y = arena.get_floor_y()
	return f


func _physics_process(delta: float) -> void:
	if fighting:
		time_left -= delta
		if time_left <= 0.0:
			_timeout()
	if hud != null:
		hud.refresh(f1, f2, time_left, wins1, wins2)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Engine.time_scale = 1.0
		if ResourceLoader.exists(Game.SCENE_TITLE):
			Game.go(Game.SCENE_TITLE)
		else:
			get_tree().quit()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		Game.debug = not Game.debug     # mostra hitboxes (e use Depurar > Formas de colisao visiveis)


func _show(s: String, size: int = 24) -> void:
	if hud != null:
		hud.show_msg(s, size)
	else:
		print(s)


func _hide() -> void:
	if hud != null:
		hud.hide_msg()


func _run_match() -> void:
	var n1: String = Game.CHARS[Game.p1_id].name
	var n2: String = Game.CHARS[Game.p2_id].name
	_show("%s  VS  %s" % [n1, n2], 18)
	await get_tree().create_timer(1.5).timeout

	while wins1 < ROUNDS_TO_WIN and wins2 < ROUNDS_TO_WIN:
		round_no += 1
		_reset_round()
		_show("ROUND %d" % round_no)
		await get_tree().create_timer(1.1).timeout
		_show("FIGHT!")
		get_tree().create_timer(0.7).timeout.connect(_hide)
		_set_active(true)
		time_left = ROUND_TIME
		fighting = true

		var w: Fighter = await round_over

		_set_active(false)
		if w == f1:
			wins1 += 1
		elif w == f2:
			wins2 += 1
		if w != null:
			_show("K.O.", 32)
			Engine.time_scale = 0.4
		else:
			_show("TEMPO!", 24)
		await get_tree().create_timer(1.3, true, false, true).timeout
		Engine.time_scale = 1.0
		if w != null and wins1 < ROUNDS_TO_WIN and wins2 < ROUNDS_TO_WIN:
			var wid: String = Game.p1_id if w == f1 else Game.p2_id
			_show("%s VENCEU O ROUND" % Game.CHARS[wid].name, 14)
			await get_tree().create_timer(1.4).timeout

	var p1_won := wins1 > wins2
	var winner_id: String = Game.p1_id if p1_won else Game.p2_id
	_show("%s VENCEU!" % Game.CHARS[winner_id].name, 22)
	await get_tree().create_timer(2.2).timeout
	Game.fight_finished(p1_won)


func _reset_round() -> void:
	f1.reset_for_round(arena.spawn1.global_position, 1)
	f2.reset_for_round(arena.spawn2.global_position, -1)
	time_left = ROUND_TIME
	_set_active(false)


func _set_active(b: bool) -> void:
	f1.active = b
	f2.active = b


func _on_died(dead: Fighter) -> void:
	if not fighting:
		return
	fighting = false
	round_over.emit(f2 if dead == f1 else f1)


func _timeout() -> void:
	fighting = false
	var r1 := f1.hp / f1.max_hp
	var r2 := f2.hp / f2.max_hp
	var w: Fighter = null
	if r1 > r2:
		w = f1
	elif r2 > r1:
		w = f2
	round_over.emit(w)
