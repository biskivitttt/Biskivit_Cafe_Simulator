extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var player: CharacterBody3D

func _ready() -> void:
	_build_environment()
	_build_cafe()
	_build_street()
	_build_props()
	_build_player()
	_build_mobile_controls()

func _mat(color: Color, roughness: float = 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	n.mesh = mesh
	n.position = pos
	n.material_override = _mat(color)
	parent.add_child(n)
	return n

func _cylinder(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	n.mesh = mesh
	n.position = pos
	n.material_override = _mat(color)
	parent.add_child(n)
	return n

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.79, 0.88)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_cafe() -> void:
	var cafe := Node3D.new()
	cafe.name = "Cafe"
	add_child(cafe)
	_box(cafe, "CafeFloor", Vector3(0, 0, 0), Vector3(12, 0.25, 10), Color(0.55, 0.39, 0.26))
	_add_static_box(cafe, "CafeFloorCollision", Vector3(0, 0, 0), Vector3(12, 0.25, 10))
	_box(cafe, "BackWall", Vector3(0, 2, -5), Vector3(12, 4, 0.25), Color(0.88, 0.82, 0.70))
	_add_static_box(cafe, "BackWallCollision", Vector3(0, 2, -5), Vector3(12, 4, 0.25))
	_box(cafe, "LeftWall", Vector3(-6, 2, 0), Vector3(0.25, 4, 10), Color(0.78, 0.68, 0.55))
	_add_static_box(cafe, "LeftWallCollision", Vector3(-6, 2, 0), Vector3(0.25, 4, 10))
	_box(cafe, "RightWall", Vector3(6, 2, 0), Vector3(0.25, 4, 10), Color(0.78, 0.68, 0.55))
	_add_static_box(cafe, "RightWallCollision", Vector3(6, 2, 0), Vector3(0.25, 4, 10))
	_box(cafe, "Roof", Vector3(0, 4.1, -1), Vector3(12, 0.25, 8), Color(0.22, 0.19, 0.17))
	_box(cafe, "FrontAwning", Vector3(0, 3.25, 5.1), Vector3(12, 0.35, 1.2), Color(0.55, 0.12, 0.10))
	_box(cafe, "Counter", Vector3(0, 0.7, -2.7), Vector3(5.5, 1.3, 1.1), Color(0.28, 0.16, 0.10))
	_add_static_box(cafe, "CounterCollision", Vector3(0, 0.7, -2.7), Vector3(5.5, 1.3, 1.1))
	_box(cafe, "CounterTop", Vector3(0, 1.4, -2.7), Vector3(5.7, 0.15, 1.25), Color(0.18, 0.12, 0.09))
	_build_coffee_station(cafe)
	_build_customers(cafe)
	for x in [-3.8, 3.8]:
		_box(cafe, "Window", Vector3(x, 2, 4.9), Vector3(2.6, 2.1, 0.12), Color(0.30, 0.63, 0.78))
	for x in [-3.5, 0, 3.5]:
		for z in [-0.2, 2.6]:
			_cylinder(cafe, "TableTop", Vector3(x, 1.05, z), 0.85, 0.14, Color(0.35, 0.19, 0.10))
			_cylinder(cafe, "TableLeg", Vector3(x, 0.52, z), 0.09, 0.95, Color(0.12, 0.10, 0.09))
			for side in [-1, 1]:
				_box(cafe, "ChairSeat", Vector3(x + side * 1.15, 0.55, z), Vector3(0.75, 0.15, 0.75), Color(0.42, 0.16, 0.12))
				_box(cafe, "ChairBack", Vector3(x + side * 1.15, 1.05, z - 0.3), Vector3(0.75, 0.9, 0.14), Color(0.42, 0.16, 0.12))
	_box(cafe, "CafeSign", Vector3(0, 3.45, 5.75), Vector3(4.5, 0.8, 0.18), Color(0.13, 0.12, 0.11))


func _build_coffee_station(parent: Node3D) -> void:
	var station := Node3D.new()
	station.name = "EspressoMachine"
	station.position = Vector3(-1.45, 1.48, -2.7)
	station.add_to_group("coffee_machine")
	parent.add_child(station)
	_box(station, "MachineBase", Vector3(0, 0.34, 0), Vector3(1.25, 0.68, 0.72), Color(0.12, 0.14, 0.16))
	_box(station, "MachineTop", Vector3(0, 0.73, 0), Vector3(1.12, 0.12, 0.66), Color(0.68, 0.70, 0.72))
	_box(station, "MachineFront", Vector3(0, 0.42, 0.37), Vector3(0.82, 0.36, 0.06), Color(0.22, 0.25, 0.27))
	_box(station, "MachineDisplay", Vector3(0, 0.65, 0.414), Vector3(0.34, 0.13, 0.025), Color(0.18, 0.62, 0.48))
	for x in [-0.38, 0.38]:
		_cylinder(station, "MachineKnob", Vector3(x, 0.42, 0.43), 0.075, 0.06, Color(0.82, 0.66, 0.38))
	_box(station, "DripTray", Vector3(0, 0.12, 0.48), Vector3(0.7, 0.06, 0.34), Color(0.42, 0.44, 0.46))
	_box(station, "Cup", Vector3(0.55, 0.18, 0.1), Vector3(0.22, 0.28, 0.22), Color(0.92, 0.90, 0.82))
	var warm_light := OmniLight3D.new()
	warm_light.position = Vector3(0, 1.2, 0.2)
	warm_light.light_color = Color(1.0, 0.72, 0.42)
	warm_light.light_energy = 0.45
	warm_light.omni_range = 3.5
	station.add_child(warm_light)


func _build_customers(parent: Node3D) -> void:
	_make_customer(parent, "Customer_A", Vector3(-3.2, 0.12, -0.65), Color(0.18, 0.38, 0.72))
	_make_customer(parent, "Customer_B", Vector3(0.0, 0.12, -0.15), Color(0.72, 0.30, 0.16))
	_make_customer(parent, "Customer_C", Vector3(3.2, 0.12, -0.65), Color(0.20, 0.52, 0.34))

func _make_customer(parent: Node3D, customer_name: String, pos: Vector3, shirt_color: Color) -> void:
	var customer := Node3D.new()
	customer.name = customer_name
	customer.position = pos
	customer.add_to_group("waiting_customers")
	customer.set_meta("served", false)
	parent.add_child(customer)

	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.30
	body_mesh.height = 1.25
	body.mesh = body_mesh
	body.position.y = 0.78
	body.material_override = _mat(shirt_color)
	customer.add_child(body)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position.y = 1.55
	head.material_override = _mat(Color(0.78, 0.59, 0.43))
	customer.add_child(head)

	var order_bubble := Label3D.new()
	order_bubble.name = "OrderBubble"
	order_bubble.text = "SİPARİŞ BEKLİYOR"
	order_bubble.position = Vector3(0, 2.15, 0)
	order_bubble.font_size =  thirty_two()
	order_bubble.pixel_size = 0.004
	order_bubble.modulate = Color(1.0, 0.88, 0.55)
	customer.add_child(order_bubble)

func thirty_two() -> int:
	return 32

func _build_street() -> void:
	var street := Node3D.new()
	street.name = "Street"
	add_child(street)
	_box(street, "Sidewalk", Vector3(0, -0.12, 9), Vector3(48, 0.3, 8), Color(0.57, 0.56, 0.52))
	_add_static_box(street, "SidewalkCollision", Vector3(0, -0.12, 9), Vector3(48, 0.3, 8))
	_box(street, "Road", Vector3(0, -0.2, 17), Vector3(48, 0.25, 9), Color(0.12, 0.13, 0.15))
	_add_static_box(street, "RoadCollision", Vector3(0, -0.2, 17), Vector3(48, 0.25, 9))
	for x in range(-20, 22, 6):
		_box(street, "RoadMarking", Vector3(x, -0.06, 17), Vector3(3, 0.03, 0.16), Color(0.92, 0.88, 0.68))
	for x in [-18, -10, 10, 18]:
		_box(street, "Building", Vector3(x, 3, 25), Vector3(7, 6, 7), Color(0.63, 0.57, 0.50))
		_box(street, "BuildingWindow", Vector3(x, 3.5, 21.42), Vector3(1.4, 1.8, 0.1), Color(0.24, 0.48, 0.62))

func _build_props() -> void:
	for i in range(3):
		var x := -9.0 + float(i) * 9.0
		_cylinder(self, "TreeTrunk", Vector3(x, 1.0, 10.5), 0.22, 2.0, Color(0.30, 0.17, 0.09))
		_cylinder(self, "TreeCanopy", Vector3(x, 2.5, 10.5), 1.0, 2.0, Color(0.16, 0.38, 0.20))
	_make_car(Vector3(-8, 0.65, 17), Color(0.72, 0.12, 0.10))
	_make_car(Vector3(7, 0.65, 17), Color(0.12, 0.28, 0.68))
	for i in range(3):
		var npc := CharacterBody3D.new()
		npc.name = "Pedestrian_%d" % i
		var body := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.28
		capsule.height = 1.55
		body.mesh = capsule
		body.position.y = 0.85
		body.material_override = _mat([Color(0.18,0.32,0.68), Color(0.72,0.36,0.16), Color(0.18,0.48,0.32)][i])
		npc.add_child(body)
		npc.position = Vector3(-5 + i * 4, 0.1, 8.0 + i * 0.7)
		add_child(npc)
		var timer := Timer.new()
		timer.wait_time = 0.8
		timer.autostart = true
		timer.timeout.connect(func(): npc.position.x += 0.12 if npc.position.x < 9 else -14.0)
		npc.add_child(timer)

func _make_car(pos: Vector3, color: Color) -> void:
	var car := Node3D.new()
	car.name = "ParkedCar"
	car.position = pos
	add_child(car)
	_box(car, "CarBody", Vector3.ZERO, Vector3(3.4, 0.9, 1.7), color)
	_box(car, "CarCabin", Vector3(0, 0.72, 0), Vector3(1.8, 0.8, 1.45), Color(0.18, 0.28, 0.35))
	for x in [-1.1, 1.1]:
		for z in [-0.8, 0.8]:
			_cylinder(car, "Wheel", Vector3(x, -0.42, z), 0.38, 0.22, Color(0.035, 0.035, 0.04))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.2, 7)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)

