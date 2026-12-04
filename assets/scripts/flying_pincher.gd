
extends CharacterBody2D

# Enemy attributes, adjustable in the Inspector for game balancing.
@export var speed: float = 25.0
@export var damage: int = 2
@export var attack_speed: float = 120.0
@export var attack_distance: float = 100.0
@export var windup_duration: float = 0.8
@export var attack_duration: float = 0.8
@export var attack_cooldown: float = 2.0
@export var knockback: Vector2 = Vector2(240, 240)

# Flight positioning and movement settings.
@export var hover_height: float = 48.0
@export var hover_distance: float = 65.0
@export var hover_tolerance: float = 10.0
@export var recovery_speed: float = 65.0
@export var flight_acceleration: float = 120.0

# Node references.
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection: Area2D = $Detection
@onready var hitbox: Area2D = $Hitbox
@onready var attack_sfx: AudioStreamPlayer2D = $AttackSFX

# Finite State Machine (FSM).
enum State {
	IDLE,
	CHASE,
	WINDUP,
	ATTACK,
	COOLDOWN
}

var state: State = State.IDLE
var player: Player

var state_timer: float = 0.0
var attack_direction: Vector2 = Vector2.ZERO
var has_hit: bool = false
var recovery_y: float = 0.0


# Start the flying animation and connect missing signals.
func _ready() -> void:
	sprite.play("fly")

	if not detection.body_entered.is_connected(_on_detection_body_entered):
		detection.body_entered.connect(_on_detection_body_entered)

	if not detection.body_exited.is_connected(_on_detection_body_exited):
		detection.body_exited.connect(_on_detection_body_exited)

	if not hitbox.body_entered.is_connected(_on_hitbox_body_entered):
		hitbox.body_entered.connect(_on_hitbox_body_entered)


# Update the enemy's behavior and state transitions.
# Delta keeps movement and attack timing consistent.
func _physics_process(delta: float) -> void:

	match state:

		State.IDLE:
			velocity = Vector2.ZERO

			if is_instance_valid(player):
				state = State.CHASE


		State.CHASE:
			update_chase(delta)


		# Stay in place while warning the player.
		State.WINDUP:
			velocity = Vector2.ZERO
			state_timer -= delta

			if state_timer <= 0:
				start_attack()


		# Maintain damage detection throughout the dive.
		State.ATTACK:
			check_attack_hits()

			if state_timer <= 0:
				start_cooldown()
			else:
				velocity = attack_direction * attack_speed
				state_timer -= delta


		# Return to the previous flight height after attacking.
		State.COOLDOWN:
			var height_difference = global_position.y - recovery_y

			velocity.x = 0.0

			if height_difference > 1.0:
				velocity.y = -minf(
					recovery_speed,
					height_difference / delta
				)
			else:
				velocity.y = 0.0

			state_timer -= delta

			if state_timer <= 0:
				velocity = Vector2.ZERO

				if is_instance_valid(player):
					state = State.CHASE
				else:
					state = State.IDLE


	# Update the enemy's facing direction.
	if absf(velocity.x) > 0.1:
		sprite.flip_h = velocity.x < 0

	if is_inside_tree():
		move_and_slide()


# Approach the player from above without forcing the enemy
# to retreat to a fixed horizontal distance.
func update_chase(delta: float) -> void:

	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		state = State.IDLE
		return

	var offset = player.global_position - global_position

	var horizontal_distance = absf(offset.x)
	var vertical_distance = offset.y
	var player_distance = offset.length()

	# Begin the attack whenever the enemy is sufficiently high
	# and within a reachable dive distance.
	var dive_range = attack_speed * attack_duration

	if horizontal_distance <= hover_distance + hover_tolerance \
		and vertical_distance >= hover_height - hover_tolerance \
		and player_distance <= minf(attack_distance, dive_range):

		start_windup()
		return

	# Hover distance is a preferred maximum spacing,
	# not a position the enemy must retreat to.
	var target_x = player.global_position.x - clampf(
		offset.x,
		-hover_distance,
		hover_distance
	)

	var target_y = player.global_position.y - hover_height

	var target_position = Vector2(target_x, target_y)

	var direction = global_position.direction_to(target_position)
	var distance = global_position.distance_to(target_position)

	var target_speed = minf(speed, distance / delta)
	var target_velocity = direction * target_speed

	velocity = velocity.move_toward(
		target_velocity,
		flight_acceleration * delta
	)

	# Stop horizontal movement when already close enough.
	# The enemy can still ascend to prepare its dive.
	if horizontal_distance <= hover_distance:
		velocity.x = 0.0


# Lock the dive direction and save the current flight height.
# Change color to warn the player before attacking.
func start_windup() -> void:
	state = State.WINDUP
	state_timer = windup_duration

	velocity = Vector2.ZERO
	recovery_y = global_position.y

	attack_direction = global_position.direction_to(
		player.global_position
	)

	if attack_direction == Vector2.ZERO:
		attack_direction = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT

	if absf(attack_direction.x) > 0.1:
		sprite.flip_h = attack_direction.x < 0

	sprite.modulate = Color(1.0, 0.65, 0.3)
	sprite.speed_scale = 0.6


# Begin the dive and reset the damage flag.
# Check players who are already inside the hitbox.
func start_attack() -> void:
	state = State.ATTACK
	state_timer = attack_duration

	has_hit = false

	sprite.modulate = Color.WHITE
	sprite.speed_scale = 1.8

	check_attack_hits()
	attack_sfx.play()


# End the dive and restore the normal flying animation.
func start_cooldown() -> void:
	state = State.COOLDOWN
	state_timer = attack_cooldown

	velocity = Vector2.ZERO

	sprite.modulate = Color.WHITE
	sprite.speed_scale = 1.0


# Store the player when they enter detection range.
func _on_detection_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body


# Remove the target when the player leaves detection range.
func _on_detection_body_exited(body: Node2D) -> void:
	if body == player:
		player = null


# Detect players entering the hitbox during a dive.
# Defer damage handling outside the physics signal callback.
func _on_hitbox_body_entered(body: Node2D) -> void:
	if state == State.ATTACK:
		try_hit.call_deferred(body)


# Check existing overlaps throughout the entire attack.
func check_attack_hits() -> void:
	if has_hit:
		return

	for body in hitbox.get_overlapping_bodies():
		try_hit(body)

		if has_hit:
			break


# Apply damage and knockback using the existing Player system.
# Each dive can damage the player once and respects invincibility.
func try_hit(body: Node2D) -> void:

	if state != State.ATTACK or has_hit:
		return

	if not is_instance_valid(body):
		return

	if body is Player:
		var victim = body as Player

		if victim.iframes or victim.hp <= 0:
			return

		has_hit = true

		var direction = global_position.direction_to(
			victim.global_position
		)

		victim.velocity.x = direction.x * knockback.x
		victim.velocity.y = -knockback.y

		victim.hurt(damage)
