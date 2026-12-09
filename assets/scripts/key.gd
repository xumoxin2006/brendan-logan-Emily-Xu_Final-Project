
extends Area2D

# Identifies which door this key can unlock.
@export var key_id: String = "forest_key"
@export var hover_speed: float = 5;
@export var hover_amp: float = 1.5;

var collected: bool = false

var hover_rad: float = 0;
var hover_pos: float = 0;

# Remove keys that were collected in a previous visit.
# Connect the pickup signal if it is not already connected.
func _ready() -> void:
	hover_pos = position.y;
	
	if Globals.has_key(key_id):
		queue_free()
		return

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func hover(dt: float) -> void:
	position.y = hover_pos+(hover_amp*sin(hover_rad));
	hover_rad += hover_speed*dt;
	
func _process(delta: float) -> void:
	hover(delta);

# Register the key when the player touches it.
# The collected flag prevents duplicate pickup events.
func _on_body_entered(body: Node2D) -> void:
	if collected or not (body is Player):
		return

	collected = true

	Globals.collect_key(key_id)
	
	MusicManager.play_key_pickup()

	print("Key collected: ", key_id)

	queue_free()
