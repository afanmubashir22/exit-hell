extends CharacterBody3D

@export var walk_speed: float = 7.0
@export var sprint_speed: float = 14.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003

@export var max_stamina: float = 100.00
@export var stamina_drain_rate: float = 5.0
var stamina: float = 100.0

var in_cutscene: bool = false


@onready var head: Node3D = $Head
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var sprint_bar: ProgressBar = $HUD/VBoxContainer/SprintBar
@onready var prompt_label: Label = $HUD/PromptLabel
@onready var hand_flashlight: Node3D = $Head/Camera3D/Hand/Flashlight
@onready var flashlight_beam: SpotLight3D = $Head/Camera3D/Hand/Flashlight/SpotLight3D

func _ready() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		sprint_bar.max_value = max_stamina
		hand_flashlight.visible = Global.has_flashlight
		flashlight_beam.visible = Global.has_flashlight and Global.flashlight_on
		update_ui()
		
		if Global.next_spawn_name != "":
				var spawn_point = get_tree().current_scene.find_child(Global.next_spawn_name, true, false)
				if spawn_point:
						global_position = spawn_point.global_position
						rotation.y = spawn_point.rotation.y
				Global.next_spawn_name = ""
func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel"):
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if in_cutscene:
						return
		if event is InputEventMouseButton and event.pressed:
				if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
						Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				rotate_y(-event.relative.x * mouse_sensitivity)
				head.rotate_x(-event.relative.y * mouse_sensitivity)
				head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_to_rad(80))
		if event.is_action_pressed("interact"):
				if interact_ray.is_colliding():
						var target = interact_ray.get_collider()
						if target and target.has_method("interact"):
								target.interact(self)
		if event.is_action_pressed("toggle_flashlight") and Global.has_flashlight:
				Global.flashlight_on = not Global.flashlight_on
				flashlight_beam.visible = Global.flashlight_on
func _physics_process(delta: float) -> void:
		if in_cutscene:
							velocity = Vector3.ZERO
							prompt_label.text = ""
							return
		update_prompt()
		
		if not is_on_floor():
				velocity += get_gravity() * delta
		if Input.is_action_just_pressed("jump") and is_on_floor():
				velocity.y = jump_velocity
		var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		var is_sprinting := Input.is_action_pressed("sprint") and direction.length() > 0 and stamina > 0.0
		var current_speed := walk_speed
		
		if is_sprinting:
				current_speed = sprint_speed
				stamina = max(stamina - stamina_drain_rate * delta, 0.0)
				update_ui()
		if direction:
				velocity.x = direction.x * current_speed
				velocity.z = direction.z * current_speed
		else:
				velocity.x = move_toward(velocity.x, 0, current_speed)
				velocity.z = move_toward(velocity.z, 0, current_speed)
		move_and_slide()
func update_prompt() -> void:
		if interact_ray.is_colliding():
				var target = interact_ray.get_collider()
				if target and target.has_method("get_prompt"):
						prompt_label.text = target.get_prompt(self)
						return
		prompt_label.text = ""
func restore_stamina(percent: float) -> bool:
		if stamina >= max_stamina:
				return false
		stamina = min(stamina + (max_stamina * percent), max_stamina)
		sprint_bar.value = stamina
		return true
func update_ui() -> void:
		sprint_bar.value = stamina
func add_key(key_id: String) -> void:
			if not Global.keys.has(key_id):
							Global.keys.append(key_id)
func has_key(key_id: String) -> bool:
			return Global.keys.has(key_id)
			
func pickup_flashlight() -> void:
		Global.has_flashlight = true
		Global.flashlight_on = true
		hand_flashlight.visible = true
		flashlight_beam.visible = true
		

 
