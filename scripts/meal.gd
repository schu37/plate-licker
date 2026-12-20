extends Node2D

@export var spoons_needed: int = 2
@export var endless_plate: bool = true
@export var tries = 0
@export var plate_1_flavor: Array[Food.Flavor] = [Food.Flavor.SWEET, Food.Flavor.SALTY, Food.Flavor.SOUR]
@export var plate_2_flavor: Array[Food.Flavor] = [Food.Flavor.SWEET, Food.Flavor.SALTY, Food.Flavor.SOUR]
@export var plate_3_flavor: Array[Food.Flavor] = [Food.Flavor.SALTY, Food.Flavor.SOUR, Food.Flavor.SWEET]
@export var has_night = false
@export var show_prompts: bool = false

var spoon_bite_food: Food
var spoon_diner: Diner
var plates_flavors_arr = []
var plates_flavors_arr_index = 0
var swapping_plate = false
var meal_over = false
var cur_num_diner_joined = 0
var is_night:bool

# default unlimited tries
var num_spoon_up_total: int = 0
var if_tries_limited: bool = false

signal meal_won
signal meal_lost

func _ready() -> void:
	plates_flavors_arr = [plate_1_flavor, plate_2_flavor, plate_3_flavor]
	$Plate/Tongue.flavor_queue_changed.connect($FlavorSlots.update_labels)
	$Suspicion.suspicion_changed.connect($ParentHand.parent_hand_move_progress)
	$PlayerSpoon.bite_done.connect(_on_spoon_bite_done)
	$Suspicion.caught.connect(_action_locked)
	$Plate.lowered_plate.connect(_lower_plate)
	$Plate.fill(plate_1_flavor)
	$WaiterHand.plate_away.connect(_on_plate_away)
	$WaiterHand.swap_done.connect(_on_swap_done)
	plates_flavors_arr_index += 1
	if endless_plate: $Chalkboard/PlateNumber.visible = false
	if $Suspicion.suspicion_red_line == 0: $Redline.visible = false
	if_tries_limited = (tries > 0)
	
	# Unlimited tries
	if if_tries_limited: 
		$Chalkboard/TriesNumber.visible = true
		$Chalkboard/TriesNumber.text = "Tries: " + str(tries)
	else:
		$Chalkboard/TriesNumber.visible = false
		
	$FinishButton.visible = false
	
	check_meal_end()
	
func _is_any_diner_tempted() -> bool:
	for diner: Diner in $Diners.get_children():
		if diner.cur_state == Diner.State.TEMPTED: return true
	
	return false

func _update_prompt() -> void:
	if ((not show_prompts) or meal_over or $PlayerInput.locked or cur_num_diner_joined > 0):
		$Prompt.visible = false
		return
	
	$Prompt.visible = true
	if ($Suspicion.cur_suspicion_val > 60 and $Plate.target == 0):
		$Prompt.text = "Hold right mouse on a food for a polite bite to ease the parent's hand"
		return
		
	if ($Suspicion.cur_suspicion_val > 60):
		$Prompt.text = "Parent is looking! Let go or risk it"
		return
	
	if (not _is_any_diner_tempted()):
		$Prompt.text = "Hold right mouse on a diner to fill the ring to recruit"
		return
	
	if ($Plate.target == 1 and $Plate/Tongue.flavor_queue.size() == 2):
		$Prompt.text = "Let go to show your tongue to diners"
		return
		
	$Prompt.text = "Remember two foods of a diner, then hold left mouse and lick them"
	return

func end_meal(won: bool) -> void:
	if meal_over:
		return
	else:
		meal_over = true
		$PlayerInput.set_locked()
		$FinishButton.visible = false
		if won:
			$WinSound.play(0.2)
			emit_signal("meal_won")
		else:
			$LoseSound.play()
			emit_signal("meal_lost")
			
		print("GAME RESULT: " + str(won))

func _lower_plate() -> void:
	for diner in $Diners.get_children():
		diner.plate_down()
		
	for diner in $Diners.get_children():
		if !(diner.cur_state == Diner.State.TEMPTED):
			continue
			
		if !($Plate/Tongue.flavor_queue.size() == 2):
			continue
			
		var temp_arr_1 = $Plate/Tongue.flavor_queue.duplicate()
		var temp_arr_2 = diner.craving_flavor_arr.duplicate()
		temp_arr_1.sort()
		temp_arr_2.sort()
		if temp_arr_1 != temp_arr_2:
			continue
		else:
#			for the 1st match, joined, break loop.
			diner.set_state(Diner.State.JOINED)
			$JoinSound.play(0.2)
			$Plate/Tongue.empty_flavor_queue()
			break
			
	check_meal_end()

func _action_locked() -> void:
	$CaughtSound.play(0.3)
	
	if if_tries_limited:
		if tries > 0: tries -= 1
	
		$Chalkboard/TriesNumber.visible = true
		$Chalkboard/TriesNumber.text = "Tries: " + str(tries)
	
		for diner in $Diners.get_children():
			if (diner.cur_state != Diner.State.JOINED):
				diner.ring_value -= 0.2
			
	#	Lower the ring by 0.2 for every diner who hasn't joined.
		$Suspicion.suspicion_red_line += 20
	
