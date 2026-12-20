class_name Diner

extends Node2D

@export var craving_flavor_arr: Array[Food.Flavor] = []
@export var numbers: GameNumbers
@export var diner_texture: Texture2D

enum State {EATING, NOTICING, TEMPTED, JOINED, BLAMED}

var cur_state: State
#var next_state: State
var normal_diner_color = Color.WHITE
var changed_diner_color = Color("#FFB0A6")
var plate_up = false
var ring_value = 0.0
var pointed_at = false

func plate_down() -> void:
	plate_up = false
	update_craving()

## Also set visibility
func update_craving() -> void:
	if ((plate_up == false) and (cur_state != State.JOINED) 
		and (cur_state != State.BLAMED)):
		$Craving.visible = true
	else:
		$Craving.visible = false

func set_state(state: State) -> void:
	self.visible = true
	$RaisedSpoon.visible = false
	$Picture.modulate = normal_diner_color
	$Ring.show_ring(0, Color("FFFFFF"))
	cur_state = state
	update_craving()
	
	match state:
		State.NOTICING:
			$Ring.show_ring (ring_value, Color("FFFFFF"))
		State.TEMPTED:
			$Ring.show_ring(ring_value, Color("#FFD700"))
			$Picture.modulate = changed_diner_color
		State.JOINED:
			$RaisedSpoon.visible = true
		State.BLAMED:
			self.visible = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Picture.texture = diner_texture
	set_state(State.EATING)
	
	#use FOOD_IMG_DICT
	if craving_flavor_arr.size() >= 1:
		$Craving/First.texture = Food.FOOD_IMG_DICT[craving_flavor_arr[0]]
	else:
		$Craving/First.texture = null
		
	if craving_flavor_arr.size() >= 2:
		$Craving/Second.texture = Food.FOOD_IMG_DICT[craving_flavor_arr[1]]
	else:
		$Craving/Second.texture = null

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ((cur_state == State.JOINED) or cur_state == State.BLAMED):
		return
		
	if pointed_at:
		ring_value += delta / numbers.ring_time
	else:
		ring_value -= numbers.ring_fade * delta
		
	ring_value = clamp(ring_value, 0, 1)
	
	if (ring_value == 1):
		cur_state = State.TEMPTED
	elif ((cur_state == State.TEMPTED) and (ring_value >= numbers.tempted_min)):
		cur_state = State.TEMPTED
	elif (ring_value > 0):
		cur_state = State.NOTICING
	else:
		cur_state = State.EATING
		
	set_state(cur_state)
