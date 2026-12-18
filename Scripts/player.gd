extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 9.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003

@export var max_stamina: float = 100.00
@export var stamina_drain_rate: float = 25.0
var stamina: float = 100.0
var has_tool: bool = false

@onready var head: Node3D = $Head
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var sprint_bar: ProgressBar = $HUD/VBoxContainer/SprintBar
@onready var tool_label: Label = $HUD/VBoxContainer/ToolLabel
@onready var prompt_label: Label = $HUD/PromptLabel

func _ready() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		update _ui()
		
func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel"):
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if event is InputEventMouseButton and event.pressed:
				if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
						Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				rotate_y(-event.relative.x * mouse_sensitivity)
				head.rotate_x(-event.relative.y * mouse_sensitivity)
				head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80), deg_yo_rad(80))
		if event.is_action_pressed("interact"):
				if interact_ray.is_colliding():
						var target = interact_ray.get_collider()
						if target and target.has_method("interact"):
								target.interact(self)
func _physics_process(delta: float) -> void:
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
			
