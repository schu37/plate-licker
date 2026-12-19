extends Node2D

var waiter_hand_tween: Tween

signal plate_away
signal swap_done

func waiter_hand_clear_reset_plate(plate: Plate) -> void:
	waiter_hand_tween = create_tween()
	
	#hand in
	waiter_hand_tween.tween_property(self, "position:x", 820, 0.7)
	
	#swap plate away
	waiter_hand_tween.tween_property(self, "position:x", 1720, 0.35)
	waiter_hand_tween.parallel().tween_property(plate, "slide", 900, 0.35)
	waiter_hand_tween.tween_callback(plate_away.emit)
	
	#swap plate back
	waiter_hand_tween.tween_property(self, "position:x", 820, 0.35)
	waiter_hand_tween.parallel().tween_property(plate, "slide", 0, 0.35)

	#hand out
	waiter_hand_tween.tween_property(self, "position:x", 1300, 0.7)
	waiter_hand_tween.tween_callback(swap_done.emit)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
