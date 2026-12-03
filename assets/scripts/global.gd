extends Node2D
class_name Globals

static var unlocked_dash: bool = false;
static var max_jumps: int = 1;

# level value structured like (y,x), y & x starting at 1
static var level: int = 11;

# difference in x and y value of levels between previous and current level
static var delta_level_x: int = 0;
static var delta_level_y: int = 0;

# returns the scene corresponding to current level position
static func get_level() -> String:
	return "res://assets/scenes/levels/level_"+str(Globals.level)+".tscn";



# Store collected keys and unlocked doors across levels.
static var collected_keys: Dictionary = {}
static var unlocked_doors: Dictionary = {}


# Register a key when the player collects it.
static func collect_key(key_id: String) -> void:
	collected_keys[key_id] = true


# Check whether the player owns the required key.
static func has_key(key_id: String) -> bool:
	return collected_keys.get(key_id, false)


# Save the unlocked state of a door.
static func unlock_door(door_id: String) -> void:
	unlocked_doors[door_id] = true


# Check whether a door has already been unlocked.
static func is_door_unlocked(door_id: String) -> bool:
	return unlocked_doors.get(door_id, false)


# Reset key and door progress when starting a new game.
static func reset_key_progress() -> void:
	collected_keys.clear()
	unlocked_doors.clear()
