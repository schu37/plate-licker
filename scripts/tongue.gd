extends Node2D

const SPEED = 600
const POSITION_LIMIT = 280

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if self.visible == true:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			self.position = self.get_parent().get_local_mouse_position()
		elif Input.is_key_pressed(KEY_Z):
			self.position += Input.get_vector("move_left","move_right",
				"move_up","move_down") * SPEED * delta
		
		self.position = self.position.limit_length(POSITION_LIMIT)