#		Raise suspicion_red_line by 20, up to 50.
		$Suspicion.suspicion_red_line = min($Suspicion.suspicion_red_line, 50)
		$Redline.visible = true
		$Redline.position.x = 40 + 2.8 * $Suspicion.suspicion_red_line
	
	$PlayerInput.set_locked()
	$Plate/Tongue.empty_flavor_queue()
	await get_tree().create_timer(3, false).timeout
	 
	if tries == 0 and if_tries_limited:
		end_meal(cur_num_diner_joined >= spoons_needed)
	if meal_over: return
	
	$Suspicion.get_caught_reset_to_red_line()
	$PlayerInput.locked = false

func _on_spoon_bite_done(food: Food) -> void:
	if is_instance_valid(food):
		food.bitten()
		$Suspicion._well_behavor()
		$Plate/Tongue.drop_oldest_flavor()
		
	for diner in $Diners.get_children():
		if (diner.cur_state != Diner.State.JOINED) and (diner.cur_state != Diner.State.BLAMED):
			diner.ring_value -= 0.25

	check_meal_end()

func _on_player_input_action_start(new_action: Variant) -> void:
	if new_action == PlayerInput.Action.LICK:
		if swapping_plate == true:
			return
		
		$Plate.target = 1
		$Suspicion.licking = true
		for diner in $Diners.get_children():
			diner.plate_up = true
			diner.update_craving()
		
	if new_action == PlayerInput.Action.SPOON:
		var cur_mouse_position
		cur_mouse_position = get_global_mouse_position()
		for diner in $Diners.get_children():
			if (Rect2(-120, -90, 240, 280).has_point(diner.to_local(cur_mouse_position)) 
				and (diner.cur_state != Diner.State.JOINED) 
				and (diner.cur_state != Diner.State.BLAMED)):
				spoon_diner = diner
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
	if plates_flavors_arr_index == 1:
		#	Night setting
		if has_night: 
			is_night = true
			set_suspicion_speed()
			$NightLayer.visible = true
			$Sky/Sun.visible = false
			$Sky/Moon.visible = true
		
	$Plate.fill(plates_flavors_arr[plates_flavors_arr_index])
	plates_flavors_arr_index += 1
	$Chalkboard/PlateNumber.text = ("Plates Left: " 
		+ str(plates_flavors_arr.size() - plates_flavors_arr_index))
	if endless_plate:
		if (plates_flavors_arr.size() - plates_flavors_arr_index) == 0:
			plates_flavors_arr_index = 0
			
func check_meal_end() -> void:
	
	cur_num_diner_joined = 0
	var cur_num_food_left = count_food_left()
	
#	Winning Case
	for diner:Diner in $Diners.get_children():
		if diner.cur_state == Diner.State.JOINED:
			cur_num_diner_joined += 1
	
	set_suspicion_speed()
	
	$Chalkboard/SpoonNumber.text = ("Spoon Raised: " + str(cur_num_diner_joined) 
			+ " / " + str(spoons_needed))
		
	if cur_num_diner_joined == $Diners.get_children().size():
		end_meal(true)
		return
		
	if cur_num_diner_joined >= spoons_needed:
		$FinishButton.visible = true
		
	if endless_plate == true:
		return
	
	if cur_num_food_left == 0:
		end_meal(cur_num_diner_joined >= spoons_needed)
		return
	
	if ((cur_num_diner_joined < spoons_needed) 
		and ((cur_num_food_left + $Plate/Tongue.flavor_queue.size()) 
		< 2 * (spoons_needed - cur_num_diner_joined))):
			end_meal(false)

func count_food_left() -> int:
	var cur_food_left_total = 0
	
	for food:Food in $Plate/Foods.get_children():
		if !food.is_queued_for_deletion():
			cur_food_left_total += 1
	
	for i in range(plates_flavors_arr_index, plates_flavors_arr.size()):
		cur_food_left_total+= plates_flavors_arr[i].size()
	
	return cur_food_left_total

func set_suspicion_speed() -> void:
	var val_if_night_speed_up = 1
	if is_night: 
		val_if_night_speed_up = 1.25
		$Sky.color = Color("00008b")
	$Suspicion.speed = max(1 - 0.15 * cur_num_diner_joined, 0.4) * val_if_night_speed_up
	
func _on_swap_done() -> void:
	swapping_plate = false

func _on_finish_button_pressed() -> void:
	end_meal(true)

func _process(delta: float) -> void:
	_update_prompt()
#	Check when swaping plates
	if ((not swapping_plate) and ($Plate.lift == 0 
		and $Plate.target == 0)
		and ($Plate/Foods.get_child_count() == 0) 
		and (plates_flavors_arr_index < plates_flavors_arr.size())):
			swapping_plate = true
			$WaiterHand.waiter_hand_clear_reset_plate($Plate)
	
