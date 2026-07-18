extends Node

const MAIN_MENU_SCENE := preload("res://scenes/main_menu.tscn")
const GAMEPLAY_SCENE := preload("res://scenes/gameplay.tscn")

var current_screen: Control


func _ready() -> void:
	show_main_menu()


func show_main_menu() -> void:
	var menu := MAIN_MENU_SCENE.instantiate() as MainMenu
	_replace_screen(menu)
	menu.start_game_requested.connect(_on_start_game_requested)


func _on_start_game_requested() -> void:
	var gameplay := GAMEPLAY_SCENE.instantiate() as Gameplay
	_replace_screen(gameplay)
	gameplay.exit_to_menu_requested.connect(show_main_menu)


func _replace_screen(next_screen: Control) -> void:
	if is_instance_valid(current_screen):
		remove_child(current_screen)
		current_screen.queue_free()
	current_screen = next_screen
	add_child(current_screen)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.save_data()
