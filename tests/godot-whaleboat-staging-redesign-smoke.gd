extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var packed := load("res://godot/whaleboat-staging-redesign-preview.tscn") as PackedScene
	if not _expect(packed != null, "redesigned staging look-dev scene loads directly"):
		return
	var scene := packed.instantiate() as Node2D
	root.add_child(scene)
	await process_frame

	var boat := scene.get("boat_sprite") as Sprite2D
	if not _expect(boat != null and boat.texture != null, "new empty-boat concept is a separate Sprite2D plate"):
		return
	if not _expect(boat.texture.get_size() == Vector2(1376.0, 768.0), "empty boat plate remains in its reviewed screen-space composition size"):
		return
	if not _expect(scene.find_children("*", "Node3D", true, false).is_empty(), "staging preview remains native 2D only"):
		return
	var sprites: Dictionary = scene.get("crew_sprites")
	var anchors: Dictionary = scene.get("station_anchors")
	if not _expect(sprites.size() == 5 and anchors.size() == 5, "exactly five individual crew candidates have stations"):
		return
	var expected := {
		&"queequeg": Vector2(718.0, 236.0),
		&"unnamed_1": Vector2(575.0, 292.0),
		&"unnamed_2": Vector2(894.0, 379.0),
		&"unnamed_3": Vector2(385.0, 490.0),
		&"starbuck": Vector2(688.0, 620.0),
	}
	var expected_heights := {
		&"queequeg": 166.0,
		&"unnamed_1": 273.0,
		&"unnamed_2": 348.0,
		&"unnamed_3": 369.0,
		&"starbuck": 411.0,
	}
	var expected_lanes := {
		&"queequeg": "centerline",
		&"unnamed_1": "port",
		&"unnamed_2": "starboard",
		&"unnamed_3": "port",
		&"starbuck": "centerline",
	}
	var expected_lower_bounds := {
		&"queequeg": 292.0,
		&"unnamed_1": 379.0,
		&"unnamed_2": 490.0,
		&"unnamed_3": 620.0,
		&"starbuck": 768.0,
	}
	for crew_id in expected:
		var sprite := sprites.get(crew_id) as Sprite2D
		if not _expect(sprite != null and sprite.texture != null, "%s has a separate transparent candidate texture" % String(crew_id)):
			return
		if not _expect(anchors[crew_id] == expected[crew_id], "%s is assigned to its measured thwart/stern station" % String(crew_id)):
			return
		if not _expect(is_equal_approx(float(sprite.get_meta("height_px")), expected_heights[crew_id]), "%s follows the perspective-scaled size plan" % String(crew_id)):
			return
		if not _expect(str(sprite.get_meta("lane")) == expected_lanes[crew_id], "%s occupies its assigned boat lane" % String(crew_id)):
			return
		if not _expect(str(sprite.get_meta("candidate_status", "")).contains("look-dev candidate only"), "%s remains explicitly unapproved concept art" % String(crew_id)):
			return
		var height_px := sprite.get_rect().size.y * sprite.scale.y
		var seat_fraction := float(sprite.get_meta("seat_fraction"))
		var measured_seat_y := sprite.position.y + height_px * (seat_fraction - 0.5)
		if not _expect(is_equal_approx(measured_seat_y, expected[crew_id].y), "%s hip/seat alignment lands on the station anchor" % String(crew_id)):
			return
		var lower_extent_y := sprite.position.y + height_px * 0.5
		if crew_id == &"starbuck":
			if not _expect(absf(lower_extent_y - expected_lower_bounds[crew_id]) <= 1.0, "Starbuck's larger silhouette remains in the aft frame"):
				return
		else:
			var reference_drop: float = expected_lower_bounds[crew_id] - expected[crew_id].y
			var enlargement_ratio: float = (lower_extent_y - expected[crew_id].y) / reference_drop
			if not _expect(absf(enlargement_ratio - 1.25) < 0.01, "%s is enlarged 25 percent beyond its measured station drop" % String(crew_id)):
				return
	if not _expect(not sprites.has(&"ishmael"), "Ishmael stays the invisible camera/player, not a sixth sprite"):
		return

	print("Whaleboat staging redesign smoke passed: separate empty boat plate, four rower thwarts, aft Starbuck, exactly five candidate sprites, aligned seat anchors, and no 3D nodes.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat staging redesign failed: " + message)
	quit(1)
	return false
