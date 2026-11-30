extends Node
## AUTOLOAD  (Project Settings > Globals > Autoload, nome: Game)
## Dados dos personagens/arenas, input, fluxo de telas.

const W := 480
const H := 270

const SCENE_TITLE := "res://scenes/Title.tscn"
const SCENE_SELECT := "res://scenes/CharSelect.tscn"
const SCENE_FIGHT := "res://scenes/Fight.tscn"
const SCENE_END := "res://scenes/EndScreen.tscn"

const ORDER := ["goku", "superman", "kratos", "saitama"]

# Cada arena e uma cena montada no editor (res://scenes/arenas/). Fight.gd instancia a cena.
var ARENAS := {
	"budokai": {"name": "Torneio de Artes Marciais", "scene": "res://scenes/arenas/Budokai.tscn"},
	"fortaleza": {"name": "Fortaleza da Solidao", "scene": "res://scenes/arenas/Fortaleza.tscn"},
	"gaia": {"name": "Costas da Gaia", "scene": "res://scenes/arenas/Gaia.tscn"},
	"supermercado": {"name": "Supermercado", "scene": "res://scenes/arenas/Supermercado.tscn"},
}

# Registro dos personagens (so o que as TELAS precisam saber).
# Stats e golpes ficam em cada script de personagem (Goku.gd, Superman.gd...).
var CHARS := {
	"goku": {"name": "GOKU", "color": Color("e8742a"), "arena": "budokai",
		"hp": 100.0, "speed": 120.0, "air_jumps": 1,
		"tag": "\"Ele nem estava levando a serio!\"",
		"scene": "res://scenes/characters/Goku.tscn"},
	"superman": {"name": "SUPERMAN", "color": Color("2a5ee8"), "arena": "fortaleza",
		"hp": 100.0, "speed": 115.0, "air_jumps": 1,
		"tag": "\"O Superman ganha de qualquer um!\"",
		"scene": "res://scenes/characters/Superman.tscn"},
	"kratos": {"name": "KRATOS", "color": Color("c83030"), "arena": "gaia",
		"hp": 90.0, "speed": 105.0, "air_jumps": 1,
		"tag": "\"O Kratos mata ate os deuses de verdade!\"",
		"scene": "res://scenes/characters/Kratos.tscn"},
	"saitama": {"name": "SAITAMA", "color": Color("f0d030"), "arena": "supermercado",
		"hp": 90.0, "speed": 105.0, "air_jumps": 1,
		"tag": "\"Um soco so.\"",
		"scene": "res://scenes/characters/Saitama.tscn"},
}

# ---------------- estado do jogo ----------------
var mode := "arcade"      # "arcade" (vs CPU) ou "versus" (2 jogadores)
var p1_id := "superman"
var p2_id := "goku"
var ladder: Array = []
var ladder_idx := 0
var result := {}
var debug := false


func _ready() -> void:
	_setup_input()


# ---------------- fluxo ----------------
func go(path: String) -> void:
	get_tree().change_scene_to_file(path)


func start_arcade(p1: String) -> void:
	mode = "arcade"
	p1_id = p1
	ladder = ORDER.filter(func(c): return c != p1)
	ladder_idx = 0
	p2_id = ladder[0]
	go(SCENE_FIGHT)


func start_versus(p1: String, p2: String) -> void:
	mode = "versus"
	p1_id = p1
	p2_id = p2
	go(SCENE_FIGHT)


func pick_arena() -> String:
	if mode == "arcade":
		return CHARS[p2_id].arena
	var who: String = [p1_id, p2_id].pick_random()
	return CHARS[who].arena


func fight_finished(p1_won: bool) -> void:
	if mode == "arcade":
		if p1_won:
			ladder_idx += 1
			if ladder_idx >= ladder.size():
				result = {"win": true, "winner": p1_id, "mode": mode}
				go(SCENE_END)
			else:
				p2_id = ladder[ladder_idx]
				go(SCENE_FIGHT)
		else:
			result = {"win": false, "winner": p2_id, "mode": mode}
			go(SCENE_END)
	else:
		result = {"win": p1_won, "winner": p1_id if p1_won else p2_id, "mode": mode}
		go(SCENE_END)


# ---------------- util ----------------
func text(ci: CanvasItem, s: String, pos: Vector2, size: int, color: Color = Color.WHITE, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	# usar somente dentro do _draw() do 'ci'
	var font := ThemeDB.fallback_font
	ci.draw_string(font, pos + Vector2(1, 1), s, align, width, size, Color(0, 0, 0, 0.85))
	ci.draw_string(font, pos, s, align, width, size, color)


# ---------------- input ----------------
func _setup_input() -> void:
	var p1 := {"left": KEY_A, "right": KEY_D, "up": KEY_W, "down": KEY_S,
		"attack": KEY_J, "heavy": KEY_K, "special": KEY_L, "dash": KEY_U}
	var p2 := {"left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN,
		"attack": KEY_COMMA, "heavy": KEY_PERIOD, "special": KEY_SLASH, "dash": KEY_M}
	for k in p1:
		_bind_key("p1_" + k, p1[k])
	for k in p2:
		_bind_key("p2_" + k, p2[k])
	# alternativa P2 no numpad
	_bind_key("p2_attack", KEY_KP_1)
	_bind_key("p2_heavy", KEY_KP_2)
	_bind_key("p2_special", KEY_KP_3)
	_bind_key("p2_dash", KEY_KP_0)
	# controle: P1 = device 0, P2 = device 1
	for d in 2:
		var pre := "p%d_" % (d + 1)
		_bind_axis(pre + "left", d, JOY_AXIS_LEFT_X, -1.0)
		_bind_axis(pre + "right", d, JOY_AXIS_LEFT_X, 1.0)
		_bind_axis(pre + "up", d, JOY_AXIS_LEFT_Y, -1.0)
		_bind_axis(pre + "down", d, JOY_AXIS_LEFT_Y, 1.0)
		_bind_pad(pre + "left", d, JOY_BUTTON_DPAD_LEFT)
		_bind_pad(pre + "right", d, JOY_BUTTON_DPAD_RIGHT)
		_bind_pad(pre + "up", d, JOY_BUTTON_A)
		_bind_pad(pre + "down", d, JOY_BUTTON_DPAD_DOWN)
		_bind_pad(pre + "attack", d, JOY_BUTTON_X)
		_bind_pad(pre + "heavy", d, JOY_BUTTON_Y)
		_bind_pad(pre + "special", d, JOY_BUTTON_B)
		_bind_pad(pre + "dash", d, JOY_BUTTON_RIGHT_SHOULDER)


func _ensure(action: String) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.5)


func _bind_key(action: String, keycode: int) -> void:
	_ensure(action)
	var e := InputEventKey.new()
	e.physical_keycode = keycode as Key
	InputMap.action_add_event(action, e)


func _bind_pad(action: String, device: int, button: int) -> void:
	_ensure(action)
	var e := InputEventJoypadButton.new()
	e.device = device
	e.button_index = button as JoyButton
	InputMap.action_add_event(action, e)


func _bind_axis(action: String, device: int, axis: int, value: float) -> void:
	_ensure(action)
	var e := InputEventJoypadMotion.new()
	e.device = device
	e.axis = axis as JoyAxis
	e.axis_value = value
	InputMap.action_add_event(action, e)
