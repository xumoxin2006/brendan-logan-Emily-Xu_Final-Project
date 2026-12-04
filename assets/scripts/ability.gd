extends Node2D

enum Ability {
	Dash,
	DoubleJump,
}

@export var ability: Ability;
@export var hover_speed: float = 5;
@export var hover_amp: float = 1.5;

@onready var dash_sprite = $DashSprite;
@onready var dbl_jump_sprite = $DoubleJumpSprite;

var hover_rad: float = 0;
var hover_pos: float = 0;

func set_sprite() -> void:
	if (ability == Ability.Dash):
		if (Globals.unlocked_dash):
			queue_free();
		else:
			dash_sprite.show();
	elif (ability == Ability.DoubleJump):
		if (Globals.max_jumps > 1):
			queue_free();
		else:
			dbl_jump_sprite.show();

func _ready() -> void:
	hover_pos = position.y;
	set_sprite();

func hover(dt: float) -> void:
	position.y = hover_pos+(hover_amp*sin(hover_rad));
	hover_rad += hover_speed*dt;
	
func _process(delta: float) -> void:
	hover(delta);

func _on_area_2d_body_entered(body: Node2D) -> void:
	if (body is Player):
		if (ability == Ability.Dash):
			Globals.unlocked_dash = true;
		elif (ability == Ability.DoubleJump):
			Globals.max_jumps = 2;
		
		queue_free();
