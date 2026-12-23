extends StaticBody3D

@export var destination: Marker3D
@export var floor_title: String = "Floor 2"
@export var prompt_text: String = "Press [E] to go to Floor 2"
@export var required_key_id: String = ""
@export var slide_height: float = 0.0
@export var fade_out_duration: float = 0.9
@export var title_hold_duration: float = 1.2
@export var fade_in_duration: float = 1.0

@onready var door_model: Node3D = get_node_or_null("DoorModel")
@onready var door_sound: AudioStreamPlayer3D = get_node_or_null("DoorSound")
@onready var transition_sound: AudioStreamPlayer = get_node_or_null("TransitionSound")
@onready var arrival_sound: AudioStreamPlayer = get_node_or_null("ArrivalSound")
@onready var cutscene_layer: CanvasLayer = $CutsceneLayer
@onready var fade_rect: ColorRect =$CutsceneLayer/FadeRect
@onready var floor_label: Label = $CutsceneLayer/FloorLabel

var is_transitioning: bool = false
var show_locked_feedback: bool = false
var locked_feedback_id: int = 0
var original_door_position: Vector3

func _ready() -> void:
		cutscene_layer.layer = 10
		fade_rect.color = Color.BLACK
		fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fade_rect.modulate.a = 0.0
		fade_rect.visible = false
		
		floor_label.text = floor_title
		floor_label.modulate.a = 0.0
		floor_label.visible = false
		
		if door_model:
				original_door_position = door_model.position
func has_required_key(player: Node) -> bool:
		if required_key_id == "":
				return true
		return player.has_method("has_key") and player.has_key(required_key_id)
func get_prompt(player: Node) -> String:
		if is_transitioning:
				return ""
		if has_required_key(player):
				return prompt_text
		if show_locked_feedback:
				return "Locked! Find the key first"
		return "Locked - Need a key"
func interact(player: Node) -> void:
		if is_transitioning:
				return
		if not has_required_key(player):
				locked_feedback_id += 1
				var current_id: int = locked_feedback_id
				show_locked_feedback = true
				await get_tree().create_timer(1.5).timeout
				if locked_feedback_id == current_id:
						show_locked_feedback = false
				return
		if destination == null:
				push_warning("TeleportDoor: Assign a destination Marker3D in the Inspector")
				return
				
		play_teleport_cutscene(player)
func play_teleport_cutscene(player: Node) -> void:
		is_transitioning = true
		if "in_cutscene" in player:
				player.in_cutscene = true
				
		var head: Node3D = player.get_node_or_null("Head")
		var camera: Camera3D = player.get_node_or_null("Head/Camera3D")
		var original_fov: float = 75.0
		var original_cam_pos: Vector3 = Vector3.ZERO
		if camera:
				original_fov = camera.fov
				original_cam_pos = camera.position
		
		fade_rect.visible = true
		fade_rect.modulate.a = 0.0
		floor_label.text = floor_title
		floor_label.visible = true
		floor_label.modulate.a = 0.0
		
		if door_sound and door_sound.stream:
				door_sound.play()
		if transition_sound and transition_sound.stream:
				transition_sound.play()
		
		var out_tween := create_tween()
		out_tween.set_parallel(true)
		out_tween.set_trans(Tween.TRANS_SINE)
		out_tween.set_ease(Tween.EASE_IN)
		out_tween.tween_property(fade_rect, "modulate:a", 1.0, fade_out_duration)
		
		if camera:
				out_tween.tween_property(camera, "fov", max(original_fov - 18.0, 30.0), fade_out_duration)
				out_tween.tween_property(camera, "position", original_cam_pos + Vector3(0,0, -0.25), fade_out_duration)
				
		if  door_model and slide_height != 0.0:
				out_tween.tween_property(door_model, "position", original_door_position + Vector3(0, slide_height, 0), fade_out_duration)
		await out_tween.finished
		player.global_position = destination.global_position
		player.global_rotation.y = destination.global_rotation.y
		if "velocity" in player:
				player.velocity = 	Vector3.ZERO
		if head:
				head.rotation.x = 0.0
		if camera:
				camera.position = original_cam_pos
				camera.fov = min(original_fov + 8.0, 110.0)
		if door_model:
				door_model.position = original_door_position
				
		var title_in := create_tween()
		title_in.tween_property(floor_label, "modulate:a", 1.0, 0.45)
		await title_in.finished
		
		await get_tree().create_timer(title_hold_duration).timeout
		
		var title_out := create_tween()
		title_out.tween_property(floor_label, "modulate:a", 0.0, 0.45)
		await title_out.finished
		
		if arrival_sound and arrival_sound.stream:
				arrival_sound.play()
				
		var in_tween := create_tween()
		in_tween.set_parallel(true)
		in_tween.set_trans(Tween.TRANS_SINE)
		in_tween.set_ease(Tween.EASE_OUT)
		in_tween.tween_property(fade_rect, "modulate:a", 0.0, fade_in_duration)
		if camera:
				in_tween.tween_property(camera, "fov", original_fov, fade_in_duration)
		await in_tween.finished
		
		fade_rect.visible = false
		floor_label.visible = false
		if "in_cutscene" in player:
				player.in_cutscene = false
		is_transitioning = false
