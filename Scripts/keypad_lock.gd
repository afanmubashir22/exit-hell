extends StaticBody3D

@export var target_door: Node3D

@onready var keypad_ui: CanvasLayer = $KeypadUI
@onready var status_light: OmniLight3D = get_node_or_null("StatusLight")

var is_unlocked: bool = false
var active_player: Node3D = null

func _ready() -> void:
		keypad_ui.unlocked.connect(_on_keypad_unlocked)
		keypad_ui.closed.connect(_on_keypad_closed)
		
func get_prompt(_player = null) -> String:
		if is_unlocked:
				return "Unlocked"
		return "Press [E] to use keypad"
func interact(player) -> void:
		if is_unlocked:
				return
		active_player = player
		if "can_move" in active_player:
				active_player.can_move = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		keypad_ui.open_keypad()
		
func _on_keypad_closed() -> void:
		_restore_player()
		
func _on_keypad_unlocked() -> void:
		is_unlocked = true
		_restore_player()
		if status_light:
				status_light.light_color = Color("#00ff66")
		if target_door and target_door.has_method("open_door"):
				target_door.open_door()
				
func _restore_player() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if active_player and "can_move" in active_player:
				active_player.can_move = true
		active_player = null
