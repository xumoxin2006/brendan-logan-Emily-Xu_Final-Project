
extends StaticBody2D

# Each door has a unique ID and requires a matching key.
@export var door_id: String = "forest_door_01"
@export var required_key: String = "forest_key"

# Node references.
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var detection: Area2D = $Detection

var is_unlocked: bool = false


# Restore the door's previous state when entering a level.
func _ready() -> void:
	if Globals.is_door_unlocked(door_id):
		is_unlocked = true
		show_opened_door()
		finish_opening()

	elif sprite.sprite_frames != null:
		if sprite.sprite_frames.has_animation("closed"):
			sprite.play("closed")


# Check whether a nearby player owns the required key.
# Continuous checking also handles keys collected near the door.
func _physics_process(_delta: float) -> void:
	if is_unlocked:
		return

	for body in detection.get_overlapping_bodies():
		if body is Player and Globals.has_key(required_key):
			unlock_door()
			break


# Save the unlocked state and play the opening animation.
# If no opening animation exists, open the door immediately.
func unlock_door() -> void:
	if is_unlocked:
		return

	is_unlocked = true

	Globals.unlock_door(door_id)

	print("Door unlocked: ", door_id)

	if has_open_animation():
		if not sprite.sprite_frames.get_animation_loop("open"):
			sprite.animation_finished.connect(
				finish_opening,
				CONNECT_ONE_SHOT
			)

			sprite.play("open")
			return

	show_opened_door()
	finish_opening()


# Check whether a usable opening animation is available.
func has_open_animation() -> bool:
	return (
		sprite.sprite_frames != null
		and sprite.sprite_frames.has_animation("open")
		and sprite.sprite_frames.get_frame_count("open") > 0
	)


# Display the final open frame without replaying the animation.
# Hide the placeholder sprite if no animation is available.
func show_opened_door() -> void:
	if has_open_animation():
		sprite.stop()
		sprite.animation = "open"
		sprite.frame = sprite.sprite_frames.get_frame_count("open") - 1
	else:
		sprite.hide()


# Disable the physical barrier after the door opens.
# Deferred changes avoid modifying collision during physics checks.
func finish_opening() -> void:
	collision.set_deferred("disabled", true)
	detection.set_deferred("monitoring", false)

	set_physics_process(false)
