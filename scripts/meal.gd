extends Node2D

var spoon_bite_food: Food
var spoon_diner: Diner

var plate_1_flavor = [Food.Flavor.SWEET, Food.Flavor.SALTY, Food.Flavor.SOUR]
var plate_2_flavor = [Food.Flavor.SWEET, Food.Flavor.SPICY, Food.Flavor.SOUR]
var plate_3_flavor = [Food.Flavor.SALTY, Food.Flavor.SPICY, Food.Flavor.SWEET]
var plates_flavors_arr = [plate_1_flavor, plate_2_flavor, plate_3_flavor]
var plates_flavors_arr_index = 0
var swapping_plate = false

func _ready() -> void:
	$Plate/Tongue.flavor_queue_changed.connect($FlavorSlots.update_labels)
	$Suspicion.suspicion_changed.connect($ParentHand.parent_hand_move_progress)
	$PlayerSpoon.bite_done.connect(_on_spoon_bite_done)
	$Suspicion.caught.connect(_action_locked)
	$Plate.lowered_plate.connect(_lower_plate)
	$Plate.fill(plate_1_flavor)
	$WaiterHand.plate_away.connect(_on_plate_away)
	$WaiterHand.swap_done.connect(_on_swap_done)
	plates_flavors_arr_index += 1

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
		if swapping_plate == true:
			return
		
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
			
		if swapping_plate:
			$PlayerSpoon.shake()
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
			
func _on_plate_away() -> void:			
		$Plate.fill(plates_flavors_arr[plates_flavors_arr_index])
		plates_flavors_arr_index += 1
		$Chalkboard/PlateNumber.text = "Plates Left: " + str(plates_flavors_arr.size() - plates_flavors_arr_index)

func _on_swap_done() -> void:
		swapping_plate = false
		
func _process(delta: float) -> void:
#	Check when swaping plates
	if ((not swapping_plate) and ($Plate.lift == 0 
		and $Plate.target == 0)
		and ($Plate/Foods.get_child_count() == 0) 
		and (plates_flavors_arr_index < plates_flavors_arr.size())):
			swapping_plate = true
			$WaiterHand.waiter_hand_clear_reset_plate($Plate)
	