func _add_static_box(parent: Node3D, label: String, pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)

func _build_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileControls"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var info := Label.new()
	info.text = "BİSKİVİTTT CAFE  •  WASD / E"
	info.position = Vector2(18, 14)
	info.add_theme_font_size_override("font_size", 20)
	info.add_theme_color_override("font_color", Color(1, 1, 1))
	root.add_child(info)

	var hint := Label.new()
	hint.text = "Kafeyi keşfet • Tezgâha yaklaş"
	hint.position = Vector2(18, 42)
	hint.add_theme_font_size_override("font_size", 15)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	root.add_child(hint)

	_add_touch_button(root, "▲", Vector2(105, -170), "move_forward")
	_add_touch_button(root, "▼", Vector2(105, -70), "move_back")
	_add_touch_button(root, "◀", Vector2(5, -70), "move_left")
	_add_touch_button(root, "▶", Vector2(205, -70), "move_right")

	var interact := Button.new()
	interact.text = "ETKİLEŞ"
	interact.position = Vector2(-165, -105)
	interact.size = Vector2(145, 72)
	interact.anchor_left = 1.0
	interact.anchor_right = 1.0
	interact.anchor_top = 1.0
	interact.anchor_bottom = 1.0
	interact.add_theme_font_size_override("font_size", 18)
	interact.button_down.connect(func(): Input.action_press("interact"))
	interact.button_up.connect(func(): Input.action_release("interact"))
	root.add_child(interact)

func _add_touch_button(root: Control, label: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = label
	button.size = Vector2(88, 78)
	button.position = offset
	button.anchor_left = 0.0
	button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.add_theme_font_size_override("font_size", 28)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	root.add_child(button)
