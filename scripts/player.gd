extends CharacterBody3D

const SPEED := 4.8
const GRAVITY := 18.0
const ORDERS := ["Latte", "Cappuccino", "Americano", "Sıcak çikolata"]
var money := 120
var served_orders := 0
var camera_pivot: Node3D
var message_label: Label
var money_label: Label
var order_label: Label
var hint_label: Label

func _ready() -> void:
	# Player starts above the floor so the capsule does not spawn inside it.
	position.y = 0.9
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
		var key := InputEventKey.new()
		key.physical_keycode = KEY_E
		InputMap.action_add_event("interact", key)

	var body := MeshInstance3D.new()
	body.name = "PlayerBody"
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.65
	body.mesh = capsule
	body.position.y = 0.85
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.42, 0.82)
	body.material_override = material
	add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position = Vector3(0, 1.72, 0)
	head.material_override = StandardMaterial3D.new()
	head.material_override.albedo_color = Color(0.78, 0.58, 0.43)
	add_child(head)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.6, 0)
	add_child(camera_pivot)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.4, 6.5)
	camera.rotation_degrees = Vector3(-14, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)

	_build_hud()
	_update_hud()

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
	message_label.position = Vector2(0, 235)
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.add_theme_font_size_override("font_size", 22)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.58))
	hud.add_child(message_label)

	hint_label = Label.new()
	hint_label.text = "WASD: Hareket   •   E: Siparişi hazırla"
	hint_label.position = Vector2(18, 18)
	hint_label.add_theme_font_size_override("font_size", 16)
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

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0, input.y)
	if direction.length() > 0.01:
		direction = direction.normalized()
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)

	move_and_slide()

	if global_position.distance_to(Vector3(0, 0.7, -2.7)) < 3.8:
		message_label.text = "Tezgâhtasın! E tuşuyla siparişi hazırla."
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
		order_label.text = "Sıradaki sipariş: %s   •   Teslim: %d" % [ORDERS[served_orders % ORDERS.size()], served_orders]
