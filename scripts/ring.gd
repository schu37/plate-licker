extends Node2D

# from 0 to 1
var cur_value = 0
var ring_color: Color

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func show_ring(new_value, new_color) -> void:
	cur_value = new_value
	ring_color = new_color
	queue_redraw()

func _draw() -> void:
	if cur_value == 0:
		pass
	else: 
		draw_arc(Vector2.ZERO, 95, -PI / 2, -PI / 2 + TAU * cur_value, 32, 
			ring_color, 8)
