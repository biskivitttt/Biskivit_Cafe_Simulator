extends CharacterBody3D

const SPEED := 4.4
const GRAVITY := 18.0
const LOOK_SENSITIVITY := 0.004
const MAX_PITCH := deg_to_rad(78.0)
const ORDERS := ["Latte", "Cappuccino", "Americano", "Sıcak çikolata"]

var money := 120
var served_orders := 0
var camera_pivot: Node3D
var message_label: Label
var money_label: Label
var order_label: Label
var hint_label: Label
var camera_pitch := 0.0

func _ready() -> void:
	position.y = 0.9
	_ensure_input_actions()

	# First-person camera: camera is at eye height; no visible player body.
	var collision := CollisionShape3D.new()
	collision.name = "PlayerCollision"
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.75
	collision.shape = shape
	collision.position.y = 0.88
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.62, 0)
	add_child(camera_pivot)

	var camera := Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	camera.fov = 82.0
	camera.current = true
	camera_pivot.add_child(camera)

	if not OS.has_feature("android") and not OS.has_feature("ios"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	_build_hud()
	_update_hud()

func _ensure_input_actions() -> void:
	var actions := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"interact": KEY_E
	}
	for action in actions:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		var keycode: Key = actions[action]
		var already_added := false
		for event in InputMap.action_get_events(action):
			if event is InputEventKey and event.physical_keycode == keycode:
				already_added = true
		if not already_added:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = keycode
			InputMap.action_add_event(action, key_event)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var screen_width := get_viewport().get_visible_rect().size.x
		# The right side of the screen is reserved for looking around.
		if event.position.x > screen_width * 0.38:
			_apply_look(event.relative)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)
	elif event is InputEventMouseButton and event.pressed and not OS.has_feature("android"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * LOOK_SENSITIVITY)
	camera_pitch = clampf(camera_pitch - relative.y * LOOK_SENSITIVITY, -MAX_PITCH, MAX_PITCH)
	camera_pivot.rotation.x = camera_pitch

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "PlayerHUD"
	add_child(hud)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 82)
	panel.custom_minimum_size = Vector2(290, 132)
	panel.add_theme_stylebox_override("panel", _panel_style())
	hud.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	panel.add_child(column)

	var title := Label.new()
	title.text = "BİSKİVİTTT CAFE"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.48))
	column.add_child(title)

	money_label = Label.new()
	money_label.add_theme_font_size_override("font_size", 17)
	column.add_child(money_label)

	order_label = Label.new()
	order_label.add_theme_font_size_override("font_size", 16)
	column.add_child(order_label)

	message_label = Label.new()
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(0, 235)
	message_label.add_theme_font_size_override("font_size", 22)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.58))
	hud.add_child(message_label)

	hint_label = Label.new()
	hint_label.text = "SOL: HAREKET  •  SAĞ: ETRAFINA BAK  •  ETKİLEŞ: İŞLEM"
	hint_label.position = Vector2(18, 18)
	hint_label.add_theme_font_size_override("font_size", 15)
	hud.add_child(hint_label)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.065, 0.075, 0.9)
	style.border_color = Color(0.78, 0.57, 0.28, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()

	if direction.length() > 0.01:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 6.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 6.0 * delta)

	move_and_slide()

	if global_position.distance_to(Vector3(0, 0.7, -2.7)) < 3.8:
		message_label.text = "TEZGÂH • Etkileş tuşuyla siparişi hazırla"
	else:
		message_label.text = ""

	if Input.is_action_just_pressed("interact"):
		_try_serve_order()

func _try_serve_order() -> void:
	var counter_position := Vector3(0, 0.7, -2.7)
	if global_position.distance_to(counter_position) < 3.8:
		var reward := 25
		money += reward
		served_orders += 1
		_update_hud()
		message_label.text = "Sipariş teslim edildi! +%d TL" % reward
	else:
		message_label.text = "Sipariş hazırlamak için tezgâha yaklaş."

func _update_hud() -> void:
	if money_label:
		money_label.text = "Kasa: %d TL" % money
	if order_label:
		order_label.text = "Sıradaki sipariş: %s  •  Teslim: %d" % [ORDERS[served_orders % ORDERS.size()], served_orders]
