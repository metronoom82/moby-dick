extends Node3D

## First-person whaleboat layout blockout. Primitive geometry only; hunt logic lives in HuntFlow.
## Scale and hull dimensions are explicit graybox assumptions, not measured production values.

const ASSUMED_BOAT_LENGTH_M := 8.5
const ASSUMED_BOAT_BEAM_M := 1.5
const ASSUMED_THWART_HEIGHT_M := 0.6
const HELMSMAN_EYE_HEIGHT_ABOVE_THWART_M := 1.4
const HELMSMAN_CAMERA_Z_M := 3.15
const HORIZONTAL_FOV_DEGREES := 95.0
const LOOK_YAW_LIMIT_DEGREES := 75.0
const LOOK_PITCH_LIMIT_DEGREES := 30.0
const GRAYBOX_MOUSE_SENSITIVITY := 0.0025
const GRAYBOX_TURN_RATE_DEGREES_PER_SECOND := 65.0
## Temporary motion tuning for the playable blockout; review in the upcoming playtest.
const GRAYBOX_ROW_ACCELERATION_MPS2 := 1.5
const GRAYBOX_MAX_FORWARD_SPEED_MPS := 2.5
const GRAYBOX_MAX_REVERSE_SPEED_MPS := 0.8
const GRAYBOX_COAST_DRAG_MPS2 := 1.0
const GRAYBOX_LINE_REEL_RATE_MPS := 1.0

@export var lookdev_art_enabled := false

const GRAYBOX_TOW_TENSION_BUILD_PER_SECOND := 0.14
const GRAYBOX_REEL_TENSION_BUILD_PER_SECOND := 0.24
const GRAYBOX_PAYOUT_TENSION_RELIEF_PER_SECOND := 0.34
const GRAYBOX_HOLD_TENSION_RELIEF_PER_SECOND := 0.28

@export_group("Outcome resolver — graybox tuning defaults")
@export_range(24.0, 100.0, 1.0) var max_paid_out_line_m := 40.0
@export_range(30.0, 100.0, 1.0) var whale_escape_range_m := 42.0
@export_range(0.1, 2.0, 0.05) var whale_drift_speed_mps := 0.45
@export_range(0.5, 1.0, 0.01) var line_snap_tension_threshold := 1.0
@export_range(0.3, 0.95, 0.01) var capsize_tension_threshold := 0.82
@export_range(0.1, 0.9, 0.01) var line_strain_warning_fraction := 0.55
@export_range(1.0, 12.0, 0.5) var line_limit_warning_margin_m := 5.0
@export_range(2.0, 15.0, 0.5) var whale_escape_warning_margin_m := 8.0

const HULL_STATIONS := [
	Vector2(-ASSUMED_BOAT_LENGTH_M * 0.5, 0.08),
	Vector2(-2.5, 0.38),
	Vector2(0.0, 0.68),
	Vector2(2.5, 0.58),
	Vector2(ASSUMED_BOAT_LENGTH_M * 0.5, 0.08),
]

var boat_root: Node3D
var camera_yaw: Node3D
var camera_pitch: Node3D
var player_camera: Camera3D
var thwart_reference: MeshInstance3D
var hunt_flow: Node
var whale_body_placeholder: MeshInstance3D
var spout_placeholder: MeshInstance3D
var spout_art_sprite: Sprite3D
var tow_line_placeholder: MeshInstance3D
var snapped_line_segments: Array[MeshInstance3D] = []
var cut_line_end_segments: Array[MeshInstance3D] = []
var crew_pose_nodes: Array[MeshInstance3D] = []
var cut_line_cue_remaining := 0.0
var boat_speed_mps := 0.0
var tow_line_paid_out_m := 0.0
var tow_line_tension := 0.0
var initial_boat_transform := Transform3D.IDENTITY
var initial_whale_transform := Transform3D.IDENTITY
var _tow_whale_heading := Vector3.ZERO
var _escape_warning_shown := false
var harpoon_water_splash_cue: Node3D
var harpoon_splash_disc: MeshInstance3D
var harpoon_splash_droplets: Array[MeshInstance3D] = []
var harpoon_splash_remaining := 0.0
var harpoon_hit_flash_remaining := 0.0
var _last_harpoon_miss_position := Vector3.ZERO
var route_exit_prompt: Label3D

var _gray_material: StandardMaterial3D
var _dark_material: StandardMaterial3D
var _wood_material: StandardMaterial3D
var _wood_floor_material: StandardMaterial3D
var _rope_art_material: StandardMaterial3D
var _whale_art_material: StandardMaterial3D
var _crew_cloth_material: StandardMaterial3D
var _spout_art_texture: Texture2D
var _sea_material: StandardMaterial3D
var _whale_material: StandardMaterial3D
var _exhausted_whale_material: StandardMaterial3D
var _tow_line_material: StandardMaterial3D
var _escape_warning_material: StandardMaterial3D
var _harpoon_hit_material: StandardMaterial3D
var _harpoon_miss_material: StandardMaterial3D
var _spout_art_clock := 0.0
var _spout_cue_scale_factor := 1.0
const SPOUT_ART_BASE_POSITION := Vector3(-0.15, 1.05, 0.0)


