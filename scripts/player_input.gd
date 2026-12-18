class_name PlayerInput

extends Node
enum Action {NONE, LICK, SPOON}
signal action_start(new_action)
signal action_end(new_action)
var current_action = Action.NONE
var locked = false

func set_locked() -> void:
	locked = true
	if current_action != Action.NONE :
		action_end.emit(current_action)
		current_action = Action.NONE
		print("set_locked")
	
func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
		
	if current_action != Action.NONE:
		return
		
	if event.is_action_pressed("lick"):
		current_action = Action.LICK
		action_start.emit(current_action)
		print("current_action: lick")
	elif event.is_action_pressed("spoon"):
		current_action = Action.SPOON
		action_start.emit(current_action)
		print("current_action: spoon")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if current_action != Action.NONE:
			action_end.emit(current_action)
			current_action = Action.NONE
			print("ended: lost focus")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if current_action == Action.LICK and not Input.is_action_pressed("lick"):
		action_end.emit(current_action)
		current_action = Action.NONE
		print("lick ended")
	if current_action == Action.SPOON and not Input.is_action_pressed("spoon"):
		action_end.emit(current_action)
		current_action = Action.NONE
		print("spoon ended")
