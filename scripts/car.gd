extends CharacterBody3D

const ACCELERATION := 18.0
const MAX_SPEED := 22.0
const REVERSE_SPEED := 8.0
const TURN_RATE := 1.65

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var speed := 0.0
var camera: Camera3D

func _ready() -> void:
	_build_vehicle()
	_build_camera()

func _build_vehicle() -> void:
	var chassis := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.0, 0.7, 3.8)
	chassis.mesh = mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.78, 0.08, 0.055)
	paint.metallic = 0.35
	paint.roughness = 0.28
	chassis.material_override = paint
	chassis.position.y = 0.65
	add_child(chassis)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.7, 1.8)
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.22, 0.3)
	glass.metallic = 0.4
	glass.roughness = 0.18
	cabin.material_override = glass
	cabin.position = Vector3(0, 1.25, -0.15)
	add_child(cabin)
	for x in [-0.92, 0.92]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90
			wheel.position = Vector3(x, 0.38, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.035, 0.035, 0.04)
			wheel.material_override = rubber
			add_child(wheel)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 1.3, 3.8)
	collider.shape = shape
	collider.position.y = 0.7
	add_child(collider)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 4.0, 8.5)
	camera.rotation_degrees = Vector3(-13, 0, 0)
	camera.current = false
	add_child(camera)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	var throttle := Input.get_axis("move_back", "move_forward")
	var steering := Input.get_axis("move_left", "move_right")
	if throttle > 0.0:
		speed = move_toward(speed, MAX_SPEED, ACCELERATION * delta)
	elif throttle < 0.0:
		speed = move_toward(speed, -REVERSE_SPEED, ACCELERATION * delta)
	else:
		speed = move_toward(speed, 0.0, ACCELERATION * 0.55 * delta)
	if absf(speed) > 0.15:
		rotation.y -= steering * TURN_RATE * delta * signf(speed) * clampf(absf(speed) / 5.0, 0.25, 1.0)
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	move_and_slide()
