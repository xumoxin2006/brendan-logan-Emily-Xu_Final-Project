
extends AudioStreamPlayer
@onready var transition_sfx: AudioStreamPlayer = $TransitionSFX

# Start gameplay music without restarting an active track.
func play_gameplay() -> void:
	if not playing:
		play()


# Stop gameplay music when returning to the main menu.
func stop_gameplay() -> void:
	stop()
	
	
# Play the level transition sound across scene changes.
func play_level_transition() -> void:
	transition_sfx.play()
