
extends AudioStreamPlayer
@onready var transition_sfx: AudioStreamPlayer = $TransitionSFX
@onready var key_pickup_sfx: AudioStreamPlayer = $KeyPickupSFX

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
	
# Play the key pickup sound independently of the key node.
func play_key_pickup() -> void:
	key_pickup_sfx.play()
