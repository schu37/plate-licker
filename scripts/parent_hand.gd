extends Node2D

var parent_hand_position_start = Vector2(40, 330)
var parent_hand_position_end = Vector2(320, 330)

func parent_hand_move_progress(suspicion_val) -> void:
	self.position = lerp(parent_hand_position_start, 
		parent_hand_position_end, suspicion_val/100.0)
