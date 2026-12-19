extends Node2D

@export var numbers: GameNumbers

const SPOON_SPEED = 2000

var target: Food
var rest_position: Vector2
var progress = 0
var shake_tween: Tween
var pointed_diner: Diner

signal bite_done(food)

func start_point(diner) -> void:
	if shake_tween != null:
		shake_tween.kill()
	
	pointed_diner = diner

func start_bite(food) -> void:
	if shake_tween != null:
		shake_tween.kill()
	
	target = food
	progress = 0
	$ProgressBar.visible = true

func stop_bite() -> void:
	target = null
	progress = 0
	$ProgressBar.visible = false
	self.position = rest_position
	pointed_diner = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rest_position = self.position
	pass # Replace with function body.

func shake() -> void:
	shake_tween = create_tween()
	shake_tween.tween_property(self, "position:x", rest_position.x - 12, 0.05)
	shake_tween.tween_property(self, "position:x", rest_position.x + 12, 0.05)
	shake_tween.tween_property(self, "position:x", rest_position.x - 12, 0.05)
	shake_tween.tween_property(self, "position:x", rest_position.x, 0.05)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_instance_valid(target):
		self.global_position = self.global_position.move_toward(
			target.global_position, delta * SPOON_SPEED)
		progress += delta
		$ProgressBar.value = progress / numbers.bite_time * 100
		
	if progress >= numbers.bite_time:
		bite_done.emit(target)
		stop_bite()
	if pointed_diner != null:
		self.global_position =  self.global_position.move_toward(pointed_diner.global_position 
			+ Vector2(110, 40), delta * SPOON_SPEED)
