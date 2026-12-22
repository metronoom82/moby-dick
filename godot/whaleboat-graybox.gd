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

## Temporary demo-only seat guesses, not measured art anchors. Review in Godot.
const CREW_DEMO_ANCHORS := [
	{"id": &"starbuck", "name": "Starbuck", "role": &"headsman", "station": &"aft_steering", "position": Vector3(0.0, 0.55, 2.30), "rows": false},
	{"id": &"queequeg", "name": "Queequeg", "role": &"harpooneer", "station": &"foremost_oar", "position": Vector3(0.30, 0.55, -1.85), "rows": true},
	{"id": &"unnamed_1", "name": "Crewman 1", "role": &"unnamed", "station": &"demo_rower", "position": Vector3(-0.32, 0.55, 0.68), "rows": true},
	{"id": &"unnamed_2", "name": "Crewman 2", "role": &"unnamed", "station": &"demo_rower", "position": Vector3(0.32, 0.55, -0.10), "rows": true},
	{"id": &"unnamed_3", "name": "Crewman 3", "role": &"unnamed", "station": &"demo_rower", "position": Vector3(-0.30, 0.55, -0.88), "rows": true},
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
var lookdev_crew_figures: Array[Node3D] = []
var crew_actor_nodes: Dictionary = {}
var crew_arm_pivots: Dictionary = {}
var crew_rig_data: Dictionary = {}
var crew_initial_positions: Dictionary = {}
var crew_initial_rotations: Dictionary = {}
var _crew_station_tween: Tween
var lookdev_oar_pivots: Array[Node3D] = []
var starbuck_steering_pivot: Node3D
var lookdev_wake_meshes: Array[MeshInstance3D] = []
var whale_tail_nodes: Array[MeshInstance3D] = []
var spout_water_ring: MeshInstance3D
var harpoon_stowed_art: Node3D
var harpoon_flight_art: Node3D
var harpoon_flight_start := Vector3.ZERO
var harpoon_flight_end := Vector3.ZERO
var harpoon_flight_elapsed := 0.0
var queequeg_throw_remaining := 0.0
var queequeg_throw_elapsed := 0.0
var queued_harpoon_throw := false
var queued_harpoon_throw_origin := Vector3.ZERO
var queued_harpoon_throw_destination := Vector3.ZERO
const QUEEQUEG_THROW_DURATION := 0.42
const QUEEQUEG_THROW_RELEASE_TIME := 0.105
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
var pause_world_prompt: Label3D
var help_world_prompt: Label3D

var _gray_material: StandardMaterial3D
var _dark_material: StandardMaterial3D
var _wood_material: StandardMaterial3D
var _wood_floor_material: StandardMaterial3D
var _rope_art_material: StandardMaterial3D
var _whale_art_material: StandardMaterial3D
var _whale_hit_art_material: StandardMaterial3D
var _surface_ring_material: StandardMaterial3D
var _wake_material: StandardMaterial3D
var _crew_cloth_material: StandardMaterial3D
var _harpoon_metal_material: StandardMaterial3D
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
var _lookdev_row_clock := 0.0
var _crew_idle_clock := 0.0
var _whale_art_clock := 0.0
var _whale_hit_reaction_remaining := 0.0
var _whale_terminal_roll_radians := 0.0
var _whale_turn_target_yaw := 0.0
var _whale_turning := false
var _whale_escape_active := false
var _whale_escape_elapsed := 0.0
var _whale_escape_start_position := Vector3.ZERO
var _whale_escape_direction := Vector3.ZERO
const WHALE_ESCAPE_ART_DURATION := 0.9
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
	if lookdev_art_enabled and _whale_art_material != null:
		_exhausted_whale_material = _whale_art_material.duplicate() as StandardMaterial3D
		_exhausted_whale_material.albedo_color = Color("#a4aaa5")
		_exhausted_whale_material.roughness = 1.0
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
	var harpoon_iron := load("res://assets/whaleboat/textures/runtime/harpoon-iron-albedo-pixel.png") as Texture2D
	if ocean == null or oak == null or hemp == null or whale_skin == null or wool == null or _spout_art_texture == null or harpoon_iron == null:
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
	_whale_hit_art_material = _whale_art_material.duplicate() as StandardMaterial3D
	_whale_hit_art_material.albedo_color = Color("#d1c7b5")
	_whale_hit_art_material.roughness = 0.94
	_surface_ring_material = _make_material(Color(0.57, 0.69, 0.70, 0.46))
	_surface_ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_surface_ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_surface_ring_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_wake_material = _make_material(Color(0.72, 0.80, 0.79, 0.20))
	_wake_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_wake_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_wake_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_harpoon_metal_material = _make_textured_material(harpoon_iron, Color("#b9b7ae"), 1.6)
	_harpoon_metal_material.metallic = 0.18
	_harpoon_metal_material.roughness = 0.86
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
	_tick_harpoon_throw_art(delta)
	_tick_cut_line_cue(delta)
	_tick_spout_art(delta)
	var turn_input := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	_tick_lookdev_rowing(delta, turn_input)
	_tick_whale_art_motion(delta)
	_update_crew_brace_pose(delta)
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
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_H, KEY_ESCAPE]:
		_sync_control_prompts()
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
			if lookdev_art_enabled:
				shell.visible = false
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
	var bow := _add_box(boat_root, "BowStemBlockout", stem_size, bow_position, hull_surface_material)
	bow.visible = not lookdev_art_enabled
	_add_box_collision(boat_root, "BowStemCollision", stem_size, bow_position)
	var stern_position := Vector3(0.0, 0.62, ASSUMED_BOAT_LENGTH_M * 0.5 - 0.06)
	var stern := _add_box(boat_root, "SternStemBlockout", stem_size, stern_position, hull_surface_material)
	stern.visible = not lookdev_art_enabled
	_add_box_collision(boat_root, "SternStemCollision", stem_size, stern_position)
	if lookdev_art_enabled:
		_build_lookdev_hull_skin()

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
	_build_lookdev_oars()
	_build_lookdev_steering_oar()
	if lookdev_art_enabled:
		_build_lookdev_wake()
	_build_lookdev_harpoon_prop()
	_build_camera_rig()


func _build_lookdev_hull_skin() -> void:
	var skin_material := _wood_material.duplicate() as StandardMaterial3D
	skin_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	for side in [-1.0, 1.0]:
		var side_name := "port" if side < 0.0 else "starboard"
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for index in range(HULL_STATIONS.size() - 1):
			var station_a: Vector2 = HULL_STATIONS[index]
			var station_b: Vector2 = HULL_STATIONS[index + 1]
			var low_a := Vector3(side * station_a.y * 0.16, 0.31, station_a.x)
			var high_a := Vector3(side * station_a.y, 0.91, station_a.x)
			var low_b := Vector3(side * station_b.y * 0.16, 0.31, station_b.x)
			var high_b := Vector3(side * station_b.y, 0.91, station_b.x)
			var uv_a := float(index) / float(HULL_STATIONS.size() - 1)
			var uv_b := float(index + 1) / float(HULL_STATIONS.size() - 1)
			var vertices := [low_a, high_a, high_b, low_a, high_b, low_b]
			var uvs := [Vector2(uv_a, 0.0), Vector2(uv_a, 1.0), Vector2(uv_b, 1.0), Vector2(uv_a, 0.0), Vector2(uv_b, 1.0), Vector2(uv_b, 0.0)]
			if side > 0.0:
				vertices = [low_a, high_b, high_a, low_a, low_b, high_b]
			for vertex_index in range(vertices.size()):
				surface.set_uv(uvs[vertex_index])
				surface.add_vertex(vertices[vertex_index])
		surface.generate_normals()
		var hull_panel := MeshInstance3D.new()
		hull_panel.name = "LookdevHullSkin_%s" % side_name
		hull_panel.mesh = surface.commit()
		hull_panel.material_override = skin_material
		hull_panel.set_meta("visual_only", true)
		hull_panel.set_meta("collision_contract", "underlying graybox collision remains unchanged")
		boat_root.add_child(hull_panel)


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
	crew_group.set_meta("staging_status", "AANGENOMEN temporary first-person demo anchors; not production measurements")
	boat_root.add_child(crew_group)
	for anchor: Dictionary in CREW_DEMO_ANCHORS:
		_build_demo_crew_figure(crew_group, anchor)


