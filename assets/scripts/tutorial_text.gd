extends Node2D

enum Condition {
	None,
	NeedDash,
	NeedDblJump,
};

@export var fade_speed: float = 0.08;
@export var condition: Condition = Condition.None;

@onready var text: Label = $Label;

var in_range: bool = false;
# used to handle case where play enters detection radius before getting ability
var await_player_update: bool = false;

func _ready() -> void:
	text.modulate.a = 0;

func handle_fade() -> void:
	if (in_range):
		text.modulate.a = lerp(text.modulate.a, 1.0, fade_speed);
	else:
		text.modulate.a = lerp(text.modulate.a, 0.0, fade_speed);

func _process(delta: float) -> void:
	handle_fade();
	
	if (await_player_update and Globals.unlocked_dash):
		if (condition == Condition.NeedDash and Globals.unlocked_dash):
			in_range = true;
		elif (condition == Condition.NeedDblJump and Globals.max_jumps > 1):
			in_range = true;

func _on_detection_body_entered(body: Node2D) -> void:
	if (body is Player):
		if (condition == Condition.None):
			in_range = true;
		elif (condition == Condition.NeedDash):
			if (Globals.unlocked_dash):
				in_range = true;
			else:
				await_player_update = true;
		elif (condition == Condition.NeedDblJump):
			if (Globals.max_jumps > 1):
				in_range = true;
			else:
				await_player_update = true;

func _on_detection_body_exited(body: Node2D) -> void:
	if (body is Player):
		in_range = false;
		await_player_update = false;
