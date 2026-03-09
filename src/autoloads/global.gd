extends Node
#class_name Global # Allow us to reference this script as a class

enum CurrentScene { MAIN_MENU, LEVEL }

# Make variables static to reference them anywhere in our code
const GRAVITY: float = -9.81
var current_scene: CurrentScene = CurrentScene.MAIN_MENU