func _build_demo_crew_figure(parent: Node3D, anchor: Dictionary) -> void:
	var actor_id: StringName = anchor["id"]
	var figure := Node3D.new()
	figure.name = "Crew_%s" % String(actor_id)
	figure.position = anchor["position"]
	crew_initial_positions[actor_id] = figure.position
	crew_initial_rotations[actor_id] = figure.rotation
	figure.set_meta("identity", anchor["name"])
	figure.set_meta("role", anchor["role"])
	figure.set_meta("station", anchor["station"])
	figure.set_meta("anchor_status", "AANGENOMEN temporary demo anchor; review required")
	parent.add_child(figure)
	crew_actor_nodes[actor_id] = figure
	lookdev_crew_figures.append(figure)

	var coat_colors := {
		&"starbuck": Color("#303a46"),
		&"queequeg": Color("#4e5845"),
		&"unnamed_1": Color("#56564d"),
		&"unnamed_2": Color("#454c4b"),
		&"unnamed_3": Color("#5d554a"),
	}
	var coat_color: Color = coat_colors.get(actor_id, Color("#555650"))
	var coat := _make_material(coat_color)
	if lookdev_art_enabled and _crew_cloth_material != null:
		coat = _crew_cloth_material.duplicate() as StandardMaterial3D
		coat.albedo_color = coat_color
	var trouser := _make_material(coat_color.darkened(0.45))
	var skin_color := Color("#9c806b") if actor_id == &"queequeg" else Color("#ad957a")
	var skin := _make_material(skin_color)
	var dark := _make_material(Color("#282824"))

	if lookdev_art_enabled:
		_build_rigged_lookdev_crew_figure(figure, actor_id, coat, trouser, skin, dark)
		return

	var torso := MeshInstance3D.new()
	torso.name = "WoolCoatSilhouette"
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.25
	torso_mesh.height = 0.88
	torso.mesh = torso_mesh
	torso.material_override = coat
	torso.position = Vector3(0.0, 0.61, 0.015)
	figure.add_child(torso)
	crew_pose_nodes.append(torso)
	var trousers := MeshInstance3D.new()
	trousers.name = "CanvasTrousers"
	var trousers_mesh := CapsuleMesh.new()
	trousers_mesh.radius = 0.19
	trousers_mesh.height = 0.45
	trousers.mesh = trousers_mesh
	trousers.material_override = trouser
	trousers.position = Vector3(0.0, 0.22, -0.015)
	figure.add_child(trousers)
	for side in [-1.0, 1.0]:
		var thigh := MeshInstance3D.new()
		thigh.name = "SeatedThigh_%s" % ("port" if side < 0.0 else "starboard")
		var thigh_mesh := CapsuleMesh.new()
		thigh_mesh.radius = 0.12
		thigh_mesh.height = 0.50
		thigh.mesh = thigh_mesh
		thigh.material_override = trouser
		thigh.position = Vector3(side * 0.13, 0.22, -0.20)
		thigh.rotation.x = PI * 0.5
		figure.add_child(thigh)
		var shin := MeshInstance3D.new()
		shin.name = "LowerLeg_%s" % ("port" if side < 0.0 else "starboard")
		var shin_mesh := CapsuleMesh.new()
		shin_mesh.radius = 0.075
		shin_mesh.height = 0.34
		shin.mesh = shin_mesh
		shin.material_override = trouser
		shin.position = Vector3(side * 0.13, 0.08, -0.47)
		figure.add_child(shin)
		var boot := MeshInstance3D.new()
		boot.name = "DeckBoot_%s" % ("port" if side < 0.0 else "starboard")
		var boot_mesh := SphereMesh.new()
		boot_mesh.radius = 0.105
		boot.mesh = boot_mesh
		boot.material_override = dark
		boot.scale = Vector3(1.0, 0.65, 1.65)
		boot.position = Vector3(side * 0.13, 0.025, -0.62)
		figure.add_child(boot)
		var arm_pivot := Node3D.new()
		arm_pivot.name = "ArmPivot_%s" % ("port" if side < 0.0 else "starboard")
		arm_pivot.position = Vector3(side * 0.24, 0.78, -0.04)
		figure.add_child(arm_pivot)
		var arm := MeshInstance3D.new()
		arm.name = "Sleeve"
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.085
		arm_mesh.height = 0.56
		arm.mesh = arm_mesh
		arm.material_override = coat
		arm.rotation.x = PI * 0.5
		arm.position = Vector3(0.0, -0.17, -0.12)
		arm_pivot.add_child(arm)
		var hand := MeshInstance3D.new()
		hand.name = "Hand"
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.075
		hand.mesh = hand_mesh
		hand.material_override = skin
		hand.position = Vector3(0.0, -0.15, -0.43)
		arm_pivot.add_child(hand)
		crew_arm_pivots["%s_%s" % [String(actor_id), "port" if side < 0.0 else "starboard"]] = arm_pivot
	var head := MeshInstance3D.new()
	head.name = "HeadSilhouette"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.155
	head_mesh.height = 0.31
	head.mesh = head_mesh
	head.material_override = skin
	head.position = Vector3(0.0, 1.15, 0.02)
	figure.add_child(head)
	var cap := MeshInstance3D.new()
	cap.name = "WoolCap"
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.15
	cap_mesh.bottom_radius = 0.18
	cap_mesh.height = 0.12
	cap.mesh = cap_mesh
	cap.material_override = dark
	cap.position = Vector3(0.0, 1.32, 0.02)
	figure.add_child(cap)
	figure.set_meta("visual_status", "temporary primitive demo rig; production character art not approved")


func _add_crew_bone(skeleton: Skeleton3D, bone_name: String, parent_index: int, rest_origin: Vector3) -> int:
	var bone_index := skeleton.add_bone(bone_name)
	if parent_index >= 0:
		skeleton.set_bone_parent(bone_index, parent_index)
	skeleton.set_bone_rest(bone_index, Transform3D(Basis.IDENTITY, rest_origin))
	return bone_index


