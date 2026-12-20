extends Node2D

@export var numbers: GameNumbers

const POSITION_LIMIT = 280

var previous_position: Vector2
var was_visible: bool
var food_was_touched: bool
var flavor_queue: Array[Food.Flavor]

signal flavor_queue_changed(cur_flavor_queue)

# Store flavor
func _add_flavor(new_flavor) -> void:
	flavor_queue.push_back(new_flavor)
	if flavor_queue.size() > 2: flavor_queue.pop_front()
	flavor_queue_changed.emit(flavor_queue)

func empty_flavor_queue() -> void:
	flavor_queue.clear()
	flavor_queue_changed.emit(flavor_queue)
	
func drop_oldest_flavor() -> void:
	flavor_queue.pop_front()
	flavor_queue_changed.emit(flavor_queue)
	
func connect_foods() -> void:
	for food in $"../Foods".get_children():
		food.food_licked.connect(_add_flavor)

func _ready() -> void:
	connect_foods()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if !self.visible : 
		was_visible = false
		return
	

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		self.position = self.get_parent().get_local_mouse_position()
	else:
		self.position += Input.get_vector("move_left","move_right",
			"move_up","move_down") * numbers.lick_speed * delta
	
	self.position = self.position.limit_length(POSITION_LIMIT)
	
	if !was_visible :
		previous_position = position
		was_visible = true

	var food_near_point
	var cur_distance = self.position.distance_to(previous_position)
	cur_distance = min(cur_distance, numbers.lick_speed * delta)
	
#	move tongue instead of stay to remove food
	for food in $"../Foods".get_children():
		food_near_point = Geometry2D.get_closest_point_to_segment(food.position, 
			self.previous_position, position)
		food_was_touched = (food.position.distance_to(food_near_point) 
			<= 90)
		
		if food_was_touched :
			food.add_wear(cur_distance/(numbers.lick_speed * numbers.lick_time))
			if ((cur_distance > 0) and (!$LickSound.playing)):
				$LickSound.pitch_scale = randf_range(0.9, 1.1)
				$LickSound.play()
		
	previous_position = position
