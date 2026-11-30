class_name HUD
extends CanvasLayer
## Barras de vida/especial, timer, placar de rounds e mensagens centrais.

const BAR_W := 180.0
const X1 := 16.0
const X2 := 284.0

var _hp1: ColorRect
var _hp2: ColorRect
var _mt1: ColorRect
var _mt2: ColorRect
var _timer: Label
var _wins: Label
var _msg: Label


func setup(name1: String, name2: String) -> void:
	layer = 10
	for x in [X1, X2]:
		_rect(Vector2(x - 1, 13), Vector2(BAR_W + 2, 12), Color.BLACK)
		_rect(Vector2(x, 14), Vector2(BAR_W, 10), Color("3a1a1a"))
		_rect(Vector2(x - 1, 26), Vector2(BAR_W + 2, 6), Color.BLACK)
		_rect(Vector2(x, 27), Vector2(BAR_W, 4), Color("2a2a3a"))
	_hp1 = _rect(Vector2(X1, 14), Vector2(BAR_W, 10), Color("e8c030"))
	_hp2 = _rect(Vector2(X2, 14), Vector2(BAR_W, 10), Color("e8c030"))
	_mt1 = _rect(Vector2(X1, 27), Vector2(0, 4), Color("30a0e8"))
	_mt2 = _rect(Vector2(X2, 27), Vector2(0, 4), Color("30a0e8"))
	_label(name1, Vector2(X1, 1), Vector2(BAR_W, 12), 8, HORIZONTAL_ALIGNMENT_LEFT)
	_label(name2, Vector2(X2, 1), Vector2(BAR_W, 12), 8, HORIZONTAL_ALIGNMENT_RIGHT)
	_timer = _label("60", Vector2(200, 4), Vector2(80, 24), 16, HORIZONTAL_ALIGNMENT_CENTER)
	_wins = _label("0 - 0", Vector2(200, 28), Vector2(80, 12), 8, HORIZONTAL_ALIGNMENT_CENTER)
	_msg = _label("", Vector2(0, 100), Vector2(Game.W, 50), 24, HORIZONTAL_ALIGNMENT_CENTER)


func refresh(f1: Fighter, f2: Fighter, t: float, w1: int, w2: int) -> void:
	_hp1.size.x = BAR_W * f1.hp / f1.max_hp
	_hp2.size.x = BAR_W * f2.hp / f2.max_hp
	_hp2.position.x = X2 + BAR_W - _hp2.size.x
	_mt1.size.x = BAR_W * f1.meter / Fighter.METER_MAX
	_mt2.size.x = BAR_W * f2.meter / Fighter.METER_MAX
	_mt2.position.x = X2 + BAR_W - _mt2.size.x
	_mt1.color = Color("ffffff") if f1.meter >= Fighter.METER_MAX else Color("30a0e8")
	_mt2.color = Color("ffffff") if f2.meter >= Fighter.METER_MAX else Color("30a0e8")
	_timer.text = str(maxi(0, ceili(t)))
	_wins.text = "%d - %d" % [w1, w2]


func show_msg(s: String, size: int = 24) -> void:
	_msg.add_theme_font_size_override("font_size", size)
	_msg.text = s


func hide_msg() -> void:
	_msg.text = ""


func _rect(pos: Vector2, sz: Vector2, col: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = sz
	r.color = col
	add_child(r)
	return r


func _label(s: String, pos: Vector2, sz: Vector2, font_size: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = s
	l.position = pos
	l.size = sz
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	add_child(l)
	return l
