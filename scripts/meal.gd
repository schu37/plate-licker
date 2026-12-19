extends Node2D

var spoon_bite_food: Food
var spoon_diner: Diner

func _ready() -> void:
	$Plate/Tongue.flavor_queue_changed.connect($FlavorSlots.update_labels)
	$Suspicion.suspicion_changed.connect($ParentHand.parent_hand_move_progress)
	$PlayerSpoon.bite_done.connect(_on_spoon_bite_done)
	$Suspicion.caught.connect(_action_locked)
	$Plate.lowered_plate.connect(_lower_plate)

func _lower_plate() -> void:
	$Diner.plate_down()
	if !($Diner.cur_state == Diner.State.TEMPTED):
		return
		
	if !($Plate/Tongue.flavor_queue.size() == 2):
		return
		
	var temp_arr_1 = $Plate/Tongue.flavor_queue.duplicate()
	var temp_arr_2 = $Diner.craving_flavor_arr.duplicate()
	temp_arr_1.sort()
	temp_arr_2.sort()
	if temp_arr_1 != temp_arr_2:
		return
	
	else:
		$Diner.set_state(Diner.State.JOINED)
		$Plate/Tongue.empty_flavor_queue()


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
	
	if ($Diner.cur_state != Diner.State.JOINED) and ($Diner.cur_state != Diner.State.BLAMED):
		$Diner.ring_value -= 0.25

func _on_player_input_action_start(new_action: Variant) -> void:
	if new_action == PlayerInput.Action.LICK:
		$Plate.target = 1
		$Suspicion.licking = true
		$Diner.plate_up = true
		$Diner.update_craving()
		
	if new_action == PlayerInput.Action.SPOON:
		var cur_mouse_position
		cur_mouse_position = get_global_mouse_position()
		if (Rect2(-120, -90, 240, 280).has_point($Diner.to_local(cur_mouse_position)) 
			and ($Diner.cur_state != Diner.State.JOINED) and ($Diner.cur_state != Diner.State.BLAMED)):
			spoon_diner = $Diner
			spoon_diner.pointed_at = true
			$Suspicion.pointing = spoon_diner.pointed_at
			$PlayerSpoon.start_point(spoon_diner)
			return
			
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
		if spoon_diner != null:
			spoon_diner.pointed_at = false
			$Suspicion.pointing = spoon_diner.pointed_at
			spoon_diner = null
		
