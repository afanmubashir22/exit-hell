extends StaticBody3D

func _ready() -> void:
		if Global.has_flashlight:
				queue_free()
				
func get_prompt(player) -> String:
		if Global.has_flashlight:
				return ""
		return "Press [E] to pick up"
		
func interact(player) -> void:
		if not Global.has_flashlight:
				player.pickup_flashlight()
				queue_free()
	
