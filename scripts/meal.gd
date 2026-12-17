extends Node2D

func _on_player_input_action_start(new_action: Variant) -> void:
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 1


func _on_player_input_action_end(new_action: Variant) -> void:
	pass # Replace with function body.
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 0
