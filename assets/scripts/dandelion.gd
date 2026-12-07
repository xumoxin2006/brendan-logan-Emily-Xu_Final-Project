extends Node2D

@export var hover_speed: float = 5;
@export var hover_amp: float = 1.5;

var hover_rad: float = 0;
var hover_pos: float = 0;

func _ready() -> void:
	hover_pos = position.y;

func hover(dt: float) -> void:
	position.y = hover_pos+(hover_amp*sin(hover_rad));
	hover_rad += hover_speed*dt;

func _process(delta: float) -> void:
	hover(delta);

func _on_area_2d_body_entered(body: Node2D) -> void:
	if (body is Player):
		get_tree().change_scene_to_file("res://assets/scenes/ui/end_screen.tscn");