func _ready() -> void:
	_gray_material = _make_material(Color("#8b8983"))
	_dark_material = _make_material(Color("#666762"))
	_sea_material = _make_material(Color("#596b70"))
	_whale_material = _make_material(Color("#535b5a"))
	_escape_warning_material = _make_material(Color("#d4a248"))
	_harpoon_hit_material = _make_material(Color("#eee2bc"))
	_harpoon_miss_material = _make_material(Color("#c8d9d9"))
	if lookdev_art_enabled:
		_configure_lookdev_art_materials()
	_build_world()
	_build_boat()
	_build_whale_placeholder()
	_build_harpoon_feedback()
	_build_route_exit_prompt()
	_exhausted_whale_material = _make_material(Color("#a39f94"))
	initial_boat_transform = boat_root.transform
	var initial_whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if initial_whale != null:
		initial_whale_transform = initial_whale.transform
	hunt_flow = get_node_or_null("HuntFlow")
	if hunt_flow != null:
		hunt_flow.active_call_issued.connect(_on_active_call_issued)
		hunt_flow.phase_changed.connect(_on_hunt_phase_changed)
		hunt_flow.whale_behavior_changed.connect(_on_whale_behavior_changed)
		hunt_flow.whale_telegraph_changed.connect(_on_whale_telegraph_changed)
		hunt_flow.harpoon_result.connect(_on_harpoon_result)
		hunt_flow.player_action_requested.connect(_on_player_action_requested)
		hunt_flow.outcome_requested.connect(_on_hunt_outcome_requested)
		call_deferred("_confirm_initial_whale_sighting")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _configure_lookdev_art_materials() -> void:
	var ocean := load("res://assets/whaleboat/textures/runtime/ocean-albedo-pixel.png") as Texture2D
	var oak := load("res://assets/whaleboat/textures/runtime/weathered-oak-albedo-pixel.png") as Texture2D
	var hemp := load("res://assets/whaleboat/textures/runtime/hemp-rope-albedo-pixel.png") as Texture2D
	var whale_skin := load("res://assets/whaleboat/textures/runtime/whale-skin-albedo-pixel.png") as Texture2D
	var wool := load("res://assets/whaleboat/textures/runtime/wool-coat-albedo-pixel.png") as Texture2D
	_spout_art_texture = load("res://assets/whaleboat/textures/runtime/spout-splash-vfx-pixel.png") as Texture2D
	if ocean == null or oak == null or hemp == null or whale_skin == null or wool == null or _spout_art_texture == null:
		push_error("Whaleboat look-dev textures are missing; keeping graybox materials.")
		lookdev_art_enabled = false
		return
	_sea_material.albedo_texture = ocean
	_sea_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_sea_material.uv1_scale = Vector3(28.0, 28.0, 1.0)
	_wood_material = _make_textured_material(oak, Color("#c0ae91"), 3.0)
	_wood_floor_material = _make_textured_material(oak, Color("#8f806a"), 2.4)
	_rope_art_material = _make_textured_material(hemp, Color("#c4ad84"), 1.0)
	_whale_art_material = _make_material(Color("#a6aca8"))
	_whale_art_material.albedo_texture = whale_skin
	_whale_art_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_whale_art_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_whale_material = _whale_art_material
	_crew_cloth_material = _make_textured_material(wool, Color("#c0c0b9"), 2.0)


func _make_textured_material(texture: Texture2D, tint: Color, scale_value: float) -> StandardMaterial3D:
	var material := _make_material(tint)
	material.albedo_texture = texture
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3.ONE * scale_value
	return material


func _confirm_initial_whale_sighting() -> void:
	if hunt_flow != null and hunt_flow.get("phase") == 0:
		hunt_flow.call("confirm_sighting")


func _process(delta: float) -> void:
	if hunt_flow != null and hunt_flow.get("paused"):
		return
	_tick_harpoon_feedback(delta)
	_tick_cut_line_cue(delta)
	_tick_spout_art(delta)
	_update_crew_brace_pose(delta)
	var turn_input := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	apply_boat_turn(turn_input, delta)
	_apply_graybox_drive(delta)
	_advance_whale_approach_motion(delta)
	_advance_whale_tow_motion(delta)
	_apply_tow_line(delta)
	_update_tow_line(turn_input)
	_resolve_tow_outcomes(turn_input)


