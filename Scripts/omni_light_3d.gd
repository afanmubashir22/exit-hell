extends OmniLight3D

@export var max_energy: float = 1.5
@export var min_energy: float = 0.05
@export var fade_time: float = 2.0
@export var stay_on_range: Vector2 = Vector2(2.0, 5.0)
@export var stay_off_range: Vector2 = Vector2(1.5, 4.0)

func _ready() -> void:
		start_horror_blink()

func start_horror_blink() -> void:
		while is_inside_tree():
				var tween_off = create_tween()
				tween_off.tween_property(self, "light_energy", min_energy, fade_time).set_trans(Tween.TRANS_SINE)
				await tween_off.finished
				
				await get_tree().create_timer(randf_range(stay_off_range.x, stay_off_range.y)).timeout
				
				if randf() < 0.35:
						light_energy = max_energy * 0.6
						await get_tree().create_timer(0.08).timeout
						light_energy = min_energy
						await get_tree().create_timer(0.12).timeout
						
				var tween_on = create_tween()
				tween_on.tween_property(self, "light_energy", max_energy, fade_time * 0.8).set_trans(Tween.TRANS_SINE)
				await tween_on.finished
				
				await get_tree().create_timer(randf_range(stay_on_range.x, stay_on_range.y)).timeout
