extends StaticBody3D

@onready  var collision: CollisionShape3D = $CollisionShape3D
@onready var vent_mesh: Node3D: $VentMesh
@onready var open_sound: AudioStreamPlayer3D =
