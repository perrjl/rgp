extends Node
#class_name Scenes # Allow us to reference this script as a class

# Make variables static to reference them anywhere in our code
var main_menu: PackedScene = preload("res://main_menu.tscn")

#@rpc("any_peer")
var level_platform: PackedScene = preload("res://level_platform.tscn")
