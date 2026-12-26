extends StaticBody3D

@export var required_fuel: int = 3
@export var generator_mesh: Node3D
@export var linked_door: Node3D
@export var door_open_height: float = 3.5
@export var door_open_time: float = 5.0
@export var shake_strength: float = 0.003

@onready var engine_sound: AudioStreamPlayer3D = $EngineSound

var is_running: bool = false
var original_mesh_pos: Vector3
func _ready() -> void:
		if generator_mesh:
				original_mesh_pos = generator_mesh.position
		if Global.generator_started:
				activate_generator_effects(true)
				
func _process(delta: float) -> void:
		if is_running and generator_mesh:
				generator_mesh.position = original_mesh_pos + Vector3(
						randf_range(-shake_strength, shake_strength),
						randf_range(-shake_strength, shake_strength),
						randf_range(-shake_strength, shake_strength)
				)
				
func get_prompt(_player) -> String:
		if Global.generator_started:
				return "Generator is running"
		if Global.fuel_cans < required_fuel:
				return "Need Fuel (" + str(Global.fuel_cans) + "/" + str(required_fuel) + ")"
		return "Press [E] to start Generator"
		
func interact(_player) -> void:
		if not Global.generator_started and Global.fuel_cans >= required_fuel:
				Global.generator_started = true
				activate_generator_effects(false)
				
func activate_generator_effects(instant_door: bool) -> void:
		is_running = true
		if engine_sound and not engine_sound.playing:
				engine_sound.play()
		if linked_door:
				var target_y = linked_door.position.y + door_open_height
				if instant_door:
						linked_door.position.y = target_y
				else:
						var tween = create_tween()
						tween.tween_property(linked_door, "position:y", target_y, door_open_time).set_trans(Tween.TRANS_SINE)
		print("Generator started!")
	
