extends CharacterBody2D
class_name Player;

@export var hp: int = 3;
@export var speed: float = 75;
@export var jump_speed: float = -200;
@export var dash_speed: float = 130;
@export var dash_lift: float = 70;
@export var grounded_dash_damp: float = 50;
@export var acceleration: float = 0.12;
@export var deceleration: float = 0.3;
@export var particle_velocity: float = 10;
@export var particle_offset: float = 3;

@onready var camera = $Camera2D;
@onready var sprite = $AnimatedSprite2D
@onready var particles = $CPUParticles2D;
@onready var coyote_time = $CoyoteTime;
@onready var dash_cooldown = $DashCooldown;
@onready var dash_length = $DashLength;
@onready var iframe_timer = $IFramesDuration;

@onready var footstep_sfx: AudioStreamPlayer = $FootstepSFX
@onready var jump_sfx: AudioStreamPlayer = $JumpSFX
@onready var hurt_sfx: AudioStreamPlayer = $HurtSFX

var flip_h: bool = false;

var coyote_time_active: bool = false;
var can_dash: bool = true;
var dashing: bool = false;
var climbing: bool = false;
var iframes: bool = false;

var jumps: int = 0;
var cur_decel: float = deceleration;

func _ready() -> void:
	add_to_group("player");
	MusicManager.play_gameplay()
	particles.emitting = false;

# Handle both single-point and multi-point damage.
# Update the health UI and prevent damage during invincibility.
func hurt(damage: int = 1):
	if iframes or hp <= 0 or damage <= 0:
		return

	hp = maxi(hp - damage, 0)
	sprite.modulate = Color.CRIMSON
	
	# Play the sound when the player takes damage.
	hurt_sfx.play()

	# Update each heart independently to support multiple damage values.
	if hp <= 2:
		$Control/HP3.hide()

	if hp <= 1:
		$Control/HP2.hide()

	if hp <= 0:
		$Control/HP1.hide()
		iframes = true
		get_tree().change_scene_to_file("res://assets/scenes/ui/death_screen.tscn")
		return

	iframes = true
	iframe_timer.start()

func platformer_movement(dt: float) -> void:
	if not is_on_floor():
		if (jumps == 0 and not coyote_time_active):
			sprite.play("fall");
			jumps = Global.max_jumps;
		
		if (coyote_time.is_stopped() and coyote_time_active):
			coyote_time.start();
		
		velocity += get_gravity() * dt;
	else:
		coyote_time_active = true;
		coyote_time.stop();
		jumps = 0;
	
	# can jump if 1. grounded 2. coyote time active or 3. coyote time is no longer acitve but you have more jumps to use
	if (Input.is_action_just_pressed("Jump") and (is_on_floor() or coyote_time_active or (not coyote_time_active and jumps < Globals.max_jumps))):
		velocity.y = jump_speed;
		coyote_time_active = false;
		coyote_time.stop();
		jumps+=1;
		
		 # Play the jump sound on a successful jump.
		jump_sfx.play()

	if (not dashing and Input.is_action_pressed("Right")):
		velocity.x = lerp(velocity.x, speed, acceleration);
		flip_h = false;
	elif (not dashing and Input.is_action_pressed("Left")):
		velocity.x = lerp(velocity.x, -speed, acceleration);
		flip_h = true;
	else:
		velocity.x = lerp(velocity.x, 0.0, cur_decel)
		
	if (velocity.y == 0 and abs(velocity.x) > 2 and is_on_floor()):
		sprite.play("walk");
	elif (velocity.y == 0 and abs(velocity.x) <= 2 and is_on_floor()):
		sprite.play("idle");
	elif (velocity.y < 0):
		sprite.sprite_frames.set_animation_loop("jump", false)
		sprite.play("jump");
	
	if (Globals.unlocked_dash and can_dash and Input.is_action_just_pressed("Dash")):
		can_dash = false;
		dash_cooldown.start();
		
		dashing = true;
		dash_length.start();
		
		if Input.is_action_pressed("Right"):
			velocity.x+=(dash_speed - (grounded_dash_damp if is_on_floor() else 0.0));
		elif Input.is_action_pressed("Left"):
			velocity.x-=(dash_speed - (grounded_dash_damp if is_on_floor() else 0.0));
			
		if (velocity.y != 0):
			velocity.y -= dash_lift;
	
	if (dashing):
		cur_decel = 0;
		velocity.y = 0;
	else:
		cur_decel = deceleration;
		
	if (is_on_floor() and abs(velocity.x) > 10):
		particles.emitting = true;
		
		if (velocity.x > 0):
			particles.gravity.x = -particle_velocity;
			particles.position.x = -particle_offset;
		elif (velocity.x < 0):
			particles.gravity.x = particle_velocity;
			particles.position.x = particle_offset;
	else:
		particles.emitting = false;

func climb_movement() -> void:
	# allows player to jump off ladder
	coyote_time_active = true;
	
	if Input.is_action_pressed("Right"):
		velocity.x = lerp(velocity.x, speed, acceleration);
		flip_h = false;
	elif Input.is_action_pressed("Left"):
		velocity.x = lerp(velocity.x, -speed, acceleration);
		flip_h = true;
	else:
		velocity.x = lerp(velocity.x, 0.0, deceleration)
	
	if Input.is_action_pressed("Down"):
		velocity.y = lerp(velocity.y, speed, acceleration);
	elif Input.is_action_pressed("Up"):
		velocity.y = lerp(velocity.y, -speed, acceleration);
	else:
		velocity.y = lerp(velocity.y, 0.0, deceleration);

func _physics_process(delta: float) -> void:
	sprite.flip_h = flip_h;
	
	if (climbing):
		climb_movement();
	else:
		platformer_movement(delta);
		
	move_and_slide();
	update_footsteps()

func _on_coyote_time_timeout() -> void:
	coyote_time_active = false;

func _on_dash_cooldown_timeout() -> void:
	can_dash = true;

func _on_dash_length_timeout() -> void:
	dashing = false;

func _on_i_frames_duration_timeout() -> void:
	sprite.modulate = Color.WHITE;
	iframes = false;

func debug_show_coyote_time():
	if (coyote_time_active):
		sprite.modulate = Color.AQUAMARINE;
	else:
		sprite.modulate = Color.WHITE;

# Loop the footstep sound while the player is walking.
# Stop playback when idle, airborne, dashing, or climbing.
func update_footsteps() -> void:
	var is_walking: bool = (
		is_on_floor()
		and absf(get_real_velocity().x) > 2.0
		and sprite.animation == "walk"
		and not dashing
		and not climbing
		and hp > 0
	)

	if is_walking:
		if footstep_sfx.stream_paused:
			footstep_sfx.stream_paused = false
		elif not footstep_sfx.playing:
			footstep_sfx.play()
	elif footstep_sfx.playing and not footstep_sfx.stream_paused:
		footstep_sfx.stream_paused = true
