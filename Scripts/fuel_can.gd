extends StaticBody3D

@export var can_id: String = "can_1"

func _ready() -> void:
		if Global.collected_cans.has(can_id):
				queue_free()
				
func get_prompt(_player) -> String:
			return "Press [E] to pick up Fuel Can (" +str(Global.fuel_cans) + "/3)"
			
func interact(_player) -> void:
		Global.collected_cans.append(can_id)
		Global.fuel_cans += 1
		queue_free()
