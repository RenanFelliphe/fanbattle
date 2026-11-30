extends Fighter
## SAITAMA. Mecanica toda vem do Fighter.gd; aqui ficam so os NUMEROS (balanceamento).
## Golpes: startup/active/recover em segundos; reach/height/y em px (y = deslocamento a partir do topo do corpo);
## kb = knockback; stun = tempo de hitstun; lunge = impulso para frente.


func _init() -> void:
	id = "saitama"
	data = {
		"name": "SAITAMA", "color": Color("f0d030"),
		"hp": 90.0, "speed": 105.0, "jump": 400.0, "air_jumps": 1,
		"dash_speed": 300.0, "dash_time": 0.18, "sprite_scale": 1.0,
		"moves": {
		"attack": {"dmg": 5.0, "startup": 0.06, "active": 0.07, "recover": 0.1, "reach": 24.0, "height": 22.0, "y": 8.0, "kb_x": 80.0, "kb_y": 70.0, "stun": 0.25, "lunge": 50.0},
		"heavy": {"dmg": 10.0, "startup": 0.18, "active": 0.1, "recover": 0.28, "reach": 28.0, "height": 24.0, "y": 6.0, "kb_x": 180.0, "kb_y": 150.0, "stun": 0.42, "lunge": 80.0},
		"special": {"dmg": 40.0, "startup": 0.7, "active": 0.15, "recover": 0.6, "reach": 70.0, "height": 30.0, "y": 4.0, "kb_x": 360.0, "kb_y": 160.0, "stun": 0.8, "lunge": 0.0},
		},
	}
