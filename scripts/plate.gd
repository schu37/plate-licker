class_name Plate

extends Node2D

const plate_rest = Vector2(640, 590)
const plate_raise= Vector2(640, 360	)
const plate_rest_scale= Vector2(0.70, 0.27)
const plate_raise_scale = Vector2(1, 1)
const plate_lift_time = 0.25
const FOOD_SCENE = preload("res://scenes/food.tscn")
const FOOD_LOC_IN_PLATE_ARR = [Vector2(0, -170), Vector2(-147, 85), Vector2(147, 85)]
const FOOD_LOC_IN_PLATE_ARR_2 = [Vector2(-120, -120), Vector2(120, -120), 
	Vector2(-120, 120), Vector2(120, 120)]

var lift = 0.0
var prev_lift = 0.0
var target = 0.0
var slide = 0.0

signal lowered_plate()

func fill(plate_flavors) -> void:
	var level_food_plate_list = FOOD_LOC_IN_PLATE_ARR
	if plate_flavors.size() == 4:
		level_food_plate_list = FOOD_LOC_IN_PLATE_ARR_2
		
	for i in plate_flavors.size():
		var cur_food: Food = FOOD_SCENE.instantiate()
		cur_food.licked_flavor = plate_flavors[i]
		cur_food.position = level_food_plate_list[i]
		$Foods.add_child(cur_food)
		
	$Tongue.connect_foods()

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
	position.x += slide
	scale = lerp(plate_rest_scale, plate_raise_scale, lift)
