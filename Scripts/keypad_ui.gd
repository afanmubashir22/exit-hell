extends CanvasLayer

signal unlocked
signal closed

@export var correct_code: String = "1891"

@onready var panel: Control = $Panel
@onready var display: Label = $Panel/VBoxContainer/DisplayScreen
@onready var grid: GridContainer = $Panel/VBoxContainer/GridContainer
@onready var unlock_beep: AudioStreamPlayer = get_node_or_null("UnlockBeep")

var current_input: String = ""
var is_busy: bool = false
var default_panel_pos: Vector2

func _ready() -> void:
		visible = false
		default_panel_pos = panel.position
		
		for btn in grid.get_children():
				if btn is Button:
						btn.pressed.connect(_on_button_pressed.bind(btn.text))
						
func open_keypad() -> void:
		current_input = ""
		is_busy = false
		_update_display()
		visible = true
		
func close_keypad() -> void:
		visible = false
		closed.emit()
		
func _unhandled_input(event: InputEvent) -> void:
		if not visible or is_busy:
				return
		if event.is_action_pressed("ui_cancel"):
				close_keypad()
				
func _on_button_pressed(key: String) -> void:
		if is_busy:
				return
		if key == "CLR":
				current_input = ""
				_update_display()
		elif key == "ENT":
				_check_code()
		elif current_input.length() < 4:
				current_input +=  key
				_update_display()
				
func _update_display() -> void:
		display.add_theme_color_override("font_color", Color("4dff88"))
		display.text = current_input.rpad(4, "-")
		
func _check_code() -> void:
		is_busy = true
		if current_input == correct_code:
				display.text = "OPEN"
				display.add_theme_color_override("font_color", Color("#00ff66"))
				if unlock_beep:
						unlock_beep.play()
				await get_tree().create_timer(0.8).timeout
				visible = false
				unlocked.emit()
		else:
				display.text  = "ERR"
				display.add_theme_color_override("font_color", Color("#ff3b3b"))
				_shake_panel()
				await get_tree().create_timer(0.7).timeout
				current_input = ""
				_update_display()
				is_busy = false
		
func _shake_panel() -> void:
		var tween = create_tween()
		for i in range(4):
				var offset = 10.0 if i % 2 == 0 else -10.0
				tween.tween_property(panel, "position:x", default_panel_pos.x + offset, 0.05)
		tween.tween_property(panel, "position:x", default_panel_pos.x, 0.05)
