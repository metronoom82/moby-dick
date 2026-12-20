extends SceneTree

const CASE_COUNT := 1000


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://godot/whaleboat-graybox.tscn") as PackedScene
	if not _expect(packed != null, "graybox scene loads for 1000-case stress run"):
		return
	var scene := packed.instantiate() as Node3D
	var flow := scene.get_node("HuntFlow")
	root.add_child(scene)
	await process_frame
	await process_frame
	if not _expect(flow.phase == flow.Phase.APPROACH, "test scene auto-confirms its starting sighting"):
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x4D4F4259
	var outcomes_seen := PackedInt32Array()
	outcomes_seen.resize(6)
	var boat := scene.get_node("WhaleboatGraybox") as Node3D
	var whale_body := scene.get_node("WhaleSilhouettePlaceholder/BodyBlockout") as MeshInstance3D
	var tow_line := scene.get_node("TowLinePlaceholder") as MeshInstance3D
	var snapped_segment_a := scene.get_node("SnappedLineSegment_0") as MeshInstance3D
	var snapped_segment_b := scene.get_node("SnappedLineSegment_1") as MeshInstance3D

	for case_index in range(CASE_COUNT):
		if case_index > 0:
			if not _expect(flow.retry(), "case %d can reset after the prior outcome" % case_index):
				return
			if not _expect(flow.confirm_sighting(), "case %d can start a fresh approach" % case_index):
				return
			if not _expect(whale_body.visible and not tow_line.visible and is_zero_approx(boat.rotation.z), "case %d restores neutral outcome feedback on retry" % case_index):
				return

		# Randomized bounded input durations exercise forward, reverse and coast.
		var drive_axis := rng.randi_range(-1, 1)
		var dt := rng.randf_range(0.01, 0.08)
		_set_key(flow, KEY_W, drive_axis > 0)
		_set_key(flow, KEY_S, drive_axis < 0)
		scene.call("_apply_graybox_drive", dt)
		if not _expect(
			float(scene.get("boat_speed_mps")) <= scene.GRAYBOX_MAX_FORWARD_SPEED_MPS + 0.0001
			and float(scene.get("boat_speed_mps")) >= -scene.GRAYBOX_MAX_REVERSE_SPEED_MPS - 0.0001,
			"case %d keeps drive speed inside its graybox limits" % case_index
		):
			return
		_set_key(flow, KEY_W, false)
		_set_key(flow, KEY_S, false)

		# Exercise Turn as a behavior (never an active call), then branch through
		# an outcome-compatible phase and pass the result to the flow resolver.
		if not _expect(flow.whale_turn(), "case %d permits whale Turn behavior" % case_index):
			return
		var outcome: int = case_index % 6
		if not _expect(not flow.call("can_resolve_outcome", 999) and not flow.call("request_outcome", 999), "case %d rejects unknown outcome IDs" % case_index):
			return
		if outcome != flow.HuntOutcome.ESCAPED:
			if not _expect(not flow.request_outcome(outcome) and flow.phase == flow.Phase.APPROACH, "case %d rejects outcome from an incompatible phase" % case_index):
				return
		match outcome:
			flow.HuntOutcome.CATCH:
				if not _enter_tow(flow):
					return
				if not _expect(flow.whale_exhausted(), "case %d reaches Exhausted before catch" % case_index):
					return
				if not _expect(flow.request_outcome(outcome), "case %d resolves catch" % case_index):
					return
			flow.HuntOutcome.CUT:
				if not _enter_tow(flow):
					return
				var cut := InputEventKey.new()
				cut.keycode = KEY_Q
				cut.pressed = true
				if not _expect(flow.handle_input(cut), "case %d resolves the Q-cut outcome" % case_index):
					return
			flow.HuntOutcome.SNAPPED, flow.HuntOutcome.TOWED, flow.HuntOutcome.CAPSIZED:
				if not _enter_tow(flow):
					return
				if not _exercise_line_constraint(scene, flow, boat, rng, case_index):
					return
				if not _expect(flow.request_outcome(outcome), "case %d resolves Tow outcome %d" % [case_index, outcome]):
					return
			flow.HuntOutcome.ESCAPED:
				match rng.randi_range(0, 3):
					0:
						pass # Escape during approach.
					1:
						if not _expect(flow.whale_sounds(), "case %d enters Sound before escape" % case_index):
							return
					2:
						if not _expect(flow.whale_sounds() and flow.whale_surfaces(), "case %d reaches harpoon window before escape" % case_index):
							return
					3:
						if not _enter_tow(flow):
							return
				if not _expect(flow.request_outcome(outcome), "case %d resolves escape" % case_index):
					return

		if not _expect(flow.phase == flow.Phase.RESOLUTION, "case %d reaches a terminal result" % case_index):
			return
		if not _expect(flow.last_outcome == outcome, "case %d records the requested outcome" % case_index):
			return
		if outcome == flow.HuntOutcome.CAPSIZED and not _expect(is_equal_approx(absf(boat.rotation.z), PI * 0.5), "case %d renders capsize as a world-space boat tilt" % case_index):
			return
		if outcome == flow.HuntOutcome.ESCAPED and not _expect(not whale_body.visible, "case %d removes the escaped whale from view" % case_index):
			return
		if outcome == flow.HuntOutcome.CATCH and not _expect(whale_body.visible, "case %d leaves catch visible in the world" % case_index):
			return
		if outcome == flow.HuntOutcome.TOWED:
			if not _expect(tow_line.visible, "case %d retains the tether in the towed outcome" % case_index):
				return
		elif not _expect(not tow_line.visible, "case %d clears the tow line for a resolved non-towed outcome" % case_index):
			return
		if outcome == flow.HuntOutcome.SNAPPED:
			if not _expect(snapped_segment_a.visible and snapped_segment_b.visible, "case %d shows two remnants for a snapped line" % case_index):
				return
		elif not _expect(not snapped_segment_a.visible and not snapped_segment_b.visible, "case %d hides broken-line remnants for other outcomes" % case_index):
			return
		outcomes_seen[outcome] += 1

	for outcome_index in range(outcomes_seen.size()):
		if not _expect(outcomes_seen[outcome_index] > 0, "outcome %d is covered by stress cases" % outcome_index):
			return

	print("Whaleboat 1000-case stress passed: bounded drive, Tow constraint, Turn/no-extra-call invariant, all six outcomes, and retry reset.")
	quit(0)


