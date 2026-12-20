extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://godot/whaleboat-graybox.tscn") as PackedScene
	if not _expect(packed != null, "graybox scene loads"):
		return
	var scene := packed.instantiate() as Node3D
	var flow := scene.get_node("HuntFlow")
	flow.set("automatic_whale_ai", false)
	var outcomes: Array[int] = []
	var telegraphs: Array[StringName] = []
	flow.outcome_requested.connect(func(outcome): outcomes.append(outcome))
	flow.whale_telegraph_changed.connect(func(telegraph): telegraphs.append(telegraph))
	root.add_child(scene)
	await process_frame
	await process_frame
	var tow_line := scene.get_node("TowLinePlaceholder") as MeshInstance3D
	var whale_body := scene.get_node("WhaleSilhouettePlaceholder/BodyBlockout") as MeshInstance3D
	var boat := scene.get_node("WhaleboatGraybox") as Node3D
	if not _expect(flow.phase == flow.Phase.APPROACH, "initial sighting enters Approach"):
		return

	# Exhaustion is a visible resolve window followed by the normal catch result.
	if not _start_tow(flow):
		return
	flow.whale_exhausted()
	flow.advance_whale_ai(flow.exhausted_resolution_delay_seconds)
	if not _expect(outcomes.back() == flow.HuntOutcome.CATCH, "Exhausted resolves to Catch after its world-cue interval"):
		return

	if not _retry_to_approach(flow):
		return
	if not _start_tow(flow):
		return
	var cut := InputEventKey.new()
	cut.keycode = KEY_Q
	cut.pressed = true
	if not _expect(flow.handle_input(cut) and outcomes.back() == flow.HuntOutcome.CUT, "Q resolves Cut from Tow"):
		return

	if not _retry_to_approach(flow):
		return
	if not _start_tow(flow):
		return
	var tension_warning_point := float(scene.get("line_snap_tension_threshold")) * float(scene.get("line_strain_warning_fraction")) + 0.01
	scene.set("tow_line_tension", tension_warning_point)
	scene.call("_update_tow_line", 1.0)
	if not _expect(tow_line.scale.x > 1.0 and tow_line.material_override.albedo_color != Color("#d3c8a7"), "line strain warning thickens and warms the rope before snap"):
		return
	scene.set("tow_line_tension", 1.0)
	scene.call("_resolve_tow_outcomes", 0.0)
	if not _expect(outcomes.back() == flow.HuntOutcome.SNAPPED, "maximum accumulated line strain resolves Snapped"):
		return

	if not _retry_to_approach(flow):
		return
	if not _start_tow(flow):
		return
	var max_line_length := float(scene.get("max_paid_out_line_m"))
	var warning_margin := float(scene.get("line_limit_warning_margin_m"))
	scene.set("tow_line_paid_out_m", max_line_length - warning_margin + 0.1)
	scene.call("_update_tow_line")
	if not _expect(tow_line.material_override.albedo_color != Color("#d3c8a7"), "near-limit payout warms the tow line before the Towed outcome"):
		return
	scene.set("tow_line_paid_out_m", max_line_length)
	scene.call("_resolve_tow_outcomes", 0.0)
	if not _expect(outcomes.back() == flow.HuntOutcome.TOWED, "maximum paid-out rope resolves Towed"):
		return

	if not _retry_to_approach(flow):
		return
	if not _start_tow(flow):
		return
	var capsize_threshold := float(scene.get("capsize_tension_threshold"))
	scene.set("tow_line_tension", capsize_threshold * 0.8)
	flow.set("hold_on_held", false)
	scene.call("_update_tow_line", 1.0)
	if not _expect(absf(boat.rotation.z) > 0.0, "loaded turn produces a visible boat heel before capsize"):
		return
	scene.set("tow_line_tension", capsize_threshold + 0.01)
	scene.call("_resolve_tow_outcomes", 1.0)
	if not _expect(outcomes.back() == flow.HuntOutcome.CAPSIZED, "loaded unbraced turn resolves Capsized"):
		return

	if not _retry_to_approach(flow):
		return
	var whale := scene.get_node("WhaleSilhouettePlaceholder") as Node3D
	if not _expect(flow.whale_turn(), "whale starts its turn behavior"):
		return
	var warning_distance := float(scene.get("whale_escape_range_m")) - float(scene.get("whale_escape_warning_margin_m")) + 0.1
	whale.global_position = boat.global_position + Vector3(0.0, 0.0, -warning_distance)
	scene.call("_advance_whale_approach_motion", 0.1)
	if not _expect(telegraphs.back() == &"escape_warning" and whale_body.visible and whale.get_node("SpoutTelegraphPlaceholder").material_override.albedo_color == Color("#d4a248"), "world-space marker warns before the whale exits observable range"):
		return
	whale.global_position = boat.global_position + Vector3(0.0, 0.0, -float(scene.get("whale_escape_range_m")) - 1.0)
	scene.call("_advance_whale_approach_motion", 0.1)
	if not _expect(outcomes.back() == flow.HuntOutcome.ESCAPED, "whale leaving the observable range resolves Escaped"):
		return

	print("Whaleboat outcome/telegraph smoke passed: pre-snap strain, pre-tow line limit, pre-capsize heel, pre-escape marker, plus all six outcomes.")
	quit(0)


func _retry_to_approach(flow: Node) -> bool:
	if not _expect(flow.retry(), "resolved hunt resets for retry"):
		return false
	return _expect(flow.confirm_sighting(), "retry starts a new sighting")


func _start_tow(flow: Node) -> bool:
	if not _expect(flow.whale_sounds(), "scenario enters Sound"):
		return false
	if not _expect(flow.whale_surfaces(), "scenario enters the harpoon window"):
		return false
	return _expect(flow.resolve_harpoon_attempt(true) and flow.phase == flow.Phase.TOW, "confirmed hit starts Tow")


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat outcome smoke failed: " + message)
	quit(1)
	return false
