extends CanvasLayer

var _actions: Array[StringName] = []


func _ready() -> void:
	var controls := Control.new()
	controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(controls)

	_add_button(controls, "LEFT", &"steer_left", 0.0, 24.0, -120.0, 108.0, -32.0)
	_add_button(controls, "RIGHT", &"steer_right", 0.0, 116.0, -120.0, 200.0, -32.0)
	_add_button(controls, "BRAKE", &"brake", 1.0, -208.0, -120.0, -120.0, -32.0)
	_add_button(controls, "GO", &"accelerate", 1.0, -112.0, -120.0, -24.0, -32.0)
	_add_button(controls, "DRIFT", &"handbrake", 1.0, -208.0, -216.0, -120.0, -128.0)
	_add_button(controls, "REV", &"reverse", 1.0, -112.0, -216.0, -24.0, -128.0)


func _exit_tree() -> void:
	_release_all_actions()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_release_all_actions()


func _add_button(
	parent: Control,
	label: String,
	action: StringName,
	horizontal_anchor: float,
	left_offset: float,
	top_offset: float,
	right_offset: float,
	bottom_offset: float
) -> void:
	var button := Button.new()
	button.text = label
	button.anchor_left = horizontal_anchor
	button.anchor_right = horizontal_anchor
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = left_offset
	button.offset_top = top_offset
	button.offset_right = right_offset
	button.offset_bottom = bottom_offset
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = Color(0.04, 0.07, 0.1, 0.62)
	normal_style.border_color = Color(0.8, 0.88, 0.95, 0.5)
	normal_style.set_border_width_all(1)
	normal_style.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal", normal_style)

	var pressed_style := StyleBoxFlat.new()
	pressed_style.bg_color = Color(0.12, 0.38, 0.58, 0.88)
	pressed_style.set_corner_radius_all(14)
	button.add_theme_stylebox_override("pressed", pressed_style)

	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	parent.add_child(button)
	_actions.append(action)


func _press_action(action: StringName) -> void:
	Input.action_press(action)


func _release_action(action: StringName) -> void:
	Input.action_release(action)


func _release_all_actions() -> void:
	for action in _actions:
		Input.action_release(action)
