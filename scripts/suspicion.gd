extends Node

@export var numbers: GameNumbers

const SUSPICION_MIN = 0
const SUSPICION_MAX = 100

var cur_suspicion_val = 0
var licking: bool
var suspicion_red_line = 0
var pointing: bool
var speed = 1.0

signal suspicion_changed(new_suspicion)
signal caught()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
## Reset suspicion when get caught
func get_caught_reset_to_red_line () -> void:
	cur_suspicion_val = suspicion_red_line
	suspicion_changed.emit(cur_suspicion_val)
	
func _well_behavor() -> void:
	cur_suspicion_val = max((cur_suspicion_val - numbers.bite_suspicion), 
		suspicion_red_line)
	suspicion_changed.emit(cur_suspicion_val)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if licking:
		cur_suspicion_val += numbers.suspicion_lick_rate * speed * delta 
	
	if pointing:
		cur_suspicion_val += numbers.suspicion_point_rate * speed * delta

	if pointing or licking:
		cur_suspicion_val =clampf(cur_suspicion_val, 0, 100)
		suspicion_changed.emit(cur_suspicion_val)
		if cur_suspicion_val >= 100:
			caught.emit()