func _add_crew_bone_attachment(skeleton: Skeleton3D, bone_name: String, attachment_name: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.name = attachment_name
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	return attachment


func _add_crew_attachment_mesh(
	parent: Node3D,
	mesh_name: String,
	mesh: Mesh,
	material: Material,
	position: Vector3 = Vector3.ZERO,
	rotation: Vector3 = Vector3.ZERO,
	scale: Vector3 = Vector3.ONE
) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = mesh_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position
	instance.rotation = rotation
	instance.scale = scale
	parent.add_child(instance)
	return instance


func _make_painterly_tunic_mesh(actor_id: StringName) -> ArrayMesh:
	var broadness := 1.12 if actor_id == &"queequeg" else 1.0
	var rings := [
		Vector3(0.22 * broadness, -0.54, 0.145),
		Vector3(0.265 * broadness, -0.38, 0.17),
		Vector3(0.235 * broadness, -0.16, 0.15),
		Vector3(0.24 * broadness, 0.02, 0.16),
		Vector3(0.315 * broadness, 0.20, 0.175),
		Vector3(0.29 * broadness, 0.30, 0.15),
		Vector3(0.17 * broadness, 0.36, 0.125),
	]
	const RADIAL_SEGMENTS := 10
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring_index in range(rings.size() - 1):
		var lower: Vector3 = rings[ring_index]
		var upper: Vector3 = rings[ring_index + 1]
		for segment in range(RADIAL_SEGMENTS):
			var angle_a := TAU * float(segment) / float(RADIAL_SEGMENTS)
			var angle_b := TAU * float(segment + 1) / float(RADIAL_SEGMENTS)
			var a0 := Vector3(cos(angle_a) * lower.x, lower.y, sin(angle_a) * lower.z)
			var a1 := Vector3(cos(angle_b) * lower.x, lower.y, sin(angle_b) * lower.z)
			var b0 := Vector3(cos(angle_a) * upper.x, upper.y, sin(angle_a) * upper.z)
			var b1 := Vector3(cos(angle_b) * upper.x, upper.y, sin(angle_b) * upper.z)
			var shade := 0.87 + 0.055 * sin(float(segment) * 1.7 + float(ring_index) * 0.8)
			var facet_tint := Color(shade, shade * 0.985, shade * 0.95, 1.0)
			_add_painterly_triangle(surface, a0, b0, b1, Vector2(float(segment) / RADIAL_SEGMENTS, float(ring_index) / (rings.size() - 1)), Vector2(float(segment) / RADIAL_SEGMENTS, float(ring_index + 1) / (rings.size() - 1)), Vector2(float(segment + 1) / RADIAL_SEGMENTS, float(ring_index + 1) / (rings.size() - 1)), facet_tint)
			_add_painterly_triangle(surface, a0, b1, a1, Vector2(float(segment) / RADIAL_SEGMENTS, float(ring_index) / (rings.size() - 1)), Vector2(float(segment + 1) / RADIAL_SEGMENTS, float(ring_index + 1) / (rings.size() - 1)), Vector2(float(segment + 1) / RADIAL_SEGMENTS, float(ring_index) / (rings.size() - 1)), facet_tint.darkened(0.035))
	surface.generate_normals()
	return surface.commit()


func _make_back_yoke_mesh() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left_top := Vector3(-0.22, 0.21, 0.153)
	var right_top := Vector3(0.22, 0.21, 0.153)
	var right_bottom := Vector3(0.245, -0.035, 0.16)
	var left_bottom := Vector3(-0.245, -0.035, 0.16)
	_add_painterly_triangle(surface, left_top, right_bottom, right_top, Vector2(0.0, 0.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Color.WHITE)
	_add_painterly_triangle(surface, left_top, left_bottom, right_bottom, Vector2(0.0, 0.0), Vector2(0.0, 1.0), Vector2(1.0, 1.0), Color.WHITE)
	surface.generate_normals()
	return surface.commit()


func _add_painterly_triangle(
	surface: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	uv_a: Vector2,
	uv_b: Vector2,
	uv_c: Vector2,
	color: Color
) -> void:
	for vertex_data in [[a, uv_a], [b, uv_b], [c, uv_c]]:
		surface.set_color(color)
		surface.set_uv(vertex_data[1])
		surface.add_vertex(vertex_data[0])


func _build_rigged_lookdev_crew_figure(
	figure: Node3D,
	actor_id: StringName,
	coat: Material,
	trouser: Material,
	skin: Material,
	dark: Material
) -> void:
	var skeleton := Skeleton3D.new()
	skeleton.name = "CrewSkeleton"
	figure.add_child(skeleton)
	var bones: Dictionary = {}
	bones["root"] = _add_crew_bone(skeleton, "root", -1, Vector3(0.0, 0.18, 0.0))
	bones["spine"] = _add_crew_bone(skeleton, "spine", bones["root"], Vector3(0.0, 0.28, 0.0))
	bones["chest"] = _add_crew_bone(skeleton, "chest", bones["spine"], Vector3(0.0, 0.29, 0.0))
	bones["neck"] = _add_crew_bone(skeleton, "neck", bones["chest"], Vector3(0.0, 0.31, 0.0))
	bones["head"] = _add_crew_bone(skeleton, "head", bones["neck"], Vector3(0.0, 0.12, 0.0))
	for side in [-1.0, 1.0]:
		var side_name := "port" if side < 0.0 else "starboard"
		var upper_key := "upper_%s" % side_name
		var fore_key := "fore_%s" % side_name
		var hand_key := "hand_%s" % side_name
		var upper_index := _add_crew_bone(skeleton, "upper_arm_%s" % side_name, bones["chest"], Vector3(side * 0.24, 0.16, 0.0))
		var fore_index := _add_crew_bone(skeleton, "forearm_%s" % side_name, upper_index, Vector3(side * 0.29, 0.0, 0.0))
		var hand_index := _add_crew_bone(skeleton, "hand_%s" % side_name, fore_index, Vector3(side * 0.26, 0.0, 0.0))
		bones[upper_key] = upper_index
		bones[fore_key] = fore_index
		bones[hand_key] = hand_index
		var thigh_index := _add_crew_bone(skeleton, "thigh_%s" % side_name, bones["root"], Vector3(side * 0.13, 0.08, -0.04))
		var shin_index := _add_crew_bone(skeleton, "shin_%s" % side_name, thigh_index, Vector3(0.0, -0.12, -0.29))
		var foot_index := _add_crew_bone(skeleton, "foot_%s" % side_name, shin_index, Vector3(0.0, -0.17, 0.0))
		bones["thigh_%s" % side_name] = thigh_index
		bones["shin_%s" % side_name] = shin_index
		bones["foot_%s" % side_name] = foot_index

	var chest_attachment := _add_crew_bone_attachment(skeleton, "chest", "ChestAttachment")
	var tunic_mesh := _make_painterly_tunic_mesh(actor_id)
	var tunic_material := coat.duplicate() as StandardMaterial3D
	tunic_material.vertex_color_use_as_albedo = true
	tunic_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	tunic_material.roughness = 1.0
	_add_crew_attachment_mesh(chest_attachment, "WoolCoatSilhouette", tunic_mesh, tunic_material, Vector3(0.0, -0.13, 0.0))
	var back_seam := BoxMesh.new()
	back_seam.size = Vector3(0.014, 0.47, 0.012)
	_add_crew_attachment_mesh(chest_attachment, "HandStitchedBackSeam", back_seam, dark, Vector3(0.0, -0.20, 0.166))
	if actor_id == &"queequeg":
		var yoke_material := _make_material(Color("#887761"))
		yoke_material.roughness = 1.0
		yoke_material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_add_crew_attachment_mesh(chest_attachment, "QueequegCanvasBackYoke", _make_back_yoke_mesh(), yoke_material)
		var yoke_stitch := BoxMesh.new()
		yoke_stitch.size = Vector3(0.012, 0.24, 0.009)
		_add_crew_attachment_mesh(chest_attachment, "YokeCenterStitch", yoke_stitch, dark, Vector3(0.0, 0.055, 0.168))
	var collar_mesh := CylinderMesh.new()
	collar_mesh.top_radius = 0.135
	collar_mesh.bottom_radius = 0.17
	collar_mesh.height = 0.075
	collar_mesh.radial_segments = 10
	_add_crew_attachment_mesh(chest_attachment, "WoolRaisedCollar", collar_mesh, dark, Vector3(0.0, 0.235, 0.0))
	var waist_attachment := _add_crew_bone_attachment(skeleton, "spine", "WaistAttachment")
	var waist := CylinderMesh.new()
	waist.top_radius = 0.22
	waist.bottom_radius = 0.20
	waist.height = 0.09
	waist.radial_segments = 10
	_add_crew_attachment_mesh(waist_attachment, "CanvasWaistband", waist, trouser, Vector3(0.0, -0.04, 0.0))
	var belt_mesh := CylinderMesh.new()
	belt_mesh.top_radius = 0.225
	belt_mesh.bottom_radius = 0.225
	belt_mesh.height = 0.045
	belt_mesh.radial_segments = 10
	_add_crew_attachment_mesh(waist_attachment, "PlainClothBelt", belt_mesh, dark, Vector3(0.0, 0.01, 0.0))
	if actor_id == &"unnamed_3":
		var coat_tail := CylinderMesh.new()
		coat_tail.top_radius = 0.23
		coat_tail.bottom_radius = 0.27
		coat_tail.height = 0.30
		coat_tail.radial_segments = 10
		_add_crew_attachment_mesh(chest_attachment, "TemporaryLongCoatTail", coat_tail, coat, Vector3(0.0, -0.43, 0.0))
	var pelvis_attachment := _add_crew_bone_attachment(skeleton, "root", "PelvisAttachment")
	var pelvis_mesh := CapsuleMesh.new()
	pelvis_mesh.radius = 0.18
	pelvis_mesh.height = 0.38
	_add_crew_attachment_mesh(pelvis_attachment, "CanvasTrousers", pelvis_mesh, trouser, Vector3(0.0, -0.01, -0.02))
	var head_attachment := _add_crew_bone_attachment(skeleton, "head", "HeadAttachment")
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.145
	head_mesh.height = 0.29
	head_mesh.radial_segments = 8
	head_mesh.rings = 5
	_add_crew_attachment_mesh(head_attachment, "HeadSilhouette", head_mesh, skin)
	if actor_id == &"queequeg":
		var hair_mesh := SphereMesh.new()
		hair_mesh.radius = 0.15
		hair_mesh.height = 0.20
		hair_mesh.radial_segments = 8
		hair_mesh.rings = 4
		_add_crew_attachment_mesh(head_attachment, "ShortHairSilhouette", hair_mesh, dark, Vector3(0.0, 0.08, 0.025), Vector3.ZERO, Vector3(1.0, 0.78, 0.92))
	else:
		var cap_mesh := CylinderMesh.new()
		cap_mesh.top_radius = 0.135 if actor_id == &"starbuck" else 0.15
		cap_mesh.bottom_radius = 0.17
		cap_mesh.height = 0.11
		cap_mesh.radial_segments = 10
		_add_crew_attachment_mesh(head_attachment, "WoolCap", cap_mesh, dark, Vector3(0.0, 0.16, 0.0))
		if actor_id == &"starbuck":
			var cap_brim := BoxMesh.new()
			cap_brim.size = Vector3(0.31, 0.025, 0.12)
			_add_crew_attachment_mesh(head_attachment, "PlainCapBrim", cap_brim, dark, Vector3(0.0, 0.135, -0.09))

	for side in [-1.0, 1.0]:
		var side_name := "port" if side < 0.0 else "starboard"
		var upper_attachment := _add_crew_bone_attachment(skeleton, "upper_arm_%s" % side_name, "ArmPivot_%s" % side_name)
		var upper_sleeve := CylinderMesh.new()
		upper_sleeve.top_radius = 0.075
		upper_sleeve.bottom_radius = 0.095
		upper_sleeve.height = 0.38
		upper_sleeve.radial_segments = 8
		_add_crew_attachment_mesh(upper_attachment, "UpperSleeve", upper_sleeve, coat, Vector3(side * 0.15, 0.0, 0.0), Vector3(0.0, 0.0, -side * PI * 0.5))
		var fore_attachment := _add_crew_bone_attachment(skeleton, "forearm_%s" % side_name, "ForearmAttachment_%s" % side_name)
		var fore_sleeve := CylinderMesh.new()
		fore_sleeve.top_radius = 0.065
		fore_sleeve.bottom_radius = 0.08
		fore_sleeve.height = 0.32
		fore_sleeve.radial_segments = 8
		_add_crew_attachment_mesh(fore_attachment, "ForeSleeve", fore_sleeve, coat, Vector3(side * 0.12, 0.0, 0.0), Vector3(0.0, 0.0, -side * PI * 0.5))
		var cuff_mesh := CylinderMesh.new()
		cuff_mesh.top_radius = 0.084
		cuff_mesh.bottom_radius = 0.084
		cuff_mesh.height = 0.055
		cuff_mesh.radial_segments = 8
		_add_crew_attachment_mesh(fore_attachment, "WoolCuff", cuff_mesh, dark, Vector3(side * 0.23, 0.0, 0.0), Vector3(0.0, 0.0, -side * PI * 0.5))
		var hand_attachment := _add_crew_bone_attachment(skeleton, "hand_%s" % side_name, "HandAttachment_%s" % side_name)
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.065
		_add_crew_attachment_mesh(hand_attachment, "Hand", hand_mesh, skin)
		var thigh_attachment := _add_crew_bone_attachment(skeleton, "thigh_%s" % side_name, "ThighAttachment_%s" % side_name)
		var thigh_mesh := CapsuleMesh.new()
		thigh_mesh.radius = 0.115
		thigh_mesh.height = 0.42
		_add_crew_attachment_mesh(thigh_attachment, "SeatedThigh", thigh_mesh, trouser, Vector3(0.0, -0.06, -0.14), Vector3(-PI * 0.5, 0.0, 0.0))
		var shin_attachment := _add_crew_bone_attachment(skeleton, "shin_%s" % side_name, "ShinAttachment_%s" % side_name)
		var shin_mesh := CapsuleMesh.new()
		shin_mesh.radius = 0.073
		shin_mesh.height = 0.33
		_add_crew_attachment_mesh(shin_attachment, "LowerLeg", shin_mesh, trouser, Vector3(0.0, -0.14, 0.0))
		var foot_attachment := _add_crew_bone_attachment(skeleton, "foot_%s" % side_name, "FootAttachment_%s" % side_name)
		var boot_mesh := CapsuleMesh.new()
		boot_mesh.radius = 0.075
		boot_mesh.height = 0.30
		boot_mesh.radial_segments = 8
		boot_mesh.rings = 4
		_add_crew_attachment_mesh(foot_attachment, "DeckBoot", boot_mesh, dark, Vector3(0.0, -0.025, -0.08), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.05, 0.72, 1.0))
		var boot_sole := BoxMesh.new()
		boot_sole.size = Vector3(0.16, 0.035, 0.28)
		_add_crew_attachment_mesh(foot_attachment, "BootSole", boot_sole, dark, Vector3(0.0, -0.065, -0.08))

	var default_arm_angle := deg_to_rad(34.0)
	for side in [-1.0, 1.0]:
		var side_name := "port" if side < 0.0 else "starboard"
		var upper_index: int = bones["upper_%s" % side_name]
		var fore_index: int = bones["fore_%s" % side_name]
		skeleton.set_bone_pose_rotation(upper_index, Quaternion(Vector3.BACK, -side * default_arm_angle))
		skeleton.set_bone_pose_rotation(fore_index, Quaternion(Vector3.BACK, side * deg_to_rad(8.0)))
	var rig_record := {"skeleton": skeleton, "bones": bones}
	crew_rig_data[actor_id] = rig_record
	figure.set_meta("rig_status", "temporary Skeleton3D with bone-attached meshes; not a final skin-weighted production model")
	figure.set_meta("visual_status", "v02-inspired textured faceted-cloth 3D look-dev; generated images remain references, not runtime assets")
	figure.set_meta("silhouette_variation_status", "temporary noncanonical shape variation; no unnamed crew identity is established")
	figure.set_meta("crew_rig_bone_count", skeleton.get_bone_count())


func _build_lookdev_oars() -> void:
	for anchor: Dictionary in CREW_DEMO_ANCHORS:
		if not bool(anchor["rows"]):
			continue
		var side := signf(float(anchor["position"].x))
		if is_zero_approx(side):
			side = 1.0
		var side_name := "port" if side < 0.0 else "starboard"
		var pivot := Node3D.new()
		pivot.name = "OarPivot_%s" % String(anchor["id"])
		pivot.position = Vector3(side * 0.50, 0.78, anchor["position"].z)
		pivot.set_meta("anchor_status", "AANGENOMEN temporary demo oarlock")
		boat_root.add_child(pivot)
		var wood_material: Material = _wood_material if lookdev_art_enabled else _gray_material
		var blade_material: Material = _wood_floor_material if lookdev_art_enabled else _dark_material
		var shaft := MeshInstance3D.new()
		shaft.name = "OarShaft_%s" % String(anchor["id"])
		var shaft_mesh := CylinderMesh.new()
		shaft_mesh.top_radius = 0.032
		shaft_mesh.bottom_radius = 0.05
		shaft_mesh.height = 2.15
		shaft_mesh.radial_segments = 8
		shaft.mesh = shaft_mesh
		shaft.material_override = wood_material
		shaft.position = Vector3(side * 0.86, 0.0, 0.0)
		shaft.rotation.z = PI * 0.5
		pivot.add_child(shaft)
		var blade := MeshInstance3D.new()
		blade.name = "OarBlade_%s" % String(anchor["id"])
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(0.24, 0.055, 0.58)
		blade.mesh = blade_mesh
		blade.material_override = blade_material
		blade.position = Vector3(side * 1.88, -0.02, 0.0)
		blade.rotation.y = side * deg_to_rad(9.0)
		pivot.add_child(blade)
		pivot.set_meta("assigned_crew", anchor["id"])
		pivot.set_meta("animation", "row stroke follows W/S; visual only")
		lookdev_oar_pivots.append(pivot)


func _build_lookdev_steering_oar() -> void:
	starbuck_steering_pivot = Node3D.new()
	starbuck_steering_pivot.name = "StarbuckSteeringOarPivot"
	starbuck_steering_pivot.position = Vector3(0.0, 0.96, 2.48)
	starbuck_steering_pivot.set_meta("assigned_crew", &"starbuck")
	starbuck_steering_pivot.set_meta("anchor_status", "AANGENOMEN temporary demo steering anchor")
	boat_root.add_child(starbuck_steering_pivot)
	var steering_material: Material = _wood_material if lookdev_art_enabled else _gray_material
	var handle := MeshInstance3D.new()
	handle.name = "SteeringOarHandle"
	var handle_mesh := CylinderMesh.new()
	handle_mesh.top_radius = 0.045
	handle_mesh.bottom_radius = 0.06
	handle_mesh.height = 1.85
	handle.mesh = handle_mesh
	handle.material_override = steering_material
	handle.rotation.z = PI * 0.5
	starbuck_steering_pivot.add_child(handle)


func _build_lookdev_wake() -> void:
	for side in [-1.0, 1.0]:
		var wake := MeshInstance3D.new()
		wake.name = "BoatWake_%s" % ("port" if side < 0.0 else "starboard")
		var wake_mesh := PlaneMesh.new()
		wake_mesh.size = Vector2(0.42, 3.4)
		wake.mesh = wake_mesh
		wake.material_override = _wake_material
		wake.position = Vector3(side * 0.55, -0.19, 3.15)
		boat_root.add_child(wake)
		lookdev_wake_meshes.append(wake)


func _tick_lookdev_rowing(delta: float, turn_input: float = 0.0) -> void:
	if lookdev_oar_pivots.is_empty():
		return
	_crew_idle_clock += delta
	var row_axis := float(hunt_flow.call("get_row_axis")) if hunt_flow != null else 0.0
	var place_change_done := hunt_flow != null and bool(hunt_flow.get("successful_dart_place_change_completed"))
	var steering_actor: StringName = &"queequeg" if place_change_done else &"starbuck"
	var foremost_oar_actor: StringName = &"starbuck" if place_change_done else &"queequeg"
	var active_rowers: Array[StringName] = [&"unnamed_1", &"unnamed_2", &"unnamed_3", foremost_oar_actor]
	if not is_zero_approx(row_axis):
		_lookdev_row_clock += delta * TAU * 0.95 * signf(row_axis)
	for index in range(lookdev_oar_pivots.size()):
		var pivot := lookdev_oar_pivots[index]
		var phase_offset := float(index) * 0.18
		var target_angle := sin(_lookdev_row_clock + phase_offset) * 0.18 if not is_zero_approx(row_axis) else 0.0
		pivot.rotation.y = lerpf(pivot.rotation.y, target_angle, clampf(delta * 5.0, 0.0, 1.0))
	for anchor: Dictionary in CREW_DEMO_ANCHORS:
		var actor_id: StringName = anchor["id"]
		var figure: Node3D = crew_actor_nodes.get(actor_id)
		if figure == null:
			continue
		var crew_index := lookdev_crew_figures.find(figure)
		var actor_phase := _lookdev_row_clock + float(crew_index) * 0.16
		var is_rowing := active_rowers.has(actor_id)
		var rowing_lean := sin(actor_phase) * 0.055 if is_rowing and not is_zero_approx(row_axis) else 0.0
		var idle_breath := sin(_crew_idle_clock * 0.8 + float(crew_index) * 0.3) * 0.02
		var rig_record: Dictionary = crew_rig_data.get(actor_id, {})
		if not rig_record.is_empty():
			var skeleton: Skeleton3D = rig_record["skeleton"]
			var bones: Dictionary = rig_record["bones"]
			skeleton.set_bone_pose_rotation(bones["spine"], Quaternion(Vector3.RIGHT, rowing_lean + idle_breath))
			var head_yaw := sin(_crew_idle_clock * 0.8 + float(lookdev_crew_figures.find(figure)) * 0.3) * 0.06
			var whale_root := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
			if whale_root != null:
				var local_whale_target := figure.to_local(whale_root.global_position)
				head_yaw += clampf(atan2(local_whale_target.x, -local_whale_target.z), -0.22, 0.22)
			skeleton.set_bone_pose_rotation(bones["head"], Quaternion(Vector3.UP, head_yaw))
			var leg_drive := cos(actor_phase) * 0.16 if is_rowing and not is_zero_approx(row_axis) else 0.0
			var arm_swing := sin(actor_phase) * 0.32 if is_rowing and not is_zero_approx(row_axis) else turn_input * 0.12 if actor_id == steering_actor else 0.0
			for side in [-1.0, 1.0]:
				var side_name := "port" if side < 0.0 else "starboard"
				skeleton.set_bone_pose_rotation(bones["thigh_%s" % side_name], Quaternion(Vector3.RIGHT, leg_drive))
				skeleton.set_bone_pose_rotation(bones["shin_%s" % side_name], Quaternion(Vector3.RIGHT, -leg_drive * 0.55))
				skeleton.set_bone_pose_rotation(bones["foot_%s" % side_name], Quaternion(Vector3.RIGHT, leg_drive * 0.18))
			for side in [-1.0, 1.0]:
				var side_name := "port" if side < 0.0 else "starboard"
				var upper_index: int = bones["upper_%s" % side_name]
				var fore_index: int = bones["fore_%s" % side_name]
				var rest_angle := deg_to_rad(34.0)
				var rest_rotation := Quaternion(Vector3.BACK, -side * rest_angle)
				var swing := arm_swing if side < 0.0 else -arm_swing
				skeleton.set_bone_pose_rotation(upper_index, rest_rotation * Quaternion(Vector3.RIGHT, swing))
				skeleton.set_bone_pose_rotation(fore_index, Quaternion(Vector3.BACK, side * deg_to_rad(8.0 + absf(swing) * 5.0)))
		else:
			figure.rotation.x = lerpf(figure.rotation.x, rowing_lean, clampf(delta * 5.0, 0.0, 1.0))
	if starbuck_steering_pivot != null:
		starbuck_steering_pivot.rotation.y = lerpf(
			starbuck_steering_pivot.rotation.y,
			turn_input * 0.34,
			clampf(delta * 4.0, 0.0, 1.0)
		)
	if queequeg_throw_remaining > 0.0:
		queequeg_throw_elapsed = minf(QUEEQUEG_THROW_DURATION, queequeg_throw_elapsed + delta)
		if queued_harpoon_throw and queequeg_throw_elapsed >= QUEEQUEG_THROW_RELEASE_TIME:
			queued_harpoon_throw = false
			_play_harpoon_throw_art(queued_harpoon_throw_origin, queued_harpoon_throw_destination)
		var throw_fraction := clampf(queequeg_throw_elapsed / QUEEQUEG_THROW_DURATION, 0.0, 1.0)
		var throw_pose := _sample_queequeg_throw_pose(throw_fraction)
		var queequeg_rig: Dictionary = crew_rig_data.get(&"queequeg", {})
		if not queequeg_rig.is_empty():
			var skeleton: Skeleton3D = queequeg_rig["skeleton"]
			var bones: Dictionary = queequeg_rig["bones"]
			var rest_rotation := Quaternion(Vector3.BACK, -deg_to_rad(34.0))
			skeleton.set_bone_pose_rotation(bones["upper_starboard"], rest_rotation * Quaternion(Vector3.RIGHT, throw_pose))
			skeleton.set_bone_pose_rotation(bones["fore_starboard"], Quaternion(Vector3.BACK, deg_to_rad(8.0 + absf(throw_pose) * 12.0)))
			skeleton.set_bone_pose_rotation(bones["hand_starboard"], Quaternion(Vector3.RIGHT, -throw_pose * 0.16))
		elif crew_arm_pivots.get("queequeg_starboard") != null:
			(crew_arm_pivots["queequeg_starboard"] as Node3D).rotation.x = throw_pose
		queequeg_throw_remaining = maxf(0.0, QUEEQUEG_THROW_DURATION - queequeg_throw_elapsed)
	if _wake_material != null:
		var wake_speed := clampf(absf(boat_speed_mps) / GRAYBOX_MAX_FORWARD_SPEED_MPS, 0.0, 1.0)
		_wake_material.albedo_color.a = lerpf(0.07, 0.22, wake_speed)


func _sample_queequeg_throw_pose(progress: float) -> float:
	var t := clampf(progress, 0.0, 1.0)
	if t < 0.25:
		return lerpf(0.0, -0.82, smoothstep(0.0, 0.25, t))
	if t < 0.42:
		return lerpf(-0.82, 0.72, smoothstep(0.25, 0.42, t))
	if t < 0.70:
		return lerpf(0.72, 0.38, smoothstep(0.42, 0.70, t))
	return lerpf(0.38, 0.0, smoothstep(0.70, 1.0, t))


func _build_lookdev_harpoon_prop() -> void:
	var prop_wood: Material = _wood_material if lookdev_art_enabled else _gray_material
	var prop_metal: Material = _harpoon_metal_material if lookdev_art_enabled else _dark_material
	var harpoon := Node3D.new()
	harpoon.name = "HarpoonStowedArt"
	harpoon.position = Vector3(0.18, 0.79, -2.05)
	harpoon.rotation.y = deg_to_rad(-5.0)
	boat_root.add_child(harpoon)
	var shaft := MeshInstance3D.new()
	shaft.name = "AshShaft"
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.035
	shaft_mesh.bottom_radius = 0.055
	shaft_mesh.height = 1.9
	shaft_mesh.radial_segments = 8
	shaft.mesh = shaft_mesh
	shaft.material_override = prop_wood
	shaft.rotation.x = -PI * 0.5
	shaft.position.z = -0.78
	harpoon.add_child(shaft)
	var head := MeshInstance3D.new()
	head.name = "ForgedIronHead"
	var head_mesh := PrismMesh.new()
	head_mesh.size = Vector3(0.16, 0.17, 0.42)
	head.mesh = head_mesh
	head.material_override = prop_metal
	head.rotation.x = -PI * 0.5
	head.position.z = -1.78
	harpoon.add_child(head)
	for side in [-1.0, 1.0]:
		var barb := MeshInstance3D.new()
		barb.name = "Barb_%s" % ("port" if side < 0.0 else "starboard")
		var barb_mesh := BoxMesh.new()
		barb_mesh.size = Vector3(0.27, 0.035, 0.055)
		barb.mesh = barb_mesh
		barb.material_override = prop_metal
		barb.position = Vector3(side * 0.12, 0.0, -1.68)
		barb.rotation.y = side * deg_to_rad(18.0)
		harpoon.add_child(barb)
	for bracket_z in [-0.2, -1.2]:
		var bracket := MeshInstance3D.new()
		bracket.name = "WoodCradle_%s" % ("aft" if bracket_z > -0.5 else "forward")
		var bracket_mesh := BoxMesh.new()
		bracket_mesh.size = Vector3(0.13, 0.12, 0.24)
		bracket.mesh = bracket_mesh
		bracket.material_override = prop_wood
		bracket.position = Vector3(0.0, -0.12, bracket_z)
		harpoon.add_child(bracket)
	harpoon.set_meta("status", "visual stowed prop; harpoon gameplay remains the existing aim ray")
	harpoon_stowed_art = harpoon
	harpoon_flight_art = harpoon.duplicate() as Node3D
	harpoon_flight_art.name = "HarpoonFlightArt"
	harpoon_flight_art.position = Vector3.ZERO
	harpoon_flight_art.rotation = Vector3.ZERO
	harpoon_flight_art.visible = false
	for bracket_name in ["WoodCradle_aft", "WoodCradle_forward"]:
		var bracket := harpoon_flight_art.get_node_or_null(bracket_name)
		if bracket != null:
			harpoon_flight_art.remove_child(bracket)
			bracket.free()
	add_child(harpoon_flight_art)
	harpoon_flight_art.set_meta("visual_only", true)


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
	_build_control_prompts()


func _build_control_prompts() -> void:
	pause_world_prompt = Label3D.new()
	pause_world_prompt.name = "PauseWorldPrompt"
	pause_world_prompt.text = "GEPAUZEERD\nEsc · hervatten"
	pause_world_prompt.position = Vector3(0.0, 0.42, -2.2)
	pause_world_prompt.font_size = 38
	pause_world_prompt.outline_size = 8
	pause_world_prompt.pixel_size = 0.0035
	pause_world_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_world_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_world_prompt.modulate = Color("#f2e6cd")
	pause_world_prompt.no_depth_test = true
	pause_world_prompt.visible = false
	player_camera.add_child(pause_world_prompt)

	help_world_prompt = Label3D.new()
	help_world_prompt.name = "HuntHelpWorldPrompt"
	help_world_prompt.text = "BESTURING\nW/S · roeien / lijn halen-vieren\nA/D · sloep sturen\nMuis · kijken / richten\nRMB vasthouden + LMB · harpoen\nE · lijn houden  ·  Q · lijn kappen\n1/2 · bemanningsselectie  ·  MMB · verrekijker\nEsc · pauze  ·  H · sluiten"
	help_world_prompt.position = Vector3(0.0, 0.18, -2.2)
	help_world_prompt.font_size = 27
	help_world_prompt.outline_size = 7
	help_world_prompt.pixel_size = 0.0032
	help_world_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help_world_prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	help_world_prompt.modulate = Color("#f2e6cd")
	help_world_prompt.no_depth_test = true
	help_world_prompt.visible = false
	player_camera.add_child(help_world_prompt)


func _sync_control_prompts() -> void:
	if hunt_flow == null:
		return
	var paused := bool(hunt_flow.get("paused"))
	var help_open := bool(hunt_flow.get("help_open"))
	if pause_world_prompt != null:
		pause_world_prompt.visible = paused and not help_open
	if help_world_prompt != null:
		help_world_prompt.visible = help_open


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

	if lookdev_art_enabled:
		for side in [-1.0, 1.0]:
			var fluke := MeshInstance3D.new()
			fluke.name = "TailFlukeLookdev_%s" % ("port" if side < 0.0 else "starboard")
			var fluke_mesh := SphereMesh.new()
			fluke_mesh.radial_segments = 10
			fluke_mesh.rings = 5
			fluke.mesh = fluke_mesh
			fluke.material_override = _whale_material
			fluke.scale = Vector3(0.72, 0.075, 0.38)
			fluke.position = Vector3(2.26, 0.035, side * 0.28)
			fluke.rotation.y = side * deg_to_rad(17.0)
			whale.add_child(fluke)
			whale_tail_nodes.append(fluke)
		for side in [-1.0, 1.0]:
			var fin := MeshInstance3D.new()
			fin.name = "PectoralFinLookdev_%s" % ("port" if side < 0.0 else "starboard")
			var fin_mesh := SphereMesh.new()
			fin_mesh.radial_segments = 10
			fin_mesh.rings = 5
			fin.mesh = fin_mesh
			fin.material_override = _whale_material
			fin.scale = Vector3(0.56, 0.09, 0.19)
			fin.position = Vector3(-0.68, -0.06, side * 0.60)
			fin.rotation.y = side * deg_to_rad(22.0)
			whale.add_child(fin)
			whale_tail_nodes.append(fin)
	else:
		var tail := _add_box(whale, "TailFlukeBlockout", Vector3(1.25, 0.12, 0.52), Vector3(2.25, 0.05, 0.0), _whale_material)
		tail.rotation.z = deg_to_rad(-10.0)
	if lookdev_art_enabled:
		for side in [-1.0, 1.0]:
			var eye := MeshInstance3D.new()
			eye.name = "SpermWhaleEye_%s" % ("port" if side < 0.0 else "starboard")
			var eye_mesh := SphereMesh.new()
			eye_mesh.radial_segments = 8
			eye_mesh.rings = 4
			eye.mesh = eye_mesh
			eye.material_override = _make_material(Color("#222a2c"))
			eye.scale = Vector3(0.07, 0.065, 0.035)
			eye.position = Vector3(-1.82, 0.20, side * 0.65)
			whale.add_child(eye)
	spout_placeholder = _add_box(
		whale,
		"SpoutTelegraphPlaceholder",
		Vector3(0.22, 1.15, 0.22),
		Vector3(-0.15, 1.05, 0.0),
		_gray_material
	)
	spout_placeholder.visible = false
	spout_placeholder.set_meta("status", "event-driven graybox cue; retained outside look-dev art mode")
	if lookdev_art_enabled:
		spout_water_ring = MeshInstance3D.new()
		spout_water_ring.name = "SpoutWaterDisturbanceRing"
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 0.66
		ring_mesh.outer_radius = 0.80
		ring_mesh.rings = 8
		ring_mesh.ring_segments = 24
		spout_water_ring.mesh = ring_mesh
		spout_water_ring.material_override = _surface_ring_material
		spout_water_ring.position = Vector3(0.0, -0.27, 0.0)
		spout_water_ring.visible = false
		whale.add_child(spout_water_ring)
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
	var line_mesh: Mesh
	if lookdev_art_enabled:
		var rope_mesh := CylinderMesh.new()
		rope_mesh.top_radius = 0.035
		rope_mesh.bottom_radius = 0.045
		rope_mesh.height = 1.0
		rope_mesh.radial_segments = 8
		line_mesh = rope_mesh
	else:
		var graybox_line_mesh := BoxMesh.new()
		graybox_line_mesh.size = Vector3(0.035, 0.035, 1.0)
		line_mesh = graybox_line_mesh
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
	if lookdev_art_enabled:
		var splash_ring_mesh := TorusMesh.new()
		splash_ring_mesh.inner_radius = 0.28
		splash_ring_mesh.outer_radius = 0.40
		splash_ring_mesh.rings = 8
		splash_ring_mesh.ring_segments = 20
		harpoon_splash_disc.mesh = splash_ring_mesh
	else:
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
		if harpoon_hit_flash_remaining <= 0.0:
			_restore_whale_state_material()


func _restore_whale_state_material() -> void:
	if whale_body_placeholder == null:
		return
	var is_exhausted := hunt_flow != null and (int(hunt_flow.get("phase")) == 5 or int(hunt_flow.get("last_outcome")) == 0)
	whale_body_placeholder.material_override = _exhausted_whale_material if is_exhausted else _whale_material


func _on_harpoon_result(hit: bool) -> void:
	if hit:
		var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
		if whale != null:
			_play_harpoon_splash(whale.global_position, true)
		if whale_body_placeholder != null:
			whale_body_placeholder.material_override = _whale_hit_art_material if lookdev_art_enabled else _harpoon_hit_material
			harpoon_hit_flash_remaining = 0.42
			_whale_hit_reaction_remaining = 0.42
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
	# Whale blockout faces local -X; art mode eases into the heading instead of snapping.
	_whale_turn_target_yaw = atan2(away.z, -away.x)
	if lookdev_art_enabled:
		_whale_turning = true
	else:
		whale.rotation.y = _whale_turn_target_yaw


func _set_spout_cue(show_cue: bool, scale_factor: float = 1.0, escape_warning: bool = false) -> void:
	_spout_cue_scale_factor = scale_factor
	if spout_placeholder != null:
		spout_placeholder.visible = show_cue and not lookdev_art_enabled
		spout_placeholder.scale = Vector3.ONE * scale_factor
		spout_placeholder.material_override = _escape_warning_material if escape_warning else _gray_material
	if spout_water_ring != null:
		spout_water_ring.visible = show_cue and lookdev_art_enabled
		spout_water_ring.scale = Vector3.ONE * scale_factor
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
	if spout_water_ring != null and spout_water_ring.visible:
		var ring_pulse := 0.92 + sin(_spout_art_clock * 1.8) * 0.08
		spout_water_ring.scale = Vector3.ONE * _spout_cue_scale_factor * ring_pulse


func _tick_whale_art_motion(delta: float) -> void:
	if not lookdev_art_enabled:
		return
	_whale_art_clock += delta
	var whale_root := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale_root == null:
		return
	if _whale_turning:
		whale_root.rotation.y = lerp_angle(whale_root.rotation.y, _whale_turn_target_yaw, clampf(delta * 1.7, 0.0, 1.0))
		if absf(angle_difference(whale_root.rotation.y, _whale_turn_target_yaw)) < 0.01:
			whale_root.rotation.y = _whale_turn_target_yaw
			_whale_turning = false
	if _whale_escape_active:
		_whale_escape_elapsed = minf(_whale_escape_elapsed + delta, WHALE_ESCAPE_ART_DURATION)
		var progress := _whale_escape_elapsed / WHALE_ESCAPE_ART_DURATION
		var ease_out := progress * progress * (3.0 - 2.0 * progress)
		whale_root.global_position = (
			_whale_escape_start_position
			+ _whale_escape_direction * (0.8 * ease_out)
			+ Vector3(0.0, -1.1 * ease_out, 0.0)
		)
		whale_root.scale.y = lerpf(1.0, 0.58, ease_out)
		if progress >= 1.0:
			whale_root.visible = false
			_whale_escape_active = false
			return
	var phase := int(hunt_flow.get("phase")) if hunt_flow != null else 0
	var outcome := int(hunt_flow.get("last_outcome")) if hunt_flow != null else -1
	var exhausted := phase == 5 or outcome == 0
	var tow_active := phase == 4
	if whale_body_placeholder != null:
		var target_roll := _whale_terminal_roll_radians
		if exhausted:
			target_roll = deg_to_rad(11.0)
		elif tow_active:
			target_roll += sin(_whale_art_clock * 1.05) * deg_to_rad(2.0)
		if _whale_hit_reaction_remaining > 0.0:
			_whale_hit_reaction_remaining = maxf(0.0, _whale_hit_reaction_remaining - delta)
			var hit_progress := 1.0 - _whale_hit_reaction_remaining / 0.42
			target_roll += sin(hit_progress * PI) * deg_to_rad(5.0)
			whale_body_placeholder.position.y = sin(hit_progress * PI) * 0.035
		else:
			whale_body_placeholder.position.y = 0.0
		whale_body_placeholder.rotation.z = lerpf(whale_body_placeholder.rotation.z, target_roll, clampf(delta * 3.2, 0.0, 1.0))
	if whale_tail_nodes.is_empty():
		return
	var behavior := int(hunt_flow.get("whale_behavior")) if hunt_flow != null else 0
	var tail_strength := 0.8 if tow_active else (0.22 if exhausted else 0.52)
	var tail_rate := 1.25 if tow_active else (0.42 if exhausted else 0.78)
	for index in range(whale_tail_nodes.size()):
		var node := whale_tail_nodes[index]
		var direction := -1.0 if index % 2 == 0 else 1.0
		var motion := sin(_whale_art_clock * (1.45 if behavior == 1 else tail_rate) + float(index) * 0.35)
		node.rotation.x = motion * deg_to_rad(5.0) * tail_strength * direction
		node.rotation.z = motion * deg_to_rad(2.2) * tail_strength * direction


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


func _start_whale_escape_art() -> void:
	var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if whale == null:
		return
	whale.visible = true
	_whale_escape_active = true
	_whale_escape_elapsed = 0.0
	_whale_escape_start_position = whale.global_position
	_whale_escape_direction = whale.global_position - (boat_root.global_position if boat_root != null else global_position)
	_whale_escape_direction.y = 0.0
	if _whale_escape_direction.length_squared() > 0.001:
		_whale_escape_direction = _whale_escape_direction.normalized()
	else:
		_whale_escape_direction = Vector3.FORWARD
	if whale_body_placeholder != null:
		whale_body_placeholder.visible = true
		whale_body_placeholder.material_override = _whale_material
	if tow_line_placeholder != null:
		tow_line_placeholder.visible = false
	for segment in snapped_line_segments:
		segment.visible = false
	for segment in cut_line_end_segments:
		segment.visible = false


func _on_hunt_outcome_requested(outcome: int) -> void:
	_whale_terminal_roll_radians = 0.0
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
			_whale_terminal_roll_radians = deg_to_rad(8.0)
		1: # Cut: brief endpoint remnants, distinct from a mid-line snap.
			_show_cut_line_cue()
			_whale_hit_reaction_remaining = maxf(_whale_hit_reaction_remaining, 0.26)
		2: # Snapped: the line breaks at its midpoint.
			_whale_hit_reaction_remaining = maxf(_whale_hit_reaction_remaining, 0.38)
		3: # Towed
			pass
		4: # Capsized: visible blockout pose, no overlay.
			if boat_root != null:
				boat_root.rotation.z = PI * 0.5
		5: # Escaped
			_set_spout_cue(false)
			if lookdev_art_enabled:
				_start_whale_escape_art()
			elif whale_body_placeholder != null:
				whale_body_placeholder.visible = false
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
		queequeg_throw_elapsed = 0.0
		queequeg_throw_remaining = QUEEQUEG_THROW_DURATION
		queued_harpoon_throw = false
		_resolve_harpoon_attempt()


func _tick_harpoon_throw_art(delta: float) -> void:
	if harpoon_flight_art == null or not harpoon_flight_art.visible:
		return
	harpoon_flight_elapsed += delta
	const FLIGHT_DURATION := 0.18
	var progress := clampf(harpoon_flight_elapsed / FLIGHT_DURATION, 0.0, 1.0)
	harpoon_flight_art.global_position = harpoon_flight_start.lerp(harpoon_flight_end, progress)
	var travel := harpoon_flight_end - harpoon_flight_start
	if travel.length_squared() > 0.001:
		harpoon_flight_art.look_at(harpoon_flight_art.global_position + travel.normalized(), Vector3.UP)
	if progress >= 1.0:
		harpoon_flight_art.visible = false
		if harpoon_stowed_art != null:
			harpoon_stowed_art.visible = true


func _play_harpoon_throw_art(origin: Vector3, destination: Vector3) -> void:
	if harpoon_flight_art == null:
		return
	if harpoon_stowed_art != null:
		harpoon_stowed_art.visible = false
	harpoon_flight_start = origin
	harpoon_flight_end = destination
	harpoon_flight_elapsed = 0.0
	harpoon_flight_art.global_position = origin
	var travel := destination - origin
	if travel.length_squared() > 0.001:
		harpoon_flight_art.look_at(origin + travel.normalized(), Vector3.UP)
	harpoon_flight_art.visible = true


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
	var impact_position: Vector3
	if harpoon_hit:
		impact_position = hit.get("position", origin + direction * 24.0)
	else:
		_last_harpoon_miss_position = _water_point_along_ray(origin, direction)
		impact_position = _last_harpoon_miss_position
	var throw_origin := _get_queequeg_throw_origin()
	_queue_harpoon_throw_art(throw_origin, impact_position)
	hunt_flow.call("resolve_harpoon_attempt", harpoon_hit)


func _queue_harpoon_throw_art(origin: Vector3, destination: Vector3) -> void:
	queued_harpoon_throw_origin = origin
	queued_harpoon_throw_destination = destination
	queued_harpoon_throw = true
	if queequeg_throw_remaining <= 0.0:
		queequeg_throw_elapsed = 0.0
		queequeg_throw_remaining = QUEEQUEG_THROW_DURATION


func _get_queequeg_throw_origin() -> Vector3:
	var queequeg: Node3D = crew_actor_nodes.get(&"queequeg")
	if queequeg == null:
		return player_camera.global_position
	return queequeg.to_global(Vector3(0.0, 0.92, -0.48))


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


func _animate_crew_station_swap() -> void:
	var starbuck: Node3D = crew_actor_nodes.get(&"starbuck")
	var queequeg: Node3D = crew_actor_nodes.get(&"queequeg")
	if starbuck == null or queequeg == null:
		return
	if _crew_station_tween != null and _crew_station_tween.is_running():
		_crew_station_tween.kill()
	_crew_station_tween = create_tween().set_parallel(true)
	_crew_station_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_crew_station_tween.tween_property(starbuck, "position", crew_initial_positions[&"queequeg"], 0.85)
	_crew_station_tween.tween_property(queequeg, "position", crew_initial_positions[&"starbuck"], 0.85)
	if starbuck_steering_pivot != null:
		starbuck_steering_pivot.visible = true
		starbuck_steering_pivot.set_meta("assigned_crew", &"queequeg")
	var foremost_oar: Node3D = boat_root.get_node_or_null("OarPivot_queequeg")
	if foremost_oar != null:
		foremost_oar.set_meta("assigned_crew", &"starbuck")
	starbuck.set_meta("station", &"bow")
	queequeg.set_meta("station", &"aft_steering")


func _reset_demo_crew_stations() -> void:
	if _crew_station_tween != null and _crew_station_tween.is_running():
		_crew_station_tween.kill()
	for actor_id in crew_actor_nodes:
		var actor: Node3D = crew_actor_nodes[actor_id]
		actor.position = crew_initial_positions[actor_id]
		actor.rotation = crew_initial_rotations[actor_id]
		for anchor: Dictionary in CREW_DEMO_ANCHORS:
			if anchor["id"] == actor_id:
				actor.set_meta("station", anchor["station"])
	if starbuck_steering_pivot != null:
		starbuck_steering_pivot.visible = true
	queequeg_throw_remaining = 0.0
	queequeg_throw_elapsed = 0.0
	queued_harpoon_throw = false
	if starbuck_steering_pivot != null:
		starbuck_steering_pivot.visible = true
		starbuck_steering_pivot.set_meta("assigned_crew", &"starbuck")
	var foremost_oar: Node3D = boat_root.get_node_or_null("OarPivot_queequeg") if boat_root != null else null
	if foremost_oar != null:
		foremost_oar.set_meta("assigned_crew", &"queequeg")
	if harpoon_stowed_art != null:
		harpoon_stowed_art.visible = true
	if harpoon_flight_art != null:
		harpoon_flight_art.visible = false
	_sync_control_prompts()


func _on_hunt_phase_changed(previous_phase: int, current_phase: int) -> void:
	if current_phase == 4 and previous_phase == 3:
		_animate_crew_station_swap()
	if current_phase == 0:
		_reset_demo_crew_stations()
	_sync_control_prompts()
	match current_phase:
		0: # Observing / retry reset
			_escape_warning_shown = false
			_whale_escape_active = false
			_whale_escape_elapsed = 0.0
			_whale_hit_reaction_remaining = 0.0
			_whale_terminal_roll_radians = 0.0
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
			if previous_phase == 6 and boat_root != null:
				boat_root.transform = initial_boat_transform
				boat_speed_mps = 0.0
				tow_line_paid_out_m = 0.0
				tow_line_tension = 0.0
				camera_yaw.rotation.y = 0.0
				camera_pitch.rotation.x = 0.0
				var whale := get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
				if whale != null:
					whale.visible = true
					whale.transform = initial_whale_transform
				_whale_turning = false
				_whale_turn_target_yaw = initial_whale_transform.basis.get_euler().y
				whale_body_placeholder.visible = true
				if lookdev_art_enabled:
					whale_body_placeholder.position = Vector3.ZERO
					whale_body_placeholder.rotation = Vector3.ZERO
					whale_body_placeholder.scale = Vector3.ONE
				whale_body_placeholder.material_override = _whale_material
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
		_set_rope_segment_pose(segment, segment_start, segment_end)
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
		_set_rope_segment_pose(segment, start, finish)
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
	if not crew_rig_data.is_empty():
		if not brace_active:
			return # Rowing and idle poses are authored in the rig tick above.
		var rig_index := 0
		for rig_record: Dictionary in crew_rig_data.values():
			var skeleton: Skeleton3D = rig_record["skeleton"]
			var bones: Dictionary = rig_record["bones"]
			var current_rotation := skeleton.get_bone_pose_rotation(bones["spine"])
			var idle_breath := sin(_crew_idle_clock * 0.8 + float(rig_index) * 0.3) * 0.02
			var target_rotation := Quaternion(Vector3.RIGHT, deg_to_rad(11.0) + idle_breath)
			skeleton.set_bone_pose_rotation(bones["spine"], current_rotation.slerp(target_rotation, clampf(delta * 1.8, 0.0, 1.0)))
			rig_index += 1
		return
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


func _set_rope_segment_pose(segment: MeshInstance3D, start: Vector3, finish: Vector3) -> void:
	var length := start.distance_to(finish)
	segment.global_position = (start + finish) * 0.5
	segment.look_at(finish, Vector3.UP)
	if lookdev_art_enabled:
		segment.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		segment.scale = Vector3(1.0, length, 1.0)
	else:
		segment.scale = Vector3(1.0, 1.0, length)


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
	if lookdev_art_enabled:
		tow_line_placeholder.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		tow_line_placeholder.scale = Vector3(1.0, distance, 1.0)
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
	if lookdev_art_enabled:
		warm_color = Color("#c4ad84").lerp(Color("#b58e5b"), warning_strength)
		urgent_color = warm_color.lerp(Color("#87584a"), clampf(tension_warning * 0.7 + line_limit_warning * 0.45, 0.0, 1.0))
	if lookdev_art_enabled:
		var rope_strain := lerpf(1.0, 1.75, tow_line_tension) + warning_strength * pulse * 0.2
		tow_line_placeholder.scale.x = rope_strain
		tow_line_placeholder.scale.z = rope_strain
	else:
		tow_line_placeholder.scale = Vector3.ONE
		tow_line_placeholder.scale.x = lerpf(1.0, 2.2, tow_line_tension) + warning_strength * pulse * 0.35
		tow_line_placeholder.scale.y = lerpf(1.0, 2.2, tow_line_tension) + warning_strength * pulse * 0.35
	if _tow_line_material != null:
		var glint_strength := 0.12 if lookdev_art_enabled else 0.28
		_tow_line_material.albedo_color = urgent_color.lerp(Color.WHITE, warning_strength * pulse * glint_strength)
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
