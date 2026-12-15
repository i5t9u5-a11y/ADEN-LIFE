extends CharacterBody3D

const MAX_FORWARD_SPEED := 18.0
const MAX_REVERSE_SPEED := 6.0
const ACCELERATION := 12.0
const BRAKE_FORCE := 20.0
const COAST_DECELERATION := 4.0
const TURN_RATE := 1.65
const GRAVITY := 9.8

var speed := 0.0


func _ready() -> void:
	_add_key_action(&"accelerate", [KEY_W, KEY_UP])
	_add_key_action(&"brake", [KEY_SPACE])
	_add_key_action(&"reverse", [KEY_S, KEY_DOWN])
	_add_key_action(&"handbrake", [KEY_SHIFT])
	_add_key_action(&"steer_left", [KEY_A, KEY_LEFT])
	_add_key_action(&"steer_right", [KEY_D, KEY_RIGHT])


func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength(&"accelerate")
	var reverse_input := Input.get_action_strength(&"reverse")
	var braking := maxf(
		Input.get_action_strength(&"brake"),
		Input.get_action_strength(&"handbrake")
	)

	if throttle > 0.0:
		speed = move_toward(speed, MAX_FORWARD_SPEED, ACCELERATION * delta)
	elif reverse_input > 0.0:
		if speed > 0.15:
			speed = move_toward(speed, 0.0, BRAKE_FORCE * delta)
		else:
			speed = move_toward(speed, -MAX_REVERSE_SPEED, ACCELERATION * delta)
	elif braking > 0.0:
		speed = move_toward(speed, 0.0, BRAKE_FORCE * delta)
	else:
		speed = move_toward(speed, 0.0, COAST_DECELERATION * delta)

	var steering := Input.get_axis(&"steer_left", &"steer_right")
	if absf(speed) > 0.2:
		var speed_factor := clampf(absf(speed) / MAX_FORWARD_SPEED, 0.2, 1.0)
		rotation.y -= steering * TURN_RATE * speed_factor * signf(speed) * delta

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta

	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	move_and_slide()


func _add_key_action(action: StringName, key_codes: Array[int]) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)

	for key_code in key_codes:
		var key_event := InputEventKey.new()
		key_event.physical_keycode = key_code
		InputMap.action_add_event(action, key_event)