func _unhandled_input(event: InputEvent) -> void:
	if (
		route_exit_prompt != null
		and route_exit_prompt.visible
		and event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode in [KEY_ENTER, KEY_KP_ENTER]
	):
		_return_to_canonical_route()
		return
	if hunt_flow != null:
		hunt_flow.call("handle_input", event)
	if (
		event is InputEventMouseMotion
		and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		and (hunt_flow == null or not hunt_flow.get("paused"))
	):
		apply_look_delta(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = (
			Input.MOUSE_MODE_VISIBLE
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
			else Input.MOUSE_MODE_CAPTURED
		)


## Graybox-only input helper; sensitivity is a provisional test value.
func apply_look_delta(relative_pixels: Vector2) -> void:
	if camera_yaw == null or camera_pitch == null:
		return
	var yaw_limit := deg_to_rad(LOOK_YAW_LIMIT_DEGREES)
	var pitch_limit := deg_to_rad(LOOK_PITCH_LIMIT_DEGREES)
	camera_yaw.rotation.y = clampf(
		camera_yaw.rotation.y - relative_pixels.x * GRAYBOX_MOUSE_SENSITIVITY,
		-yaw_limit,
		yaw_limit
	)
	camera_pitch.rotation.x = clampf(
		camera_pitch.rotation.x - relative_pixels.y * GRAYBOX_MOUSE_SENSITIVITY,
		-pitch_limit,
		pitch_limit
	)


## Temporary graybox propulsion driven by the flow's phase-specific input axis.
func _apply_graybox_drive(delta: float) -> void:
	if boat_root == null or hunt_flow == null:
		return
	var row_axis := float(hunt_flow.call("get_row_axis"))
	if row_axis > 0.0:
		boat_speed_mps = minf(
			boat_speed_mps + GRAYBOX_ROW_ACCELERATION_MPS2 * delta,
			GRAYBOX_MAX_FORWARD_SPEED_MPS
		)
	elif row_axis < 0.0:
		boat_speed_mps = maxf(
			boat_speed_mps - GRAYBOX_ROW_ACCELERATION_MPS2 * delta,
			-GRAYBOX_MAX_REVERSE_SPEED_MPS
		)
	else:
		boat_speed_mps = move_toward(boat_speed_mps, 0.0, GRAYBOX_COAST_DRAG_MPS2 * delta)
	boat_root.translate_object_local(Vector3(0.0, 0.0, -boat_speed_mps * delta))


## Graybox-only turn speed; final handling/tuning belongs to the gameplay pass.
func apply_boat_turn(axis: float, delta: float) -> void:
	if boat_root == null or is_zero_approx(axis):
		return
	boat_root.rotate_y(-axis * deg_to_rad(GRAYBOX_TURN_RATE_DEGREES_PER_SECOND) * delta)


func _build_world() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#a9b3b1")
	var world_environment := WorldEnvironment.new()
	world_environment.name = "GrayboxWorldEnvironment"
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "GrayboxKeyLight"
	sun.rotation_degrees = Vector3(-42.0, -25.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)

	var sea := MeshInstance3D.new()
	sea.name = "SeaPlanePlaceholder"
	var sea_mesh := PlaneMesh.new()
	sea_mesh.size = Vector2(400.0, 400.0)
	sea.mesh = sea_mesh
	sea.material_override = _sea_material
	sea.position.y = -0.25
	add_child(sea)


func _build_boat() -> void:
	boat_root = Node3D.new()
	boat_root.name = "WhaleboatGraybox"
	boat_root.set_meta("hull_profile", "double-ended tapered stations; provisional graybox, not measured")
	add_child(boat_root)
	var hull_surface_material := _wood_material if lookdev_art_enabled else _gray_material
	var hull_floor_material := _wood_floor_material if lookdev_art_enabled else _dark_material

	for index in range(HULL_STATIONS.size() - 1):
		var station_a: Vector2 = HULL_STATIONS[index]
		var station_b: Vector2 = HULL_STATIONS[index + 1]
		var z_length := station_b.x - station_a.x
		var z_mid := (station_a.x + station_b.x) * 0.5
		var average_half_width := (station_a.y + station_b.y) * 0.5
		var floor_size := Vector3(station_a.y + station_b.y - 0.1, 0.18, z_length + 0.02)
		var floor_position := Vector3(0.0, 0.34, z_mid)
		var floor := _add_box(
			boat_root,
			"HullFloorBlockout_%02d" % index,
			floor_size,
			floor_position,
			hull_floor_material
		)
		floor.set_meta("dimension_status", "tapered segment derived from assumed hull stations")
		_add_box_collision(boat_root, "HullFloorCollision_%02d" % index, floor_size, floor_position)

		for side in [-1.0, 1.0]:
			var side_angle: float = atan2(float(side) * (station_b.y - station_a.y), z_length)
			var side_x: float = float(side) * average_half_width
			var side_position := Vector3(side_x, 0.64, z_mid)
			var side_size := Vector3(0.12, 0.42, z_length + 0.02)
			var side_name := "port" if side < 0.0 else "starboard"
			var shell := _add_box(
				boat_root,
				"HullSideBlockout_%s_%02d" % [side_name, index],
				side_size,
				side_position,
				hull_surface_material,
				side_angle
			)
			shell.set_meta("dimension_status", "tapered segment derived from assumed hull stations")
			var rail_size := Vector3(0.16, 0.1, z_length + 0.02)
			_add_box(
				boat_root,
				"GunwaleBlockout_%s_%02d" % [side_name, index],
				rail_size,
				Vector3(side_x, 0.9, z_mid),
				hull_surface_material,
				side_angle
			)
			var collision_size := Vector3(0.16, 0.52, z_length + 0.02)
			var collision_position := Vector3(side_x, 0.69, z_mid)
			_add_box_collision(
				boat_root,
				"GunwaleCollision_%s_%02d" % [side_name, index],
				collision_size,
				collision_position,
				side_angle
			)

	var stem_size := Vector3(0.18, 0.42, 0.2)
	var bow_position := Vector3(0.0, 0.62, -ASSUMED_BOAT_LENGTH_M * 0.5 + 0.06)
	_add_box(boat_root, "BowStemBlockout", stem_size, bow_position, hull_surface_material)
	_add_box_collision(boat_root, "BowStemCollision", stem_size, bow_position)
	var stern_position := Vector3(0.0, 0.62, ASSUMED_BOAT_LENGTH_M * 0.5 - 0.06)
	_add_box(boat_root, "SternStemBlockout", stem_size, stern_position, hull_surface_material)
	_add_box_collision(boat_root, "SternStemCollision", stem_size, stern_position)

	for index in range(4):
		var z_position := -2.1 + float(index) * 1.15
		var thwart_width := maxf(0.2, _half_width_at(z_position) * 2.0 - 0.18)
		var thwart_size := Vector3(thwart_width, 0.12, 0.18)
		var thwart_position := Vector3(0.0, ASSUMED_THWART_HEIGHT_M, z_position)
		var thwart := _add_box(
			boat_root,
			"ThwartPlaceholder_%02d" % index,
			thwart_size,
			thwart_position,
			hull_surface_material
		)
		if index == 2:
			thwart_reference = thwart
		thwart.set_meta("dimension_status", "seat width follows assumed local hull station")
		_add_box_collision(boat_root, "ThwartCollision_%02d" % index, thwart_size, thwart_position)

	_build_crew_placeholders()
	if lookdev_art_enabled:
		_build_lookdev_oars()
	_build_camera_rig()


func _half_width_at(z_position: float) -> float:
	for index in range(HULL_STATIONS.size() - 1):
		var station_a: Vector2 = HULL_STATIONS[index]
		var station_b: Vector2 = HULL_STATIONS[index + 1]
		if z_position <= station_b.x:
			var blend := clampf((z_position - station_a.x) / (station_b.x - station_a.x), 0.0, 1.0)
			return lerpf(station_a.y, station_b.y, blend)
	return HULL_STATIONS.back().y


func _build_crew_placeholders() -> void:
	var crew_group := Node3D.new()
	crew_group.name = "CrewSilhouettePlaceholders"
	boat_root.add_child(crew_group)
	var positions := [
		Vector3(-0.36, ASSUMED_THWART_HEIGHT_M + 0.72, 0.55),
		Vector3(0.36, ASSUMED_THWART_HEIGHT_M + 0.72, 0.55),
		Vector3(-0.36, ASSUMED_THWART_HEIGHT_M + 0.72, -0.95),
		Vector3(0.36, ASSUMED_THWART_HEIGHT_M + 0.72, -0.95),
	]
	for index in range(positions.size()):
		if lookdev_art_enabled:
			if index == 2:
				_build_lookdev_crew(crew_group, positions[index])
			continue
		var crew := MeshInstance3D.new()
		crew.name = "CrewPlaceholder_%02d" % (index + 1)
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.22
		capsule.height = 1.34
		crew.mesh = capsule
		crew.material_override = _dark_material
		crew.position = positions[index]
		crew_group.add_child(crew)
		crew_pose_nodes.append(crew)
		crew.set_meta("dimension_status", "unassigned graybox silhouette; no character art or identity")


func _build_lookdev_crew(parent: Node3D, seat_position: Vector3) -> void:
	var figure := Node3D.new()
	figure.name = "AnonymousCrewLookdev"
	figure.position = seat_position
	parent.add_child(figure)
	var coat := _crew_cloth_material if lookdev_art_enabled else _make_material(Color("#42494a"))
	var coat_shadow := _make_material(Color("#303637"))
	var skin := _make_material(Color("#887b6c"))
	var torso := MeshInstance3D.new()
	torso.name = "WoolCoatSilhouette"
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.28
	torso_mesh.height = 0.94
	torso.mesh = torso_mesh
	torso.material_override = coat
	torso.position = Vector3(0.0, 1.03, 0.0)
	figure.add_child(torso)
	crew_pose_nodes.append(torso)
	var head := MeshInstance3D.new()
	head.name = "HeadSilhouette"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.18
	head_mesh.height = 0.36
	head.mesh = head_mesh
	head.material_override = skin
	head.position = Vector3(0.0, 1.61, -0.02)
	figure.add_child(head)
	var cap := MeshInstance3D.new()
	cap.name = "WoolCap"
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.18
	cap_mesh.bottom_radius = 0.22
	cap_mesh.height = 0.13
	cap.mesh = cap_mesh
	cap.material_override = coat_shadow
	cap.position = Vector3(0.0, 1.81, 0.0)
	figure.add_child(cap)
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		arm.name = "Sleeve_%s" % ("port" if side < 0 else "starboard")
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.11
		arm_mesh.height = 0.76
		arm.mesh = arm_mesh
		arm.material_override = coat
		arm.position = Vector3(side * 0.30, 1.10, -0.05)
		arm.rotation.z = side * deg_to_rad(24.0)
		figure.add_child(arm)
	figure.set_meta("lookdev_status", "single anonymous crew silhouette; not a named/canonical character")


func _build_lookdev_oars() -> void:
	for side in [-1.0, 1.0]:
		var shaft := MeshInstance3D.new()
		shaft.name = "OarShaft_%s" % ("port" if side < 0 else "starboard")
		var shaft_mesh := CylinderMesh.new()
		shaft_mesh.top_radius = 0.035
		shaft_mesh.bottom_radius = 0.045
		shaft_mesh.height = 2.25
		shaft.mesh = shaft_mesh
		shaft.material_override = _wood_material
		shaft.position = Vector3(0.0, 0.79, -1.1)
		shaft.rotation.z = PI * 0.5
		boat_root.add_child(shaft)
		var blade := MeshInstance3D.new()
		blade.name = "OarBlade_%s" % ("port" if side < 0 else "starboard")
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(0.18, 0.045, 0.48)
		blade.mesh = blade_mesh
		blade.material_override = _wood_floor_material
		blade.position = Vector3(side * 1.18, 0.77, -1.1)
		blade.rotation.y = side * deg_to_rad(10.0)
		boat_root.add_child(blade)


func _build_camera_rig() -> void:
	camera_yaw = Node3D.new()
	camera_yaw.name = "LookYaw"
	camera_yaw.position = Vector3(
		0.0,
		ASSUMED_THWART_HEIGHT_M + HELMSMAN_EYE_HEIGHT_ABOVE_THWART_M,
		HELMSMAN_CAMERA_Z_M
	)
	boat_root.add_child(camera_yaw)

	camera_pitch = Node3D.new()
	camera_pitch.name = "LookPitch"
	camera_yaw.add_child(camera_pitch)

	player_camera = Camera3D.new()
	player_camera.name = "HelmsmanFirstPersonCamera"
	player_camera.fov = HORIZONTAL_FOV_DEGREES
	player_camera.keep_aspect = Camera3D.KEEP_WIDTH
	player_camera.current = true
	camera_pitch.add_child(player_camera)
	player_camera.set_meta("fov_contract", "horizontal FOV in degrees, KEEP_WIDTH")
	player_camera.set_meta("camera_status", "prompt-defined eye offset; boat dimensions/seat spacing remain graybox assumptions")


func _build_route_exit_prompt() -> void:
	var route_bridge := get_node_or_null("/root/WhaleboatRouteBridge")
	if route_bridge == null or not bool(route_bridge.get("hunt_active")) or player_camera == null:
		return
	route_exit_prompt = Label3D.new()
	route_exit_prompt.name = "TerminalRouteReturnPrompt"
	route_exit_prompt.position = Vector3(0.0, -0.42, -3.2)
	route_exit_prompt.text = ""
	route_exit_prompt.font_size = 48
	route_exit_prompt.outline_size = 8
	route_exit_prompt.pixel_size = 0.006
	route_exit_prompt.modulate = Color("#f4ead5")
	route_exit_prompt.no_depth_test = true
	route_exit_prompt.visible = false
	player_camera.add_child(route_exit_prompt)


func _build_whale_placeholder() -> void:
	var whale := Node3D.new()
	whale.name = "WhaleSilhouettePlaceholder"
	whale.position = Vector3(0.0, 0.35, -24.0)
	add_child(whale)

	whale_body_placeholder = MeshInstance3D.new()
	whale_body_placeholder.name = "BodyBlockout"
	var body := whale_body_placeholder
	if lookdev_art_enabled:
		body.mesh = _build_sperm_whale_lookdev_mesh()
		body.scale = Vector3.ONE
		body.material_override = _whale_art_material
	else:
		var body_mesh := SphereMesh.new()
		body_mesh.radius = 1.0
		body_mesh.height = 1.6
		body.mesh = body_mesh
		body.scale = Vector3(2.4, 0.8, 0.9)
	if not lookdev_art_enabled:
		body.material_override = _whale_material
	whale.add_child(body)

	var tail := _add_box(
		whale,
		"TailFlukeBlockout",
		Vector3(1.25, 0.12, 0.52),
		Vector3(2.25, 0.05, 0.0),
		_whale_material
	)
	tail.rotation.z = deg_to_rad(-10.0)
	spout_placeholder = _add_box(
		whale,
		"SpoutTelegraphPlaceholder",
		Vector3(0.22, 1.15, 0.22),
		Vector3(-0.15, 1.05, 0.0),
		_gray_material
	)
	spout_placeholder.visible = false
	spout_placeholder.set_meta("status", "event-driven graybox cue; retained outside look-dev art mode")
	if lookdev_art_enabled and _spout_art_texture != null:
		spout_art_sprite = Sprite3D.new()
		spout_art_sprite.name = "SpoutSplashArt"
		spout_art_sprite.texture = _spout_art_texture
		spout_art_sprite.position = SPOUT_ART_BASE_POSITION
		spout_art_sprite.pixel_size = 0.0028
		spout_art_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spout_art_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		spout_art_sprite.shaded = false
		spout_art_sprite.visible = false
		whale.add_child(spout_art_sprite)
	whale.set_meta("spout_art_status", "single alpha sprite is event-driven; graybox cue remains default in gameplay scene")
	whale.set_meta("dimension_status", "placeholder placement for sightline review; target bounds are provisional")
	whale.set_meta("occlusion_contract", "opaque 3D meshes use Godot depth-buffer occlusion")

	var interaction_mask := Area3D.new()
	interaction_mask.name = "WhaleAimInteractionMask"
	interaction_mask.collision_layer = 2
	interaction_mask.collision_mask = 0
	interaction_mask.monitoring = false
	whale.add_child(interaction_mask)
	var target_shape := CollisionShape3D.new()
	target_shape.name = "ProvisionalAimBounds"
	var target_box := BoxShape3D.new()
	target_box.size = Vector3(4.8, 1.28, 1.8)
	target_shape.shape = target_box
	interaction_mask.add_child(target_shape)
	interaction_mask.set_meta("mask_status", "provisional broadphase for future harpoon ray query; validate against final whale silhouette")

	tow_line_placeholder = MeshInstance3D.new()
	tow_line_placeholder.name = "TowLinePlaceholder"
	var line_mesh := BoxMesh.new()
	line_mesh.size = Vector3(0.035, 0.035, 1.0)
	tow_line_placeholder.mesh = line_mesh
	_tow_line_material = _rope_art_material if lookdev_art_enabled else _make_material(Color("#d3c8a7"))
	tow_line_placeholder.material_override = _tow_line_material
	tow_line_placeholder.visible = false
	tow_line_placeholder.set_meta("status", "visual-only tow placeholder; endpoints/thickness are not production measurements")
	add_child(tow_line_placeholder)
	for index in 2:
		var broken_segment := MeshInstance3D.new()
		broken_segment.name = "SnappedLineSegment_%d" % index
		broken_segment.mesh = line_mesh
		broken_segment.material_override = _rope_art_material if lookdev_art_enabled else _make_material(Color("#d3c8a7"))
		broken_segment.visible = false
		add_child(broken_segment)
		snapped_line_segments.append(broken_segment)
		var cut_end := MeshInstance3D.new()
		cut_end.name = "CutLineEnd_%d" % index
		cut_end.mesh = line_mesh
		cut_end.material_override = _rope_art_material if lookdev_art_enabled else _make_material(Color("#e3bd72"))
		cut_end.visible = false
		add_child(cut_end)
		cut_line_end_segments.append(cut_end)


func _build_sperm_whale_lookdev_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stations := [
		Vector3(-2.4, 0.36, 0.66), Vector3(-2.0, 0.48, 0.78),
		Vector3(-1.35, 0.52, 0.78), Vector3(-0.6, 0.45, 0.68),
		Vector3(0.2, 0.36, 0.54), Vector3(1.0, 0.27, 0.38),
		Vector3(1.75, 0.16, 0.23), Vector3(2.28, 0.06, 0.10),
	]
	const SIDES := 12
	for ring in range(stations.size() - 1):
		for side in range(SIDES):
			var a0 := TAU * float(side) / SIDES
			var a1 := TAU * float(side + 1) / SIDES
			var p00 := _whale_ring_point(stations[ring], a0)
			var p01 := _whale_ring_point(stations[ring], a1)
			var p10 := _whale_ring_point(stations[ring + 1], a0)
			var p11 := _whale_ring_point(stations[ring + 1], a1)
			surface.set_uv(Vector2(float(ring) / (stations.size() - 1), float(side) / SIDES))
			surface.add_vertex(p00)
			surface.set_uv(Vector2(float(ring) / (stations.size() - 1), float(side + 1) / SIDES))
			surface.add_vertex(p01)
			surface.set_uv(Vector2(float(ring + 1) / (stations.size() - 1), float(side + 1) / SIDES))
			surface.add_vertex(p11)
			surface.set_uv(Vector2(float(ring) / (stations.size() - 1), float(side) / SIDES))
			surface.add_vertex(p00)
			surface.set_uv(Vector2(float(ring + 1) / (stations.size() - 1), float(side + 1) / SIDES))
			surface.add_vertex(p11)
			surface.set_uv(Vector2(float(ring + 1) / (stations.size() - 1), float(side) / SIDES))
			surface.add_vertex(p10)
	surface.generate_normals()
	return surface.commit() as ArrayMesh


func _whale_ring_point(station: Vector3, angle: float) -> Vector3:
	return Vector3(station.x, cos(angle) * station.y - 0.10, sin(angle) * station.z)


func _build_harpoon_feedback() -> void:
	harpoon_water_splash_cue = Node3D.new()
	harpoon_water_splash_cue.name = "HarpoonWaterSplashCue"
	harpoon_water_splash_cue.visible = false
	add_child(harpoon_water_splash_cue)

	harpoon_splash_disc = MeshInstance3D.new()
	harpoon_splash_disc.name = "ImpactRing"
	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = 0.42
	disc_mesh.bottom_radius = 0.42
	disc_mesh.height = 0.035
	disc_mesh.radial_segments = 16
	harpoon_splash_disc.mesh = disc_mesh
	harpoon_splash_disc.material_override = _harpoon_miss_material
	harpoon_splash_disc.position.y = 0.045
	harpoon_water_splash_cue.add_child(harpoon_splash_disc)

	for index in 3:
		var droplet := MeshInstance3D.new()
		droplet.name = "SprayDroplet_%d" % index
		var droplet_mesh := SphereMesh.new()
		droplet_mesh.radius = 0.1
		droplet_mesh.height = 0.26
		droplet.mesh = droplet_mesh
		droplet.material_override = _harpoon_miss_material
		droplet.position = Vector3((float(index) - 1.0) * 0.2, 0.12, -0.08 if index % 2 == 0 else 0.08)
		harpoon_water_splash_cue.add_child(droplet)
		harpoon_splash_droplets.append(droplet)


func _play_harpoon_splash(world_position: Vector3, hit: bool) -> void:
	if harpoon_water_splash_cue == null:
		return
	harpoon_water_splash_cue.global_position = Vector3(world_position.x, 0.025, world_position.z)
	harpoon_water_splash_cue.visible = true
	harpoon_splash_remaining = 0.62
	harpoon_splash_disc.material_override = _harpoon_hit_material if hit else _harpoon_miss_material
	for droplet in harpoon_splash_droplets:
		droplet.material_override = _harpoon_hit_material if hit else _harpoon_miss_material
	harpoon_splash_disc.scale = Vector3.ONE * 0.35


func _tick_harpoon_feedback(delta: float) -> void:
	if harpoon_splash_remaining > 0.0:
		harpoon_splash_remaining = maxf(0.0, harpoon_splash_remaining - delta)
		var progress := 1.0 - harpoon_splash_remaining / 0.62
		harpoon_splash_disc.scale = Vector3.ONE * lerpf(0.35, 1.5, progress)
		for index in range(harpoon_splash_droplets.size()):
			var droplet := harpoon_splash_droplets[index]
			droplet.position.y = 0.12 + sin(progress * PI) * (0.28 + float(index % 2) * 0.08)
			droplet.scale = Vector3.ONE * (1.0 - progress * 0.65)
		if harpoon_splash_remaining <= 0.0:
			harpoon_water_splash_cue.visible = false
	if harpoon_hit_flash_remaining > 0.0:
		harpoon_hit_flash_remaining = maxf(0.0, harpoon_hit_flash_remaining - delta)
		if harpoon_hit_flash_remaining <= 0.0 and whale_body_placeholder != null:
			whale_body_placeholder.material_override = _whale_material


func _on_harpoon_result(hit: bool) -> void:
	if hit:
		var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
		if whale != null:
			_play_harpoon_splash(whale.global_position, true)
		if whale_body_placeholder != null:
			whale_body_placeholder.material_override = _harpoon_hit_material
			harpoon_hit_flash_remaining = 0.3
	else:
		_play_harpoon_splash(_last_harpoon_miss_position, false)


func _on_whale_behavior_changed(behavior: int) -> void:
	if behavior != 1: # Turn is behavior, not an active call.
		return
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null or boat_root == null:
		return
	var away := whale.global_position - boat_root.global_position
	away.y = 0.0
	if away.length_squared() <= 0.0001:
		return
	away = away.normalized()
	# Whale blockout faces local -X; orient that axis away from the boat.
	whale.rotation.y = atan2(away.z, -away.x)


func _set_spout_cue(show_cue: bool, scale_factor: float = 1.0, escape_warning: bool = false) -> void:
	_spout_cue_scale_factor = scale_factor
	if spout_placeholder != null:
		spout_placeholder.visible = show_cue and not lookdev_art_enabled
		spout_placeholder.scale = Vector3.ONE * scale_factor
		spout_placeholder.material_override = _escape_warning_material if escape_warning else _gray_material
	if spout_art_sprite != null:
		spout_art_sprite.visible = show_cue and lookdev_art_enabled
		spout_art_sprite.scale = Vector3.ONE * scale_factor
		spout_art_sprite.modulate = Color("#d09e57") if escape_warning else Color.WHITE
		if not show_cue:
			spout_art_sprite.position = SPOUT_ART_BASE_POSITION
			spout_art_sprite.modulate.a = 1.0


func _tick_spout_art(delta: float) -> void:
	if spout_art_sprite == null or not spout_art_sprite.visible:
		return
	_spout_art_clock += delta
	var pulse := 1.0 + sin(_spout_art_clock * 3.0) * 0.045
	spout_art_sprite.scale = Vector3.ONE * _spout_cue_scale_factor * pulse
	spout_art_sprite.position = SPOUT_ART_BASE_POSITION + Vector3(0.0, sin(_spout_art_clock * 1.7) * 0.07, 0.0)
	spout_art_sprite.modulate.a = 0.82 + sin(_spout_art_clock * 2.4) * 0.12


func _on_whale_telegraph_changed(telegraph: StringName) -> void:
	match telegraph:
		&"surface_warning", &"dive_warning":
			if spout_placeholder != null:
				# A brief water cue previews both surfacing and a missed-window dive.
				_set_spout_cue(true, 0.72)
		&"exhaustion_warning":
			if whale_body_placeholder != null:
				whale_body_placeholder.rotation.z = deg_to_rad(8.0)
		&"escape_warning":
			if spout_placeholder != null:
				_set_spout_cue(true, 1.35, true)


func _on_hunt_outcome_requested(outcome: int) -> void:
	if tow_line_placeholder != null:
		tow_line_placeholder.visible = outcome == 3 # Towed retains a visible tether.
	for segment in snapped_line_segments:
		segment.visible = false
	if outcome == 2:
		_show_snapped_line()
	elif outcome == 3:
		_update_tow_line()
	match outcome:
		0: # Catch
			if whale_body_placeholder != null:
				whale_body_placeholder.visible = true
				whale_body_placeholder.material_override = _exhausted_whale_material
		1: # Cut: brief endpoint remnants, distinct from a mid-line snap.
			_show_cut_line_cue()
		2: # Snapped: the line breaks at its midpoint.
			pass
		3: # Towed
			pass
		4: # Capsized: visible blockout pose, no overlay.
			if boat_root != null:
				boat_root.rotation.z = PI * 0.5
		5: # Escaped
			if whale_body_placeholder != null:
				whale_body_placeholder.visible = false
			if spout_placeholder != null:
				_set_spout_cue(false)
	if route_exit_prompt != null:
		route_exit_prompt.text = "JACHT AFGEROND\n%s\nEnter: terug naar het dek" % _outcome_label(outcome)
		route_exit_prompt.visible = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _outcome_label(outcome: int) -> String:
	var labels := ["Gevangen", "Lijn gekapt", "Lijn gebroken", "Meegesleept", "Gekapseisd", "Ontsnapt"]
	return labels[outcome] if outcome >= 0 and outcome < labels.size() else "Afgerond"


func _return_to_canonical_route() -> void:
	var route_bridge := get_node_or_null("/root/WhaleboatRouteBridge")
	if route_bridge == null or not bool(route_bridge.get("hunt_active")) or hunt_flow == null:
		return
	var outcome := int(hunt_flow.get("last_outcome"))
	var result: int = route_bridge.call("finish_hunt", _outcome_slug(outcome))
	if result != OK:
		push_error("Could not return to the Pequod route (error %d)." % result)


func _outcome_slug(outcome: int) -> String:
	var slugs := ["catch", "cut", "snapped", "towed", "capsized", "escaped"]
	return slugs[outcome] if outcome >= 0 and outcome < slugs.size() else ""


func _on_player_action_requested(action: StringName, _value: Variant) -> void:
	if action == &"harpoon_attempt":
		_resolve_harpoon_attempt()


func _resolve_harpoon_attempt() -> void:
	if player_camera == null or hunt_flow == null:
		return
	var origin := player_camera.global_position
	var direction := -player_camera.global_transform.basis.z.normalized()
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * player_camera.far, 3)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var aim_target := get_node_or_null("WhaleSilhouettePlaceholder/WhaleAimInteractionMask")
	var harpoon_hit: bool = hit.get("collider") == aim_target
	if not harpoon_hit:
		_last_harpoon_miss_position = _water_point_along_ray(origin, direction)
	hunt_flow.call("resolve_harpoon_attempt", harpoon_hit)


