extends Node

@export var numbers: GameNumbers

const SUSPICION_MIN = 0
const SUSPICION_MAX = 100

var cur_suspicion_val = 0
var licking: bool
var suspicion_red_line = 0

signal suspicion_changed(new_suspicion)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
func _well_behavor() -> void:
	cur_suspicion_val = max((cur_suspicion_val - numbers.bite_suspicion), 
		suspicion_red_line)
	suspicion_changed.emit(cur_suspicion_val)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if licking:
		cur_suspicion_val += numbers.suspicion_lick_rate * delta
		cur_suspicion_val =clampf(cur_suspicion_val, 0, 100)
		suspicion_changed.emit(cur_suspicion_val)
