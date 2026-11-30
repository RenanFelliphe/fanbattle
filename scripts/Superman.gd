extends Fighter
## SUPERMAN. Mecanica toda vem do Fighter.gd; aqui ficam so os NUMEROS (balanceamento).
## Golpes: startup/active/recover em segundos; reach/height/y em px (y = deslocamento a partir do topo do corpo);
## kb = knockback; stun = tempo de hitstun; lunge = impulso para frente.


func _define() -> void:
	id = "superman"
	data = {
		"name": "SUPERMAN", "color": Color("2a5ee8"),
		"hp": 100.0, "speed": 115.0, "jump": 395.0, "air_jumps": 1,
		"dash_speed": 320.0, "dash_time": 0.18, "sprite_scale": 1.0,
		"moves": {
		"attack": {"dmg": 5.0, "startup": 0.07, "active": 0.08, "recover": 0.13, "reach": 26.0, "height": 22.0, "y": 8.0, "kb_x": 90.0, "kb_y": 80.0, "stun": 0.28, "lunge": 70.0},
		"heavy": {"dmg": 11.0, "startup": 0.2, "active": 0.1, "recover": 0.3, "reach": 34.0, "height": 26.0, "y": 6.0, "kb_x": 190.0, "kb_y": 150.0, "stun": 0.45, "lunge": 100.0},
		"special": {"dmg": 24.0, "startup": 0.3, "active": 0.18, "recover": 0.45, "reach": 70.0, "height": 26.0, "y": 8.0, "kb_x": 260.0, "kb_y": 110.0, "stun": 0.6, "lunge": 120.0},
		},
	}
