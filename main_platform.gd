extends Node


func _init() -> void:
	# Can access static vars from anywhere, so long as you can reference the class it is from
	print_debug(Global.gravity)
