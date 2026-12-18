extends StaticBody3D

func get_prompt(player: Node) -> String:
		if player.stamina >= player.max_stamina:
				return "Sprint is full"
		return "Press [E] to refill Sprint"
		
func interact(player: Node) -> void:
		if player.has_method("restore_stamina"):
				if player.restore_stamina(0.40):
						queue_free()