func _water_point_along_ray(origin: Vector3, direction: Vector3) -> Vector3:
	const WATER_CUE_HEIGHT := 0.035
	if absf(direction.y) > 0.01:
		var distance_to_water := (WATER_CUE_HEIGHT - origin.y) / direction.y
		if distance_to_water > 0.0:
			return origin + direction * minf(distance_to_water, player_camera.far)
	var fallback := origin + direction * minf(24.0, player_camera.far)
	fallback.y = WATER_CUE_HEIGHT
	return fallback


func _on_active_call_issued(active_call: int) -> void:
	match active_call:
		0: # Spout
			if spout_placeholder != null:
				_set_spout_cue(true)
		1: # Sound
			if whale_body_placeholder != null:
				whale_body_placeholder.visible = false
			if spout_placeholder != null:
				_set_spout_cue(false)
		2: # Tow
			if whale_body_placeholder != null:
				whale_body_placeholder.material_override = _harpoon_hit_material if harpoon_hit_flash_remaining > 0.0 else _whale_material
				whale_body_placeholder.rotation.z = 0.0
			tow_line_tension = 0.0
			tow_line_paid_out_m = _distance_from_tow_anchor_to_whale()
			var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
			if whale != null and boat_root != null:
				_tow_whale_heading = whale.global_position - boat_root.global_position
				_tow_whale_heading.y = 0.0
				_tow_whale_heading = _tow_whale_heading.normalized()
			if tow_line_placeholder != null:
				tow_line_placeholder.visible = true
		3: # Exhausted
			# Temporary world-space material/pose cue; no HUD or subtitle is added.
			if whale_body_placeholder != null:
				whale_body_placeholder.visible = true
				whale_body_placeholder.material_override = _exhausted_whale_material
				whale_body_placeholder.rotation.z = deg_to_rad(14.0)


