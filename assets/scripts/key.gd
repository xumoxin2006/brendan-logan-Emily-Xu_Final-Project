
extends Area2D

# Identifies which door this key can unlock.
@export var key_id: String = "forest_key"

var collected: bool = false


# Remove keys that were collected in a previous visit.
# Connect the pickup signal if it is not already connected.
func _ready() -> void:
	if Globals.has_key(key_id):
		queue_free()
		return

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


# Register the key when the player touches it.
# The collected flag prevents duplicate pickup events.
func _on_body_entered(body: Node2D) -> void:
	if collected or not (body is Player):
		return

	collected = true

	Globals.collect_key(key_id)

	print("Key collected: ", key_id)

	queue_free()
