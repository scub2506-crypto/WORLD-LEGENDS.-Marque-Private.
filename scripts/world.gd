extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const CarScript = preload("res://scripts/car.gd")

var player: CharacterBody3D
var car: CharacterBody3D
var driving := false
var status_label: Label
var build_mode := false
var placed_blocks := 0

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_player()
	_build_car()
	_build_hud()

func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -28.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.86)
	env.ambient_light_energy = 0.65
	world_env.environment = env
	add_child(world_env)
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(240, 240)
	mesh.mesh = plane
	var mat := _make_material(Color(0.20, 0.34, 0.23))
	mesh.material_override = mat
	ground.add_child(mesh)
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(240, 0.2, 240)
	shape_node.shape = shape
	shape_node.position.y = -0.1
	ground.add_child(shape_node)
	add_child(ground)

func _build_city() -> void:
	var road_mat := _make_material(Color(0.12, 0.13, 0.15))
	_add_box(Vector3(0, 0.02, 0), Vector3(14, 0.12, 220), road_mat, false)
	_add_box(Vector3(0, 0.03, 0), Vector3(220, 0.12, 14), road_mat, false)
	for i in range(10):
		var dash_mat := _make_material(Color(0.9, 0.82, 0.48))
		_add_box(Vector3(0, 0.11, -95.0 + float(i) * 20.0), Vector3(0.18, 0.025, 8), dash_mat, false)
	var building_colors := [Color(0.48, 0.52, 0.58), Color(0.66, 0.58, 0.46), Color(0.36, 0.45, 0.52), Color(0.58, 0.62, 0.64)]
	for x in range(-4, 5):
		for z in range(-4, 5):
			if abs(x) < 2 and abs(z) < 2:
				continue
			var h := 5.0 + float(abs(x * 7 + z * 11) % 6) * 2.2
			var size := Vector3(7.0, h, 7.0)
			var pos := Vector3(float(x) * 19.0, h * 0.5, float(z) * 19.0)
			var mat := _make_material(building_colors[abs(x * 3 + z * 5) % building_colors.size()])
			_add_box(pos, size, mat, true)

func _add_box(pos: Vector3, size: Vector3, material: Material, collision: bool) -> void:
	var body := StaticBody3D.new() if collision else Node3D.new()
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	if collision:
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
	add_child(body)

func _make_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 1.2, 12)
	add_child(player)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.set_script(CarScript)
	car.position = Vector3(0, 0.8, 4)
	add_child(car)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(330, 76)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "WORLD LEGENDS"
	title.add_theme_font_size_override("font_size", 20)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = "Explore a cidade e encontre seu carro."
	column.add_child(status_label)
	var build_button := Button.new()
	build_button.text = "Construção: OFF"
	build_button.position = Vector2(16, 112)
	build_button.pressed.connect(_toggle_build_mode.bind(build_button))
	layer.add_child(build_button)
	var place_button := Button.new()
	place_button.text = "Colocar bloco"
	place_button.position = Vector2(16, 158)
	place_button.pressed.connect(_place_block)
	layer.add_child(place_button)
	var vehicle_button := Button.new()
	vehicle_button.text = "Entrar / sair do carro"
	vehicle_button.position = Vector2(16, 204)
	vehicle_button.pressed.connect(_toggle_vehicle)
	layer.add_child(vehicle_button)
	_add_hold_button(layer, "▲", Vector2(-170, -150), "move_forward")
	_add_hold_button(layer, "▼", Vector2(-170, -75), "move_back")
	_add_hold_button(layer, "◀", Vector2(-245, -75), "move_left")
	_add_hold_button(layer, "▶", Vector2(-95, -75), "move_right")
	_add_hold_button(layer, "PULAR", Vector2(-310, -75), "jump")

func _add_hold_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(66, 66)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 66
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 66
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _toggle_vehicle() -> void:
	if not driving:
		if player.global_position.distance_to(car.global_position) > 5.0:
			status_label.text = "Chegue perto do carro para entrar."
			return
		driving = true
		player.hide()
		player.set_physics_process(false)
		player.camera.current = false
		car.camera.current = true
		status_label.text = "Dirigindo • use os controles na tela."
	else:
		driving = false
		player.global_position = car.global_position + car.global_transform.basis.x * 2.5 + Vector3.UP * 0.3
		player.velocity = Vector3.ZERO
		player.show()
		player.set_physics_process(true)
		car.camera.current = false
		player.camera.current = true
		status_label.text = "Você saiu do carro."

func _toggle_build_mode(button: Button) -> void:
	build_mode = not build_mode
	button.text = "Construção: ON" if build_mode else "Construção: OFF"
	status_label.text = "Toque em Colocar bloco para construir." if build_mode else "Explore a cidade."

func _place_block() -> void:
	if not build_mode:
		status_label.text = "Ative o modo construção primeiro."
		return
	if driving:
		status_label.text = "Saia do carro para construir."
		return
	placed_blocks += 1
	var offset := Vector3(3.0 + float(placed_blocks % 4) * 1.5, 0.8, 7.0 - float(placed_blocks / 4) * 1.5)
	_add_box(player.global_position + offset, Vector3(1.5, 1.5, 1.5), _make_material(Color(0.82, 0.62, 0.28)), true)
	status_label.text = "Blocos construídos: %d" % placed_blocks

func _process(_delta: float) -> void:
	if driving and status_label != null:
		status_label.text = "VEÍCULO • velocidade: %d" % int(absf(car.speed))
