extends Node2D

func update_labels(flavor_queue: Array[Food.Flavor]) -> void :
	
#	use FOOD_IMG_DICT
	if flavor_queue.size() >= 1:
		$OldPanel/OldLabel.texture = Food.FOOD_IMG_DICT[flavor_queue[0]]
	else:
		$OldPanel/OldLabel.texture = null
		
	if flavor_queue.size() >= 2:
		$NewPanel/NewLabel.texture = Food.FOOD_IMG_DICT[flavor_queue[1]]
	else:
		$NewPanel/NewLabel.texture = null
