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
@onready var transitional_sound: AudioStreamPlayer = get_node_or_null("TransitionSound")
@onready var arrival_sound: AudioStreamPlayer = get_node_or_null("ArrivalSound")
@onready var cutscene_layer: CanvasLayer = $CutsceneLayer
@onready var fade_rect: ColorRect =$CutsceneLayer/FadeRect
@onready var floor_label: Label = $CutsceneLayer/FlootrLabel

var is_transitioning: bool = false
var show_locked_feedback_id: int = 0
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