func _on_hunt_phase_changed(_previous_phase: int, current_phase: int) -> void:
	match current_phase:
		0: # Observing / retry reset
			_escape_warning_shown = false
			harpoon_splash_remaining = 0.0
			harpoon_hit_flash_remaining = 0.0
			harpoon_water_splash_cue.visible = false
			whale_body_placeholder.visible = true
			whale_body_placeholder.material_override = _whale_material
			_set_spout_cue(false)
			tow_line_placeholder.visible = false
			for segment in snapped_line_segments:
				segment.visible = false
			for segment in cut_line_end_segments:
				segment.visible = false
			cut_line_cue_remaining = 0.0
			if _previous_phase == 6 and boat_root != null:
				boat_root.transform = initial_boat_transform
				boat_speed_mps = 0.0
				tow_line_paid_out_m = 0.0
				tow_line_tension = 0.0
				camera_yaw.rotation.y = 0.0
				camera_pitch.rotation.x = 0.0
				var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
				if whale != null:
					whale.transform = initial_whale_transform
				_tow_whale_heading = Vector3.ZERO
				_set_spout_cue(false)
		1: # Approach
			whale_body_placeholder.visible = true
		2: # Sounding
			whale_body_placeholder.visible = false
			_set_spout_cue(false)
		3: # Harpoon window / resurfaced
			whale_body_placeholder.visible = true
			_set_spout_cue(false)
		4, 5: # Tow / Exhausted
			tow_line_placeholder.visible = true
		6: # Resolution
			tow_line_placeholder.visible = false


