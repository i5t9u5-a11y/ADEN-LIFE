extends Node3D

const VEHICLE_SCENE := preload("res://scenes/vehicle.tscn")
const MOBILE_CONTROLS_SCRIPT := preload("res://scripts/mobile_controls.gd")

const WORLD_SIZE := 160.0


func _ready() -> void:
	_create_lighting()
	_create_ground_and_roads()
	_create_test_buildings()
	_spawn_vehicle_and_controls()


func _create_lighting() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.55, 0.72, 0.86)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.82, 0.88)
	environment.ambient_light_energy = 0.65
	world_environment.environment = environment
	add_child(world_environment)

	var sunlight := DirectionalLight3D.new()
	sunlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sunlight.light_energy = 1.0
	sunlight.shadow_enabled = false
	add_child(sunlight)


func _create_ground_and_roads() -> void:
	var ground_material := _make_material(Color(0.72, 0.68, 0.56))
	_add_box(
		"Ground",
		Vector3(WORLD_SIZE, 0.5, WORLD_SIZE),
		Vector3(0.0, -0.25, 0.0),
		ground_material,
		true
	)

	var road_material := _make_material(Color(0.19, 0.2, 0.21))
	_add_box(
		"NorthSouthRoad",
		Vector3(9.0, 0.04, WORLD_SIZE),
		Vector3(0.0, 0.015, 0.0),
		road_material,
		false
	)
	_add_box(
		"EastWestRoad",
		Vector3(WORLD_SIZE, 0.04, 9.0),
		Vector3(0.0, 0.015, 0.0),
		road_material,
		false
	)

	var marking_material := _make_material(Color(0.92, 0.82, 0.48))
	for segment in range(-8, 9):
		if segment == 0:
			continue
		var offset := float(segment) * 8.0
		_add_box(
			"NorthSouthLaneMark",
			Vector3(0.16, 0.025, 3.2),
			Vector3(0.0, 0.05, offset),
			marking_material,
			false
		)
		_add_box(
			"EastWestLaneMark",
			Vector3(3.2, 0.025, 0.16),
			Vector3(offset, 0.05, 0.0),
			marking_material,
			false
		)


func _create_test_buildings() -> void:
	var colors: Array[Color] = [
		Color(0.76, 0.68, 0.55),
		Color(0.83, 0.78, 0.65),
		Color(0.68, 0.63, 0.53),
		Color(0.86, 0.8, 0.68)
	]
	var building_data: Array[Dictionary] = [
		{"position": Vector3(-15.0, 3.5, -15.0), "size": Vector3(8.0, 7.0, 8.0)},
		{"position": Vector3(15.0, 4.5, -15.0), "size": Vector3(8.0, 9.0, 8.0)},
		{"position": Vector3(-15.0, 3.0, 15.0), "size": Vector3(8.0, 6.0, 8.0)},
		{"position": Vector3(15.0, 4.0, 15.0), "size": Vector3(8.0, 8.0, 8.0)}
	]

	for index in range(building_data.size()):
		var building: Dictionary = building_data[index]
		var building_size: Vector3 = building["size"]
		var building_position: Vector3 = building["position"]
		_add_box(
			"TestBuilding%d" % index,
			building_size,
			building_position,
			_make_material(colors[index]),
			true
		)


func _spawn_vehicle_and_controls() -> void:
	var vehicle := VEHICLE_SCENE.instantiate()
	vehicle.position = Vector3(0.0, 0.02, 12.0)
	add_child(vehicle)

	var controls := CanvasLayer.new()
	controls.name = "MobileControls"
	controls.set_script(MOBILE_CONTROLS_SCRIPT)
	add_child(controls)


func _add_box(
	node_name: String,
	box_size: Vector3,
	position: Vector3,
	material: StandardMaterial3D,
	with_collision: bool
) -> void:
	var parent: Node3D = self
	if with_collision:
		var body := StaticBody3D.new()
		body.name = node_name + "Body"
		body.position = position
		add_child(body)

		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		body.add_child(collision)
		parent = body

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = Vector3.ZERO if with_collision else position
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
