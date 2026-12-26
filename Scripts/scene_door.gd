extends StaticBody3D

@export_file("*.tscn") var target_scene: String = "res://Scenes/ground.tscn"
@export var prompt_text: String = "Press [E]  to enter"
@export var target_spawn_name: String = ""
func get_prompt(_player) -> String:
		return prompt_text
		
func interact(_player) -> void:
		if target_scene != "":
				Global.next_spawn_name = target_spawn_name
				get_tree().change_scene_to_file(target_scene)