func _tow_anchor_world_position() -> Vector3:
	if boat_root == null:
		return global_position
	return boat_root.to_global(Vector3(0.0, 0.72, -ASSUMED_BOAT_LENGTH_M * 0.5))


func _distance_from_tow_anchor_to_whale() -> float:
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null:
		return 0.0
	return _tow_anchor_world_position().distance_to(whale.global_position)


func _show_snapped_line() -> void:
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null or snapped_line_segments.size() != 2:
		return
	var start := _tow_anchor_world_position()
	var finish := whale.global_position
	var spans := [Vector2(0.0, 0.38), Vector2(0.62, 1.0)]
	for index in range(snapped_line_segments.size()):
		var span: Vector2 = spans[index]
		var segment_start := start.lerp(finish, span.x)
		var segment_end := start.lerp(finish, span.y)
		var segment := snapped_line_segments[index]
		segment.global_position = (segment_start + segment_end) * 0.5
		segment.look_at(segment_end, Vector3.UP)
		segment.scale = Vector3(1.0, 1.0, segment_start.distance_to(segment_end))
		segment.visible = true


func _show_cut_line_cue() -> void:
	if cut_line_end_segments.size() != 2:
		return
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null:
		return
	var boat_end := _tow_anchor_world_position()
	var whale_end := whale.global_position
	var direction := whale_end - boat_end
	direction.y = 0.0
	if direction.length_squared() <= 0.0001:
		return
	direction = direction.normalized()
	var loose_length := 1.1
	var start_points := [boat_end, whale_end - direction * loose_length]
	var end_points := [boat_end + direction * loose_length, whale_end]
	for index in range(2):
		var segment := cut_line_end_segments[index]
		var start: Vector3 = start_points[index]
		var finish: Vector3 = end_points[index]
		segment.global_position = (start + finish) * 0.5
		segment.look_at(finish, Vector3.UP)
		segment.scale = Vector3.ONE
		segment.scale.z = start.distance_to(finish)
		segment.visible = true
	cut_line_cue_remaining = 0.9


