class_name Arena
extends Node2D
## Raiz de cada arena (Budokai.tscn, Fortaleza.tscn, Gaia.tscn, Supermercado.tscn).
## Todo o resto (fundo, chao, paredes, plataformas) voce monta no editor.
## So precisa de dois Marker2D: Spawn1 e Spawn2 (pontos onde os lutadores comecam, nos pes).

@onready var spawn1: Marker2D = $Spawn1
@onready var spawn2: Marker2D = $Spawn2


func get_floor_y() -> float:
	return spawn1.global_position.y
