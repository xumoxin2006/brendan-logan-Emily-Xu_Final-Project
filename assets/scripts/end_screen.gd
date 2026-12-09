extends Control

@onready var victory_bgm: AudioStreamPlayer = $VictoryBGM

# Stop gameplay music and start the victory music.
func _ready() -> void:
	MusicManager.stop_gameplay()
	victory_bgm.play()



func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("Jump")):
		get_tree().change_scene_to_file("res://assets/scenes/ui/main_menu.tscn");
