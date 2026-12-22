extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var packed := load("res://godot/whaleboat-graybox.tscn") as PackedScene
	if not _expect(packed != null, "standalone whaleboat graybox scene loads"):
		return
	var scene := packed.instantiate() as Node3D
	root.add_child(scene)
	await process_frame

	var camera := scene.get_node_or_null("WhaleboatGraybox/LookYaw/LookPitch/HelmsmanFirstPersonCamera") as Camera3D
	var thwart := scene.get_node_or_null("WhaleboatGraybox/ThwartPlaceholder_02") as MeshInstance3D
	var boat := scene.get_node_or_null("WhaleboatGraybox") as Node3D
	var crew_stage := scene.get_node_or_null("WhaleboatGraybox/CrewSilhouettePlaceholders") as Node3D
	if not _expect(crew_stage != null and crew_stage.get_child_count() == 5, "temporary demo shows Starbuck plus four forward crew actors"):
		return
	if not _expect(str(crew_stage.get_meta("staging_status", "")).begins_with("AANGENOMEN"), "temporary crew staging is explicitly labeled as assumed"):
		return
	if not _expect(scene.get_node_or_null("WhaleboatGraybox/StarbuckSteeringOarPivot") != null, "Starbuck has a visible steering oar"):
		return
	if not _expect(scene.find_children("OarPivot_*", "Node3D", true, false).size() == 4, "four rowers each have a visible oar pivot"):
		return
	if not _expect(camera != null and camera.current, "first-person camera is active"):
		return
	if not _expect(is_equal_approx(camera.fov, 95.0), "prompt horizontal FOV is set"):
		return
	if not _expect(camera.keep_aspect == Camera3D.KEEP_WIDTH, "FOV is interpreted horizontally"):
		return
	if not _expect(thwart != null, "helmsman eye-height reference thwart exists"):
		return
	if not _expect(is_equal_approx(camera.global_position.y - thwart.global_position.y, 1.4), "eye point is 1.4 m above the thwarts"):
		return
	var whale_placeholder := scene.get_node_or_null("WhaleSilhouettePlaceholder") as Node3D
	if not _expect(whale_placeholder != null, "sea/whale sightline placeholder exists"):
		return
	var gray_spout := whale_placeholder.get_node_or_null("SpoutTelegraphPlaceholder") as MeshInstance3D
	if not _expect(gray_spout != null and whale_placeholder.get_node_or_null("SpoutSplashArt") == null, "default graybox keeps its original spout mesh without production sprite"):
		return
	var gray_splash := scene.get("harpoon_splash_disc") as MeshInstance3D
	if not _expect(gray_splash.mesh is CylinderMesh, "default graybox keeps its original flat harpoon feedback cue"):
		return
	if not _expect(whale_placeholder.get_node_or_null("TailFlukeBlockout") != null and whale_placeholder.get_node_or_null("PectoralFinLookdev_port") == null, "production whale-fin geometry stays isolated from the default graybox"):
		return
	scene.call("_set_spout_cue", true)
	if not _expect(gray_spout.visible, "default graybox still displays the mesh telegraph cue"):
		return
	scene.call("_set_spout_cue", false)

	scene.call("apply_look_delta", Vector2(-100000.0, -100000.0))
	var yaw: Node3D = scene.get_node("WhaleboatGraybox/LookYaw")
	var pitch: Node3D = scene.get_node("WhaleboatGraybox/LookYaw/LookPitch")
	if not _expect(is_equal_approx(rad_to_deg(yaw.rotation.y), 75.0), "mouse yaw clamps at plus 75 degrees"):
		return
	if not _expect(is_equal_approx(rad_to_deg(pitch.rotation.x), 30.0), "mouse pitch clamps at plus 30 degrees"):
		return
	scene.call("apply_look_delta", Vector2(200000.0, 200000.0))
	if not _expect(is_equal_approx(rad_to_deg(yaw.rotation.y), -75.0), "mouse yaw clamps at minus 75 degrees"):
		return
	if not _expect(is_equal_approx(rad_to_deg(pitch.rotation.x), -30.0), "mouse pitch clamps at minus 30 degrees"):
		return

	var initial_heading := boat.rotation.y
	scene.call("apply_boat_turn", 1.0, 1.0)
	if not _expect(not is_equal_approx(boat.rotation.y, initial_heading), "A/D graybox boat-turn helper rotates the boat"):
		return
	boat.rotation.y = 0.0
	yaw.rotation.y = 0.0
	pitch.rotation.x = 0.0

	var collision_bodies := scene.find_children("*", "StaticBody3D", true, false)
	var interaction_areas := scene.find_children("*", "Area3D", true, false)
	if not _expect(collision_bodies.size() == 18, "tapered floor, side panels, stems, and four thwarts have provisional collision"):
		return
	if not _expect(interaction_areas.size() == 1, "one provisional whale aim mask exists"):
		return
	var expected_collision_names := [
		"HullFloorCollision_00", "HullFloorCollision_01", "HullFloorCollision_02", "HullFloorCollision_03",
		"GunwaleCollision_port_00", "GunwaleCollision_port_01", "GunwaleCollision_port_02", "GunwaleCollision_port_03",
		"GunwaleCollision_starboard_00", "GunwaleCollision_starboard_01", "GunwaleCollision_starboard_02", "GunwaleCollision_starboard_03",
		"BowStemCollision", "SternStemCollision",
		"ThwartCollision_00", "ThwartCollision_01", "ThwartCollision_02", "ThwartCollision_03",
	]
	for body_name in expected_collision_names:
		var solid := scene.get_node_or_null("WhaleboatGraybox/" + body_name) as StaticBody3D
		if not _expect(solid != null, "expected provisional solid exists: " + body_name):
			return
		if not _expect(solid.collision_layer == 1 and solid.collision_mask == 0, body_name + " is isolated on boat-solid layer 1"):
			return
		var solid_shape := solid.get_node_or_null("Shape") as CollisionShape3D
		if not _expect(solid_shape != null and solid_shape.shape is BoxShape3D and not solid_shape.disabled, body_name + " has an enabled box collider"):
			return
	var target := interaction_areas[0] as Area3D
	var target_shape := target.get_node("ProvisionalAimBounds") as CollisionShape3D
	if not _expect(target.collision_layer == 2 and target.collision_mask == 0, "whale aim mask is isolated on interaction layer 2"):
		return
	if not _expect(target_shape.shape is BoxShape3D, "whale aim mask has a shape"):
		return
	if not _expect(target_shape.shape.size == Vector3(4.8, 1.28, 1.8), "whale aim bounds match the current body blockout"):
		return
	var hunt_flow := scene.get_node_or_null("HuntFlow")
	if not _expect(hunt_flow != null and hunt_flow.get_script().resource_path == "res://godot/whaleboat-hunt-flow.gd", "standalone scene includes the event-driven hunt-flow scaffold"):
		return
	if not _expect(scene.find_children("*", "CharacterBody3D", true, false).is_empty(), "no unapproved player physics body or movement model was added"):
		return

	await physics_frame
	var query_target := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		scene.get_node("WhaleSilhouettePlaceholder").global_position,
		3
	)
	query_target.collide_with_areas = true
	query_target.collide_with_bodies = true
	var sightline_hit: Dictionary = scene.get_world_3d().direct_space_state.intersect_ray(query_target)
	if not _expect(sightline_hit.get("collider") == target, "forward sightline reaches whale aim mask without a boat occluder"):
		return

	# Validate the same target/occlusion contract while the boat turns through a useful
	# range of headings. Camera yaw is aimed at the fixed target within its prompt clamp.
	for heading_degrees in [-60.0, -30.0, 0.0, 30.0, 60.0]:
		boat.rotation.y = deg_to_rad(heading_degrees)
		boat.force_update_transform()
		yaw.force_update_transform()
		var to_target: Vector3 = scene.get_node("WhaleSilhouettePlaceholder").global_position - camera.global_position
		var horizontal_distance := Vector2(to_target.x, to_target.z).length()
		var world_yaw := atan2(-to_target.x, -to_target.z)
		var local_yaw := wrapf(world_yaw - boat.rotation.y, -PI, PI)
		var target_pitch := atan2(to_target.y, horizontal_distance)
		if not _expect(absf(local_yaw) <= deg_to_rad(75.0), "whale remains aimable within camera yaw clamp at boat heading %d" % int(heading_degrees)):
			return
		yaw.rotation.y = local_yaw
		pitch.rotation.x = target_pitch
		camera.force_update_transform()
		await physics_frame
		var turned_query := PhysicsRayQueryParameters3D.create(
			camera.global_position,
			scene.get_node("WhaleSilhouettePlaceholder").global_position,
			3
		)
		turned_query.collide_with_areas = true
		turned_query.collide_with_bodies = true
		var turned_hit: Dictionary = scene.get_world_3d().direct_space_state.intersect_ray(turned_query)
		if not _expect(turned_hit.get("collider") == target, "whale aim ray is unobstructed at boat heading %d" % int(heading_degrees)):
			return

	boat.rotation.y = 0.0
	yaw.rotation.y = 0.0
	pitch.rotation.x = 0.0
	camera.force_update_transform()
	await physics_frame

	var query_whale_solid_only := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		scene.get_node("WhaleSilhouettePlaceholder").global_position,
		1
	)
	query_whale_solid_only.collide_with_areas = true
	query_whale_solid_only.collide_with_bodies = true
	var solid_only_hit: Dictionary = scene.get_world_3d().direct_space_state.intersect_ray(query_whale_solid_only)
	if not _expect(solid_only_hit.is_empty(), "layer-1 boat collision queries do not select the layer-2 whale interaction mask"):
		return

	var rail_collision := scene.get_node("WhaleboatGraybox/GunwaleCollision_port_03") as StaticBody3D
	for heading_degrees in [-180.0, -90.0, 0.0, 90.0, 180.0]:
		boat.rotation.y = deg_to_rad(heading_degrees)
		boat.force_update_transform()
		rail_collision.force_update_transform()
		camera.force_update_transform()
		await physics_frame
		var query_rail := PhysicsRayQueryParameters3D.create(camera.global_position, rail_collision.global_position, 1)
		query_rail.collide_with_bodies = true
		var rail_hit: Dictionary = scene.get_world_3d().direct_space_state.intersect_ray(query_rail)
		if not _expect(rail_hit.get("collider") is StaticBody3D, "layer-1 gunwale collision responds after boat heading %d" % int(heading_degrees)):
			return

	print("Whaleboat graybox smoke passed: camera contract, look limits, boat turn, 18 isolated solids, layer separation, five-heading target sightlines/collision rays, and hunt-flow scaffold attachment.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat graybox smoke failed: " + message)
	quit(1)
	return false
