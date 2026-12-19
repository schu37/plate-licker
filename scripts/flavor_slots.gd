extends Node2D

func update_labels(flavor_queue: Array[Food.Flavor]) -> void :
	if flavor_queue.size() >= 1:
		$OldPanel/OldLabel.text = Food.Flavor.keys()[flavor_queue[0]]
	else:
		$OldPanel/OldLabel.text = "-"
		
	if flavor_queue.size() >= 2:
		$NewPanel/NewLabel.text = Food.Flavor.keys()[flavor_queue[1]]
	else:
		$NewPanel/NewLabel.text = "-"
