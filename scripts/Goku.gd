extends Fighter
## GOKU. Mecanica toda vem do Fighter.gd; aqui ficam so os NUMEROS (balanceamento).
## Golpes: startup/active/recover em segundos; reach/height/y em px (y = deslocamento a partir do topo do corpo);
## kb = knockback; stun = tempo de hitstun; lunge = impulso para frente.


func _define() -> void:
	id = "goku"
	data = {
		"name": "GOKU", "color": Color("e8742a"),
		"hp": 100.0, "speed": 120.0, "jump": 400.0, "air_jumps": 1,
		"dash_speed": 300.0, "dash_time": 0.18, "sprite_scale": 1.0,
		"moves": {
		"attack": {"dmg": 6.0, "startup": 0.08, "active": 0.08, "recover": 0.14, "reach": 26.0, "height": 22.0, "y": 8.0, "kb_x": 90.0, "kb_y": 80.0, "stun": 0.28, "lunge": 60.0},
		"heavy": {"dmg": 12.0, "startup": 0.22, "active": 0.1, "recover": 0.3, "reach": 32.0, "height": 26.0, "y": 6.0, "kb_x": 180.0, "kb_y": 160.0, "stun": 0.45, "lunge": 90.0},
		"special": {"dmg": 26.0, "startup": 0.35, "active": 0.15, "recover": 0.45, "reach": 80.0, "height": 30.0, "y": 4.0, "kb_x": 280.0, "kb_y": 120.0, "stun": 0.6, "lunge": 0.0},
		},
	}
