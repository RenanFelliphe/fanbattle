extends Control
## Raiz da cena Title.tscn (Control). Imagem opcional: res://assets/ui/title.png (480x270)

const ITEMS := ["ARCADE  (VS CPU)", "VERSUS  (2 JOGADORES)", "SAIR"]

var sel := 0
var _bg: Texture2D = null
var _t := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists("res://assets/ui/title.png"):
		_bg = load("res://assets/ui/title.png")


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_down") or event.is_action_pressed("p1_down"):
		sel = (sel + 1) % ITEMS.size()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("p1_up"):
		sel = (sel - 1 + ITEMS.size()) % ITEMS.size()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("p1_attack"):
		_choose()


func _choose() -> void:
	match sel:
		0:
			Game.mode = "arcade"
			Game.go(Game.SCENE_SELECT)
		1:
			Game.mode = "versus"
			Game.go(Game.SCENE_SELECT)
		2:
			get_tree().quit()


func _draw() -> void:
	draw_rect(Rect2(0, 0, Game.W, Game.H), Color("12122a"))
	if _bg != null:
		draw_texture_rect(_bg, Rect2(0, 0, Game.W, Game.H), false)
	Game.text(self, "FANBOY BATTLE", Vector2(0, 80), 36, Color("ffd84a"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, "quem tem mais fanboys?", Vector2(0, 100), 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	for i in ITEMS.size():
		var s: String = ITEMS[i]
		var col := Color("ffd84a") if i == sel else Color("bbbbbb")
		if i == sel:
			s = "> " + s + " <"
		Game.text(self, s, Vector2(0, 150 + i * 22), 14, col, HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, "P1: WASD + J K L U     P2: SETAS + , . / M", Vector2(0, 246), 8, Color("999999"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, "J=ataque  K=forte  L=especial (barra azul cheia)  U=dash  W+S=atravessa plataforma", Vector2(0, 258), 8, Color("999999"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
