extends Node

var has_flashlight: bool = false
var flashlight_on: bool = false
var keys: Array[String] = []

var fuel_cans: int = 0
var collected_cans: Array[String] = []
var generator_started: bool = false
var next_spawn_name: String = ""
