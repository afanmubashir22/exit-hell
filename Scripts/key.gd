extends Area3D

@export var key_id: String = "door_key_1"
@export var prompt_text: String = "Press [E] to pick up key"

@onready var pickup_sound: AudioStreamPlayer3D = get_node_or_null("PickupSound")
@onready var collision_shape: CollisionShape3D = get_node_or_null("CollisionShape3D")

var picked_up: bool = false

func get_prompt(_player: Node) -> String:
		if picked_up:
				return ""
		return prompt_text

func interact(player: Node) -> void:
		if picked_up:
				return
		if not player.has_method("add_key"):
				return
		picked_up = true
		player.add_key(key_id)
		visible = false
		set_deferred("monitoring", false)
		set_deferred("monitorable", false)
		if collision_shape:
				collision_shape.set_deferred("disabled", true)
		if pickup_sound and pickup_sound.stream:
				pickup_sound.play()
				await pickup_sound.finished
		queue_free()
