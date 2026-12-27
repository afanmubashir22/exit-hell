extends StaticBody3D

@export var item_id: String = "screwdriver"

@onready var pickup_sound: AudioStreamPlayer3D = get_node_or_null("PickupSound")

func get_prompt(_player = null) -> String:
		return "Press [E] to pickup the Screwdriver"
		
func interact(player) -> void:
		if "keys" in player:
				if not player.keys.has(item_id):
							player.kes.append(item_id)
		if pickup_sound:
				pickup_sound.play()
				visible = false
				$CollisionShape3D.disabled = true
				await pickup_sound.finished
		queue_free()
