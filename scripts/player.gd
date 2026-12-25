extends CharacterBody3D

const SPEED := 4.4
const GRAVITY := 18.0
const LOOK_SENSITIVITY := 0.004
const MAX_PITCH := deg_to_rad(78.0)
const ORDERS := ["Latte", "Cappuccino", "Americano", "Sıcak çikolata"]

var money := 120
var served_orders := 0
var coffee_ready := false
var is_preparing := false
var camera_pivot: Node3D
var message_label: Label
var money_label: Label
var order_label: Label
var camera_pitch := 0.0

func _ready() -> void:
	position.y = 0.12
	_ensure_input_actions()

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
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)

	var camera := Camera3D.new()
	camera.name = "FirstPersonCamera"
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
	panel.custom_minimum_size = Vector2(300, 145)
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

	var hint := Label.new()
	hint.text = "SOL: HAREKET  •  SAĞ: BAKIŞ  •  ETKİLEŞ: İŞLEM"
	hint.position = Vector2(18, 18)
	hint.add_theme_font_size_override("font_size", 15)
	hud.add_child(hint)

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

	if is_preparing:
		message_label.text = "Kahve hazırlanıyor..."
	elif coffee_ready:
		message_label.text = "Kahven hazır! Bekleyen müşteriye yaklaş ve ETKİLEŞ'e bas."
	else:
		var machine := get_tree().get_first_node_in_group("coffee_machine")
		var customer := _nearest_waiting_customer()
		if machine and _can_reach(machine.global_position, 3.0):
			message_label.text = "KAHVE MAKİNESİ • ETKİLEŞ ile kahveni hazırla."
		elif customer and _can_reach(customer.global_position, 3.2):
			message_label.text = "MÜŞTERİ HAZIR • Kahveyi teslim etmek için ETKİLEŞ'e bas."
		else:
			message_label.text = "Kafeyi keşfet ve müşterilere servis yap."

	if Input.is_action_just_pressed("interact"):
		_interact()

func _can_reach(target: Vector3, max_distance: float) -> bool:
	var to_target := target - global_position
	var flat_target := Vector3(to_target.x, 0, to_target.z)
	if flat_target.length() > max_distance:
		return false
	if flat_target.length() < 0.01:
		return true
	var forward := -global_transform.basis.z
	return forward.dot(flat_target.normalized()) > 0.15

func _nearest_waiting_customer() -> Node3D:
	var nearest: Node3D = null
	var nearest_distance := INF
	for node in get_tree().get_nodes_in_group("waiting_customers"):
		if not is_instance_valid(node) or bool(node.get_meta("served", false)):
			continue
		var distance := global_position.distance_to(node.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = node as Node3D
	return nearest

func _interact() -> void:
	if is_preparing:
		return

	var machine := get_tree().get_first_node_in_group("coffee_machine")
	if not coffee_ready and machine and _can_reach(machine.global_position, 3.0):
		_prepare_coffee()
		return

	if coffee_ready:
		var customer := _nearest_waiting_customer()
		if customer and _can_reach(customer.global_position, 3.2):
			_deliver_order(customer)
			return

	if not coffee_ready:
		message_label.text = "Önce kahve makinesine yaklaş ve ona bak."
	else:
		message_label.text = "Sipariş bekleyen müşteriye yaklaş ve ona bak."

func _prepare_coffee() -> void:
	is_preparing = true
	message_label.text = "Kahve hazırlanıyor..."
	await get_tree().create_timer(1.8).timeout
	coffee_ready = true
	is_preparing = false
	message_label.text = "Kahven hazır! Tezgâha dönüp ETKİLEŞ'e bas."

func _deliver_order(customer: Node3D) -> void:
	coffee_ready = false
	customer.set_meta("served", true)
	served_orders += 1
	money += 25
	_update_hud()
	message_label.text = "Müşteriye sipariş teslim edildi! +25 TL"

	var bubble := customer.get_node_or_null("OrderBubble") as Label3D
	if bubble:
		bubble.text = "TEŞEKKÜRLER!"
	await get_tree().create_timer(4.0).timeout
	if is_instance_valid(customer):
		customer.set_meta("served", false)
		if bubble and is_instance_valid(bubble):
			bubble.text = "YENİ SİPARİŞ"

func _update_hud() -> void:
	if money_label:
		money_label.text = "Kasa: %d TL" % money
	if order_label:
		order_label.text = "Sipariş: %s  •  Teslim: %d" % [ORDERS[served_orders % ORDERS.size()], served_orders]
