extends Node2D

@export var fade_speed: float = 0.05;

@onready var text: Label = $Label;

var in_range: bool = false;

func _ready() -> void:
	text.modulate.a = 0;

func _process(delta: float) -> void:
	if (in_range):
		text.modulate.a = lerp(text.modulate.a, 1.0, fade_speed);
	else:
		text.modulate.a = lerp(text.modulate.a, 0.0, fade_speed);

func _on_detection_body_entered(body: Node2D) -> void:
	if (body is Player):
		in_range = true;

func _on_detection_body_exited(body: Node2D) -> void:
	if (body is Player):
		in_range = false;
