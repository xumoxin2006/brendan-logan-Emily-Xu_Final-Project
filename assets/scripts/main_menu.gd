
extends Control

# Node references for the main menu buttons.
@onready var play_button: TextureButton = $PlayButton
@onready var quit_button: TextureButton = $QuitButton


# Connect the button signals and enable keyboard navigation.
func _ready() -> void:
	MusicManager.stop_gameplay()
	
	if not play_button.pressed.is_connected(_on_play_button_pressed):
		play_button.pressed.connect(_on_play_button_pressed)

	if not quit_button.pressed.is_connected(_on_quit_button_pressed):
		quit_button.pressed.connect(_on_quit_button_pressed)

	play_button.grab_focus()


# Reset all game progress before starting a new game.
func reset_game_progress() -> void:
	Globals.level = 11
	Globals.delta_level_x = 0
	Globals.delta_level_y = 0

	Globals.unlocked_dash = false
	Globals.max_jumps = 1

	Globals.reset_key_progress()


# Start a new game and load the first level.
func _on_play_button_pressed() -> void:
	reset_game_progress()

	get_tree().change_scene_to_file(Globals.get_level())


# Close the game when the quit button is pressed.
func _on_quit_button_pressed() -> void:
	get_tree().quit()
