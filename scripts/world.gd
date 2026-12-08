extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody3D
var status_label: Label
var build_mode := false
var placed_blocks := 0

func _ready() -> void:
	_build_environment()
	_build_city()
	_build_player()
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
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.20, 0.34, 0.23)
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
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.12, 0.13, 0.15)
	_add_box(Vector3(0, 0.02, 0), Vector3(14, 0.12, 220), road_mat, false)
	_add_box(Vector3(0, 0.03, 0), Vector3(220, 0.12, 14), road_mat, false)
	var building_colors := [Color(0.48, 0.52, 0.58), Color(0.66, 0.58, 0.46), Color(0.36, 0.45, 0.52), Color(0.58, 0.62, 0.64)]
	for x in range(-4, 5):
		for z in range(-4, 5):
			if abs(x) < 2 and abs(z) < 2:
				continue
			var h := 5.0 + float((abs(x * 7 + z * 11) % 6)) * 2.2
			var size := Vector3(7.0, h, 7.0)
			var pos := Vector3(float(x) * 19.0, h * 0.5, float(z) * 19.0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = building_colors[abs(x * 3 + z * 5) % building_colors.size()]
			_add_box(pos, size, mat, true)
	_add_box(Vector3(5, 0.8, 5), Vector3(3.0, 1.6, 5.0), _make_material(Color(0.72, 0.12, 0.08)), true)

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

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(300, 76)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "WORLD LEGENDS  |  PROTÓTIPO"
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = "Explore a cidade • WASD / setas • Espaço pula"
	column.add_child(status_label)
	var build_button := Button.new()
	build_button.text = "Modo construção: OFF"
	build_button.position = Vector2(16, 112)
	build_button.pressed.connect(_toggle_build_mode.bind(build_button))
	layer.add_child(build_button)
	var place_button := Button.new()
	place_button.text = "Colocar bloco"
	place_button.position = Vector2(16, 158)
	place_button.pressed.connect(_place_block)
	layer.add_child(place_button)

func _toggle_build_mode(button: Button) -> void:
	build_mode = not build_mode
	button.text = "Modo construção: ON" if build_mode else "Modo construção: OFF"
	status_label.text = "Toque em Colocar bloco para construir." if build_mode else "Explore a cidade."

func _place_block() -> void:
	if not build_mode:
		status_label.text = "Ative o modo construção primeiro."
		return
	placed_blocks += 1
	var block_material := _make_material(Color(0.82, 0.62, 0.28))
	var offset := Vector3(3.0 + float(placed_blocks % 4) * 1.5, 0.8, 7.0 - float(placed_blocks / 4) * 1.5)
	_add_box(player.global_position + offset, Vector3(1.5, 1.5, 1.5), block_material, true)
	status_label.text = "Blocos construídos: %d" % placed_blocks

func _process(_delta: float) -> void:
	if is_instance_valid(player) and status_label != null and not build_mode:
		status_label.text = "Explore a cidade • Blocos: %d" % placed_blocks
