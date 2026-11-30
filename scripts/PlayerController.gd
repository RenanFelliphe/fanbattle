class_name PlayerController
extends Node
## No "PlayerInput" do Fighter.tscn. Le teclado/controle. prefix: "p1" ou "p2" (definido pelo Fight.gd).

var prefix := "p1"


func get_intent() -> Dictionary:
	return {
		"move": Input.get_axis(prefix + "_left", prefix + "_right"),
		"down": Input.is_action_pressed(prefix + "_down"),
		"jump": Input.is_action_just_pressed(prefix + "_up"),
		"dash": Input.is_action_just_pressed(prefix + "_dash"),
		"attack": Input.is_action_just_pressed(prefix + "_attack"),
		"heavy": Input.is_action_just_pressed(prefix + "_heavy"),
		"special": Input.is_action_just_pressed(prefix + "_special"),
	}
