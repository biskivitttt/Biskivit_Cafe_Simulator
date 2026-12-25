extends CharacterBody3D

const SPEED := 4.8
const GRAVITY := 18.0
var camera_pivot: Node3D

func _ready() -> void:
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

	var hud := CanvasLayer.new()
	add_child(hud)
	var message := Label.new()
	message.name = "InteractionMessage"
	message.text = ""
	message.position = Vector2(0, 90)
	message.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message.add_theme_font_size_override("font_size", 22)
	message.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	hud.add_child(message)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.4, 6.5)
	camera.rotation_degrees = Vector3(-14, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)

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
	if Input.is_action_just_pressed("interact"):
		var counter_position := Vector3(0, 0.7, -2.7)
		var hud_message := get_node_or_null("CanvasLayer/InteractionMessage")
		if global_position.distance_to(counter_position) < 3.5:
			if hud_message:
				hud_message.text = "KAFE TEZGAHI  •  Sipariş sistemi sıradaki güncellemede!"
		else:
			if hud_message:
				hud_message.text = "Tezgâha yaklaşarak etkileşebilirsin."
