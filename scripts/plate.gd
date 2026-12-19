extends Node2D

const plate_rest = Vector2(640, 590)
const plate_raise= Vector2(640, 360	)
const plate_rest_scale= Vector2(0.70, 0.27)
const plate_raise_scale = Vector2(1, 1)
const plate_lift_time = 0.25
var lift = 0.0
var prev_lift = 0.0
var target = 0.0

signal lowered_plate()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	prev_lift = lift
	lift = move_toward(lift, target, 1/plate_lift_time * delta)
	if (prev_lift > 0) and (lift == 0): lowered_plate.emit()
	
	if (lift == 1) and (target == 1):
		$Tongue.visible = true
	else:
		$Tongue.visible = false
	if $Tongue.visible == false:
		$Tongue.position = Vector2.ZERO

	position = lerp(plate_rest, plate_raise, lift)
	scale = lerp(plate_rest_scale, plate_raise_scale, lift)
