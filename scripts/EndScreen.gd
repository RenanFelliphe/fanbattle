extends Control
## Raiz da cena EndScreen.tscn (Control).


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("p1_attack") or event.is_action_pressed("ui_cancel"):
		Game.go(Game.SCENE_TITLE)


func _draw() -> void:
	draw_rect(Rect2(0, 0, Game.W, Game.H), Color("12122a"))
	var res: Dictionary = Game.result
	var wid: String = res.get("winner", Game.p1_id)
	var wd: Dictionary = Game.CHARS[wid]
	var win: bool = res.get("win", false)
	var mode: String = res.get("mode", "arcade")

	var head := ""
	var l1 := ""
	var l2 := ""
	if mode == "arcade":
		if win:
			head = "VOCE VENCEU!"
			l1 = "%s E O PERSONAGEM COM MAIS FANBOYS!" % wd.name
			l2 = wd.tag
		else:
			head = "GAME OVER"
			l1 = "%s TEM MAIS FANBOYS QUE VOCE..." % wd.name
			l2 = wd.tag
	else:
		head = "%s VENCEU!" % wd.name
		l1 = "A torcida dele esta em festa."
		l2 = wd.tag

	var col: Color = wd.color
	Game.text(self, head, Vector2(0, 100), 28, Color("ffd84a") if win else Color("ff6a6a"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, l1, Vector2(0, 140), 12, col, HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, l2, Vector2(0, 162), 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, "ENTER / J: voltar ao menu", Vector2(0, 240), 10, Color("999999"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