func _tick_cut_line_cue(delta: float) -> void:
	if cut_line_cue_remaining <= 0.0:
		return
	cut_line_cue_remaining = maxf(0.0, cut_line_cue_remaining - delta)
	if cut_line_cue_remaining <= 0.0:
		for segment in cut_line_end_segments:
			segment.visible = false


func _update_crew_brace_pose(delta: float) -> void:
	var brace_active := (
		hunt_flow != null
		and int(hunt_flow.get("phase")) == 4
		and bool(hunt_flow.get("hold_on_held"))
	)
	var target_pose := deg_to_rad(11.0) if brace_active else 0.0
	for crew in crew_pose_nodes:
		crew.rotation.x = move_toward(crew.rotation.x, target_pose, delta * 1.8)


func _advance_whale_approach_motion(delta: float) -> void:
	if hunt_flow == null or boat_root == null or delta <= 0.0:
		return
	var current_phase := int(hunt_flow.get("phase"))
	var whale_behavior := int(hunt_flow.get("whale_behavior"))
	if current_phase == 1 and whale_behavior != 1: # Approach, before the whale turns.
		return
	if current_phase not in [1, 2, 3]:
		return
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null:
		return
	var away := whale.global_position - boat_root.global_position
	away.y = 0.0
	if away.length_squared() <= 0.0001:
		return
	whale.global_position += away.normalized() * whale_drift_speed_mps * delta
	var whale_distance := whale.global_position.distance_to(boat_root.global_position)
	var escape_warning_distance := maxf(0.0, whale_escape_range_m - whale_escape_warning_margin_m)
	if whale_distance >= escape_warning_distance and not _escape_warning_shown:
		_escape_warning_shown = true
		hunt_flow.call("announce_world_telegraph", &"escape_warning")
	if whale_distance >= whale_escape_range_m:
		hunt_flow.call("request_outcome", 5) # Escaped after its visible range warning.


