
extends Control

@onready var death_sfx: AudioStreamPlayer = $DeathSFX
@onready var death_bgm: AudioStreamPlayer = $DeathBGM


# Stop gameplay music and play the death sound.
func _ready() -> void:
	MusicManager.stop_gameplay()

	death_sfx.finished.connect(_on_death_sfx_finished)
	death_sfx.play()


# Start the death screen music after the sound effect.
func _on_death_sfx_finished() -> void:
	death_bgm.play()


# Restart the current level when the player presses Space.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Jump"):
		get_tree().change_scene_to_file(Globals.get_level())
