extends StaticBody3D

@export var required_key_id: String = "door_key_1"
@export var slide_height: float = 3.5
@export var slide_duration: float = 2.0

@onready var open_sound: AudioStreamPlayer3D = get_node_or_null("OpenSound")
@onready var locked_sound: AudioStreamPlayer3D = get_node_or_null("LockedSound")

var is_open: bool = false
var is_moving: bool = false
var show_locked_feedback: bool = false
var closed_position: Vector3
var locked_feedback_id: int = 0

func _ready() -> void:
		closed_position = position
		
func has_required_key(player: Node) -> bool:
		if required_key_id == "":
				return true
		return player.has_method("has_key") and player.has_key(required_key_id)

func get_prompt(player: Node) -> String:
		if is_open or is_moving:
				return ""
		if has_required_key(player):
				return "Press [E] to open door"
		if show_locked_feedback:
				return "Locked! Find the key first"
		return "Locked - Need a key"
func interact(player: Node) -> void:
		if is_open or is_moving:
				return
		if has_required_key(player):
				open_door()
		else:
				if locked_sound and locked_sound.stream:
						locked_sound.play()
				locked_feedback_id += 1
				var current_id: int = locked_feedback_id
				show_locked_feedback = true
				await get_tree().create_timer(1.5).timeout
				if locked_feedback_id == current_id:
						show_locked_feedback = false
func open_door() -> void:
		is_moving = true
		is_open = true
		show_locked_feedback = false
		
		if open_sound and open_sound.stream:
				open_sound.play()
		
		var target_position: Vector3 = closed_position + Vector3(0, slide_height, 0)
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(self, "position", target_position, slide_duration)
		await tween.finished
		is_moving = false
		
		
		
		
		
