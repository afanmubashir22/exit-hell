extends Node3D

@export var slide_height: float = 3.5
@export var slide_duration: float = 12.0

@onready var door_model: Node3D = $DoorModel
@onready var open_sound: AudioStreamPlayer3D = get_node_or_null("OpenSound")

var is_open: bool = false

func get_prompt(_player = null) -> String:
		if is_open:
				return ""
		return "Locked - Use Keypad"
		
func open_door() -> void:
		if is_open:
				return
		is_open = true
		
		if open_sound:
				open_sound.play()
				
		var tween = create_tween()
		var target_pos = door_model.position + Vector3(0, slide_height, 0)
		tween.tween_property(door_model, "position", target_pos, slide_duration)\
				.set_trans(Tween.TRANS_SINE)\
				.set_ease(Tween.EASE_IN_OUT)
