extends Control
## Raiz da cena CharSelect.tscn (Control).
## Retrato opcional: res://assets/characters/<id>/portrait.png

var step := 0          # 0 = P1 escolhe, 1 = P2 escolhe (so no versus)
var i1 := 0
var i2 := 1
var portraits := {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for id in Game.ORDER:
		var p := "res://assets/characters/%s/portrait.png" % id
		if ResourceLoader.exists(p):
			portraits[id] = load(p)


func _input(event: InputEvent) -> void:
	var pre := "p1" if step == 0 else "p2"
	var d := 0
	if event.is_action_pressed("ui_left") or event.is_action_pressed(pre + "_left"):
		d = -1
	elif event.is_action_pressed("ui_right") or event.is_action_pressed(pre + "_right"):
		d = 1
	if d != 0:
		if step == 0:
			i1 = posmod(i1 + d, 4)
		else:
			i2 = posmod(i2 + d, 4)
		queue_redraw()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed(pre + "_attack"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		if step == 1:
			step = 0
			queue_redraw()
		else:
			Game.go(Game.SCENE_TITLE)


func _confirm() -> void:
	if Game.mode == "arcade":
		Game.start_arcade(Game.ORDER[i1])
	elif step == 0:
		step = 1
		queue_redraw()
	else:
		Game.start_versus(Game.ORDER[i1], Game.ORDER[i2])


func _draw() -> void:
	draw_rect(Rect2(0, 0, Game.W, Game.H), Color("14142b"))
	var title := "ESCOLHA SEU LUTADOR" if (step == 0 and Game.mode == "arcade") else ("JOGADOR 1: ESCOLHA" if step == 0 else "JOGADOR 2: ESCOLHA")
	Game.text(self, title, Vector2(0, 34), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, Game.W)

	var sw := 90.0
	var sh := 100.0
	var gap := 16.0
	var x0 := (float(Game.W) - (4.0 * sw + 3.0 * gap)) / 2.0
	for i in 4:
		var id: String = Game.ORDER[i]
		var c: Dictionary = Game.CHARS[id]
		var col: Color = c.color
		var r := Rect2(x0 + i * (sw + gap), 52, sw, sh)
		draw_rect(r, col.darkened(0.6))
		if portraits.has(id):
			draw_texture_rect(portraits[id], r.grow(-4), false)
		else:
			draw_rect(r.grow(-16), col)
		Game.text(self, c.name, Vector2(r.position.x, r.end.y - 5), 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, sw)
		if i == i1:
			draw_rect(r.grow(3), Color("ffd84a"), false, 2.0)
		if step == 1 and i == i2:
			draw_rect(r.grow(6), Color("ff4a4a"), false, 2.0)

	var cur := i1 if step == 0 else i2
	var cid: String = Game.ORDER[cur]
	var cd: Dictionary = Game.CHARS[cid]
	var arena_name: String = Game.ARENAS[cd.arena].name
	Game.text(self, cd.name, Vector2(0, 178), 16, cd.color, HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	var stats := "VIDA %d    VELOCIDADE %d    PULOS NO AR %d" % [int(cd.hp), int(cd.speed), int(cd.air_jumps)]
	Game.text(self, stats, Vector2(0, 196), 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, "Arena: " + arena_name, Vector2(0, 212), 10, Color("bbbbbb"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, cd.tag, Vector2(0, 230), 10, Color("ffd84a"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
	Game.text(self, "ESQ/DIR: mover    J / ENTER: confirmar    ESC: voltar", Vector2(0, 258), 8, Color("999999"), HORIZONTAL_ALIGNMENT_CENTER, Game.W)
