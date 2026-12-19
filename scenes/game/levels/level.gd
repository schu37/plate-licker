extends Node

@warning_ignore("unused_signal")
signal level_lost
@warning_ignore("unused_signal")
signal level_won(level_path : String)
@warning_ignore("unused_signal")
signal level_changed(level_path : String)

## Optional path to the next level if using an open world level system.
@export_file("*.tscn") var next_level_path : String

var level_state : LevelState

#func open_tutorials() -> void:
	#%TutorialManager.open_tutorials()
	#level_state.tutorial_read = true
	#GlobalState.save()
	
func _on_meal_won() -> void:
	emit_signal("level_won", next_level_path)
	
func _on_meal_lost() -> void:
	emit_signal("level_lost")
	

func _ready() -> void:
	level_state = GameState.get_level_state(scene_file_path)
	if has_node("Meal"):
		$Meal.meal_won.connect(_on_meal_won)
		$Meal.meal_lost.connect(_on_meal_lost)
	#if not level_state.tutorial_read:
		#open_tutorials()
#
#func _on_tutorial_button_pressed() -> void:
	#open_tutorials()
