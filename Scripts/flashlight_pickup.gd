extends StaticBody3D

func get_prompt(player) -> String:
		if player.has_flashlight:
				return ""
		return "Press [E] to pick up"
		
func interact(player) -> void:
		if not player.has_flashlight:
				player.pickup_flashlight()
				queue_free()
	
