class_name Player
extends CharacterBody2D
## Small explicit state machine. Add combat states here before splitting into nodes.

signal state_changed(previous: State, current: State)

enum State { IDLE, RUN, DASH }

@export var move_speed: float = 190.0
@export var acceleration: float = 1400.0
@export var dash_speed: float = 520.0
@export var dash_duration: float = 0.14
@export var dash_cooldown: float = 0.5

var state: State = State.IDLE
var facing := Vector2.RIGHT
var _dash_direction := Vector2.RIGHT
var _dash_remaining: float = 0.0
var _cooldown_remaining: float = 0.0


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)
	if not direction.is_zero_approx():
		facing = direction
	if state != State.DASH and Input.is_action_just_pressed("dash") and _cooldown_remaining <= 0.0:
		_dash_direction = facing
		_dash_remaining = dash_duration
		_cooldown_remaining = dash_cooldown
		_transition_to(State.DASH)

	match state:
		State.DASH:
			velocity = _dash_direction * dash_speed
			_dash_remaining = maxf(0.0, _dash_remaining - delta)
		State.IDLE, State.RUN:
			velocity = velocity.move_toward(direction * move_speed, acceleration * delta)
			_transition_to(State.IDLE if direction.is_zero_approx() else State.RUN)
	move_and_slide()
	if state == State.DASH and (_dash_remaining <= 0.0 or get_slide_collision_count() > 0):
		velocity = Vector2.ZERO
		_transition_to(State.IDLE if direction.is_zero_approx() else State.RUN)
	queue_redraw()


func reset_at(spawn_position: Vector2) -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	facing = Vector2.RIGHT
	_dash_remaining = 0.0
	_cooldown_remaining = 0.0
	_transition_to(State.IDLE)
	$Camera2D.reset_smoothing()


func _transition_to(next_state: State) -> void:
	if state == next_state:
		return
	var previous := state
	state = next_state
	state_changed.emit(previous, state)


func _draw() -> void:
	var color := Color("f5cb7d") if state == State.DASH else Color("7de4dd")
	draw_circle(Vector2.ZERO, 9.0, color)
	draw_line(Vector2.ZERO, facing * 15.0, Color.WHITE, 2.0)