func _resolve_tow_outcomes(turn_input: float) -> void:
	if hunt_flow == null or int(hunt_flow.get("phase")) != 4:
		return
	if tow_line_tension >= capsize_tension_threshold and not bool(hunt_flow.get("hold_on_held")) and not is_zero_approx(turn_input):
		boat_root.rotation.z = PI * 0.5
		hunt_flow.call("request_outcome", 4) # Capsized under loaded, unbraced turn.
		return
	if tow_line_tension >= line_snap_tension_threshold:
		hunt_flow.call("request_outcome", 2) # Snapped after sustained line strain.
		return
	if tow_line_paid_out_m >= max_paid_out_line_m:
		hunt_flow.call("request_outcome", 3) # The whale has towed the line to its graybox limit.


func _advance_whale_tow_motion(delta: float) -> void:
	if hunt_flow == null or hunt_flow.get("phase") != 4 or delta <= 0.0:
		return
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null or _tow_whale_heading.length_squared() <= 0.0001:
		return
	var speed := float(hunt_flow.call("get_whale_tow_speed_mps"))
	whale.global_position += _tow_whale_heading * speed * delta


func _apply_tow_line(delta: float) -> void:
	if hunt_flow == null or hunt_flow.get("phase") != 4:
		return
	var line_axis := float(hunt_flow.call("get_line_axis"))
	var hold_brace := bool(hunt_flow.get("hold_on_held"))
	var whale_speed := float(hunt_flow.call("get_whale_tow_speed_mps"))
	var speed_load := whale_speed / maxf(0.01, float(hunt_flow.get("whale_tow_speed_mps")))
	var tension_delta := GRAYBOX_TOW_TENSION_BUILD_PER_SECOND * speed_load
	tension_delta += maxf(0.0, line_axis) * GRAYBOX_REEL_TENSION_BUILD_PER_SECOND
	tension_delta -= maxf(0.0, -line_axis) * GRAYBOX_PAYOUT_TENSION_RELIEF_PER_SECOND
	if hold_brace:
		tension_delta -= GRAYBOX_HOLD_TENSION_RELIEF_PER_SECOND
	tow_line_tension = clampf(tow_line_tension + tension_delta * delta, 0.0, 1.0)
	tow_line_paid_out_m = maxf(
		0.0,
		tow_line_paid_out_m - line_axis * GRAYBOX_LINE_REEL_RATE_MPS * delta
	)
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null or boat_root == null:
		return
	var anchor := _tow_anchor_world_position()
	var toward_whale := whale.global_position - anchor
	toward_whale.y = 0.0
	var actual_distance := toward_whale.length()
	if actual_distance > tow_line_paid_out_m and actual_distance > 0.001:
		boat_root.global_position += toward_whale.normalized() * (actual_distance - tow_line_paid_out_m)


func _update_tow_line(turn_input: float = 0.0) -> void:
	if tow_line_placeholder == null or not tow_line_placeholder.visible:
		return
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if boat_root == null or whale == null:
		return
	var start := boat_root.to_global(Vector3(0.0, 0.72, -ASSUMED_BOAT_LENGTH_M * 0.5))
	var finish := whale.global_position
	var distance := start.distance_to(finish)
	if distance <= 0.01:
		return
	tow_line_placeholder.global_position = (start + finish) * 0.5
	tow_line_placeholder.look_at(finish, Vector3.UP)
	var tension_warning := clampf(
		tow_line_tension / maxf(0.01, line_snap_tension_threshold * line_strain_warning_fraction),
		0.0,
		1.0
	)
	var limit_warning_start := maxf(0.0, max_paid_out_line_m - line_limit_warning_margin_m)
	var line_limit_warning := inverse_lerp(limit_warning_start, max_paid_out_line_m, tow_line_paid_out_m)
	var warning_strength := maxf(tension_warning, line_limit_warning)
	var pulse := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) * 0.012)
	var warm_color := Color("#d3c8a7").lerp(Color("#e9a13a"), warning_strength)
	var urgent_color := warm_color.lerp(Color("#bd4035"), clampf(tension_warning * 0.7 + line_limit_warning * 0.45, 0.0, 1.0))
	tow_line_placeholder.scale = Vector3.ONE
	tow_line_placeholder.scale.x = lerpf(1.0, 2.2, tow_line_tension) + warning_strength * pulse * 0.35
	tow_line_placeholder.scale.y = lerpf(1.0, 2.2, tow_line_tension) + warning_strength * pulse * 0.35
	if _tow_line_material != null:
		_tow_line_material.albedo_color = urgent_color.lerp(Color.WHITE, warning_strength * pulse * 0.28)
	if hunt_flow != null and int(hunt_flow.get("phase")) == 4:
		var boat_lean := tow_line_tension * deg_to_rad(5.0)
		if not bool(hunt_flow.get("hold_on_held")) and not is_zero_approx(turn_input):
			var capsize_cue_strength := clampf(
				tow_line_tension / maxf(0.01, capsize_tension_threshold),
				0.0,
				1.0
			)
			boat_lean += signf(turn_input) * deg_to_rad(12.0) * capsize_cue_strength
		boat_root.rotation.z = boat_lean


func _add_box_collision(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	position: Vector3,
	rotation_y: float = 0.0
) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	body.rotation.y = rotation_y
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	collision.name = "Shape"
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)
	body.set_meta("mask_status", "provisional collision dimensions mirror graybox mesh")
	return body


func _add_box(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	position: Vector3,
	material: StandardMaterial3D,
	rotation_y: float = 0.0
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	instance.mesh = box
	instance.material_override = material
	instance.position = position
	instance.rotation.y = rotation_y
	parent.add_child(instance)
	return instance


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
