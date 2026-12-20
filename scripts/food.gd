class_name Food

extends Node2D

enum Flavor {SWEET, SALTY, SOUR, SPICY}

const FOOD_COLOR_DICT = {Food.Flavor.SWEET: Color("#FF6B9E"),
						Food.Flavor.SALTY: Color("#4A90E2"),
						Food.Flavor.SOUR: Color("#B8E986"),
						Food.Flavor.SPICY: Color("#E63946")}

const FOOD_IMG_DICT = {Food.Flavor.SWEET: preload("res://art/food_cc4/food_waffle.png"),
						Food.Flavor.SALTY: preload("res://art/food_cc4/food_drumstick.png"),
						Food.Flavor.SOUR: preload("res://art/food_cc4/food_lemon.png"),
						Food.Flavor.SPICY: preload("res://art/food_cc4/food_pepper.png")}

@export var licked_flavor : Flavor
var worn_now = 0.0
var food_start_scale = Vector2(1, 1)
var food_end_scale = Vector2(0.3, 0.3)

signal food_licked(flavor)

func _ready() -> void:
	$FoodFlavorLabel.text = Food.Flavor.keys()[licked_flavor]
	$Sprite2D.texture = FOOD_IMG_DICT[licked_flavor]

func add_wear(worn_received) -> void:
	worn_now += worn_received
	worn_now = min(worn_now, 1)
	self.scale = lerp(food_start_scale, food_end_scale, worn_now)
	if worn_now >= 1:
		food_licked.emit(licked_flavor)
		self.queue_free()

func bitten() -> void:
	self.queue_free()