func _enter_tow(flow: Node) -> bool:
	if not _expect(flow.whale_sounds(), "scenario enters Sound"):
		return false
	if not _expect(flow.whale_surfaces(), "scenario enters harpoon window"):
		return false
	flow.brace_held = true
	if not _expect(flow.resolve_harpoon_attempt(true), "scenario confirms harpoon hit"):
		return false
	return _expect(flow.phase == flow.Phase.TOW, "confirmed hit enters Tow")


func _exercise_line_constraint(scene: Node3D, flow: Node, boat: Node3D, rng: RandomNumberGenerator, case_index: int) -> bool:
	var direction := rng.randi_range(-1, 1)
	_set_key(flow, KEY_W, direction > 0)
	_set_key(flow, KEY_S, direction < 0)
	var before := float(scene.get("tow_line_paid_out_m"))
	scene.call("_apply_tow_line", rng.randf_range(0.01, 0.08))
	var paid_out := float(scene.get("tow_line_paid_out_m"))
	if not _expect(paid_out >= 0.0 and is_finite(paid_out), "case %d keeps paid-out line finite and nonnegative" % case_index):
		return false
	var whale := scene.get_node("WhaleSilhouettePlaceholder") as Node3D
	var anchor := scene.call("_tow_anchor_world_position") as Vector3
	var horizontal_distance := Vector2(whale.global_position.x - anchor.x, whale.global_position.z - anchor.z).length()
	if not _expect(horizontal_distance <= paid_out + 0.002, "case %d satisfies the Tow length constraint" % case_index):
		return false
	if direction > 0:
		if not _expect(paid_out <= before, "case %d reeling does not pay out rope" % case_index):
			return false
	elif direction < 0:
		if not _expect(paid_out >= before, "case %d paying out does not reel in rope" % case_index):
			return false
	_set_key(flow, KEY_W, false)
	_set_key(flow, KEY_S, false)
	return true


func _set_key(flow: Node, keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = pressed
	flow.call("handle_input", event)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat 1000-case stress failed: " + message)
	quit(1)
	return false
