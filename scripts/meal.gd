extends Node2D

func _ready() -> void:
	$Plate/Tongue.flavor_queue_changed.connect($FlavorSlots.update_labels)
	$Suspicion.suspicion_changed.connect($ParentHand.parent_hand_move_progress)

func _on_player_input_action_start(new_action: Variant) -> void:
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 1
		$Suspicion.licking = true

func _on_player_input_action_end(new_action: Variant) -> void:
	pass # Replace with function body.
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 0
		$Suspicion.licking = false
