class_name Diner

extends Node2D

enum State {EATING, NOTICING, TEMPTING, JOINED, BLAMED}

var cur_state: State
var next_state: State
var normai_diner_head_color = Color("#ae6574")

func set_state(state: State) -> void:
	self.visible = true
	$Craving.visible = true
	$RaisedSpoon.visible = false
	$Head.color = normai_diner_head_color
	$Ring.show_ring(0, Color("FFFFFF"))
	cur_state = state
	
	match state:
		State.NOTICING:
			$Ring.show_ring (0.5, Color("FFFFFF"))
		State.TEMPTING:
			$Ring.show_ring(1, Color("#FFD700"))
			$Head.color = Color("#FE0700")
		State.JOINED:
			$RaisedSpoon.visible = true
			$Craving.visible = false
		State.BLAMED:
			self.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if ((event is InputEventKey) and (event.is_pressed()) and (not event.is_echo()) 
		and (event.keycode == KEY_T)) :
		next_state = (cur_state + 1) % State.size()
		set_state(next_state)
		print("cur_state: ", cur_state)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_state(State.EATING)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
