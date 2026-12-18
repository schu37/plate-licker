extends Node2D

var spoon_bite_food

func _ready() -> void:
	$Plate/Tongue.flavor_queue_changed.connect($FlavorSlots.update_labels)
	$Suspicion.suspicion_changed.connect($ParentHand.parent_hand_move_progress)
	$PlayerSpoon.bite_done.connect(_on_spoon_bite_done)
	$Suspicion.caught.connect(_action_locked)

func _action_locked() -> void:
	$PlayerInput.set_locked()
	$Plate/Tongue.empty_flavor_queue()
	await get_tree().create_timer(3, false).timeout
	$Suspicion.get_caught_reset_to_red_line()
	$PlayerInput.locked = false

func _on_spoon_bite_done(food: Food) -> void:
	if is_instance_valid(food):
		food.bitten()
		$Suspicion._well_behavor()
		$Plate/Tongue.drop_oldest_flavor()

func _on_player_input_action_start(new_action: Variant) -> void:
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 1
		$Suspicion.licking = true
	if new_action == PlayerInput.Action.SPOON:
		var cur_mouse_position
		cur_mouse_position = get_global_mouse_position()
		spoon_bite_food = null
		for food in $"Plate/Foods".get_children():
			if food.to_local(cur_mouse_position).length() <= 75:
				spoon_bite_food = food
				break
		
		if spoon_bite_food == null:
			print("spoon touch food: none")
			$PlayerSpoon.shake()
		else:
			print("spoon touch food: ", spoon_bite_food.name)
			if $Suspicion.cur_suspicion_val <= $Suspicion.suspicion_red_line:
				$PlayerSpoon.shake()
			else:
				$PlayerSpoon.start_bite(spoon_bite_food)

func _on_player_input_action_end(new_action: Variant) -> void:
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 0
		$Suspicion.licking = false
	if new_action == PlayerInput.Action.SPOON:
		$PlayerSpoon.stop_bite()
		spoon_bite_food = null
		
