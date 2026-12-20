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
	var calls: Array[int] = []
	var behaviors: Array[int] = []
	var telegraphs: Array[StringName] = []
	flow.active_call_issued.connect(func(call): calls.append(call))
	flow.whale_behavior_changed.connect(func(behavior): behaviors.append(behavior))
	flow.whale_telegraph_changed.connect(func(telegraph): telegraphs.append(telegraph))
	root.add_child(scene)
	await process_frame
	await process_frame

	var whale := scene.get_node("WhaleSilhouettePlaceholder") as Node3D
	var whale_body := scene.get_node("WhaleSilhouettePlaceholder/BodyBlockout") as MeshInstance3D
	var spout := scene.get_node("WhaleSilhouettePlaceholder/SpoutTelegraphPlaceholder") as MeshInstance3D
	var tow_line := scene.get_node("TowLinePlaceholder") as MeshInstance3D
	var boat := scene.get_node("WhaleboatGraybox") as Node3D
	if not _expect(flow.phase == flow.Phase.APPROACH, "initial sighting starts Approach"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT] and spout.visible, "Spout is an in-world cue"):
		return

	flow.advance_whale_ai(flow.spout_to_turn_seconds - 0.01)
	if not _expect(behaviors.is_empty(), "Turn does not fire before its telegraphed delay"):
		return
	flow.advance_whale_ai(0.01)
	if not _expect(behaviors == [1], "AI emits Turn after the Spout interval"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT], "Turn remains behavior and not a fifth call"):
		return
	flow.advance_whale_ai(flow.turn_to_sound_seconds)
	if not _expect(flow.phase == 2 and calls.back() == 1, "Turn timing advances into the Sound call"):
		return
	if not _expect(not whale_body.visible and not spout.visible, "Sound is shown as a visible whale dive"):
		return

	var warning_at: float = float(flow.sounding_seconds) - float(flow.surface_warning_seconds)
	flow.advance_whale_ai(warning_at - 0.01)
	if not _expect(telegraphs.is_empty(), "surface warning does not arrive early"):
		return
	flow.advance_whale_ai(0.01)
	if not _expect(telegraphs == [&"surface_warning"] and spout.visible, "surface gets a world-space warning before surfacing"):
		return
	flow.advance_whale_ai(flow.surface_warning_seconds)
	if not _expect(flow.phase == 3 and whale_body.visible and not spout.visible, "whale resurfaces after its warning interval"):
		return
	if not _expect(not tow_line.visible, "no Tow call or line appears before a hit"):
		return

	var dive_warning_at: float = float(flow.harpoon_window_seconds) - float(flow.dive_warning_seconds)
	flow.advance_whale_ai(dive_warning_at - 0.01)
	if not _expect(flow.phase == 3 and telegraphs.size() == 1, "harpoon opportunity remains open until its dive warning"):
		return
	flow.advance_whale_ai(0.01)
	if not _expect(telegraphs.back() == &"dive_warning" and spout.visible, "missed harpoon window gets a visible dive warning"):
		return
	flow.advance_whale_ai(flow.dive_warning_seconds)
	if not _expect(flow.phase == 2 and calls.back() == 1, "missed window telegraphs another dive instead of inventing an instant-fail"):
		return
	# Complete the second Sound / surface cycle, then confirm a hit enters Tow.
	flow.advance_whale_ai(flow.sounding_seconds)
	if not _expect(flow.phase == 3, "repeated cycle reaches another harpoon window"):
		return
	if not _expect(flow.resolve_harpoon_attempt(true) and flow.phase == flow.Phase.TOW, "confirmed harpoon hit starts Tow"):
		return
	if not _expect(tow_line.visible and calls.back() == flow.ActiveCall.TOW, "Tow call displays the tether"):
		return
	var whale_position_before := whale.global_position
	scene.call("_advance_whale_tow_motion", 1.0)
	if not _expect(whale.global_position.distance_to(whale_position_before) > 0.0, "whale AI tows away from the boat"):
		return
	flow.advance_whale_ai(flow.tow_until_exhausted_seconds * 0.5)
	if not _expect(is_equal_approx(float(flow.call("get_whale_tow_speed_mps")), flow.whale_tow_speed_mps * 0.5), "tow speed visibly decelerates over its configured duration"):
		return
	flow.paused = true
	var elapsed_before_pause: float = float(flow.call("get_phase_elapsed_seconds"))
	flow.advance_whale_ai(flow.tow_until_exhausted_seconds)
	if not _expect(is_equal_approx(flow.get_phase_elapsed_seconds(), elapsed_before_pause), "pause freezes the whale AI clock"):
		return
	flow.paused = false
	flow.advance_whale_ai(flow.tow_until_exhausted_seconds * 0.5)
	if not _expect(flow.phase == 5 and calls.back() == 3, "slowdown reaches the Exhausted call"):
		return
	if not _expect(telegraphs.back() == &"exhaustion_warning" and is_equal_approx(whale_body.rotation.z, deg_to_rad(14.0)), "late Tow warning and Exhausted pose are visible world cues"):
		return
	if not _expect(whale_body.visible and whale_body.material_override.albedo_color == Color("#a39f94"), "Exhausted remains readable in-world"):
		return

	if not _run_randomized_timing_cases():
		return
	print("Whaleboat autonomous AI/timing passed: 1000 seeded timing trajectories plus visual cues, repeated harpoon windows, Tow slowdown, and pause behavior.")
	quit(0)


func _run_randomized_timing_cases() -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x5748414C45
	for case_index in range(1000):
		var flow: Variant = (load("res://godot/whaleboat-hunt-flow.gd") as Script).new()
		flow.automatic_whale_ai = false
		flow.spout_to_turn_seconds = rng.randf_range(1.0, 12.0)
		flow.turn_to_sound_seconds = rng.randf_range(0.5, 4.0)
		flow.sounding_seconds = rng.randf_range(2.0, 10.0)
		flow.surface_warning_seconds = minf(1.25, flow.sounding_seconds * 0.5)
		flow.harpoon_window_seconds = rng.randf_range(2.0, 12.0)
		flow.dive_warning_seconds = minf(1.25, flow.harpoon_window_seconds * 0.5)
		flow.tow_until_exhausted_seconds = rng.randf_range(4.0, 40.0)
		flow.exhaustion_warning_seconds = minf(4.0, flow.tow_until_exhausted_seconds * 0.5)
		root.add_child(flow)
		var emitted_calls: Array[int] = []
		var cues: Array[StringName] = []
		flow.active_call_issued.connect(func(call): emitted_calls.append(call))
		flow.whale_telegraph_changed.connect(func(cue): cues.append(cue))
		if not _expect(flow.confirm_sighting(), "AI trajectory %d starts" % case_index):
			return false
		flow.advance_whale_ai(flow.spout_to_turn_seconds - 0.001)
		if not _expect(flow.whale_behavior == 0, "trajectory %d respects Spout timing boundary" % case_index):
			return false
		flow.advance_whale_ai(0.001)
		if not _expect(flow.whale_behavior == 1 and emitted_calls.size() == 1, "trajectory %d emits behavior-only Turn" % case_index):
			return false
		flow.advance_whale_ai(flow.turn_to_sound_seconds)
		if not _expect(flow.phase == 2 and emitted_calls.back() == 1, "trajectory %d enters Sound" % case_index):
			return false
		flow.advance_whale_ai(flow.sounding_seconds - flow.surface_warning_seconds)
		if not _expect(cues.back() == &"surface_warning", "trajectory %d previews surfacing" % case_index):
			return false
		flow.advance_whale_ai(flow.surface_warning_seconds)
		if not _expect(flow.phase == 3, "trajectory %d opens a harpoon window" % case_index):
			return false
		flow.advance_whale_ai(flow.harpoon_window_seconds - flow.dive_warning_seconds)
		if not _expect(cues.back() == &"dive_warning", "trajectory %d previews the next dive" % case_index):
			return false
		flow.advance_whale_ai(flow.dive_warning_seconds)
		if not _expect(flow.phase == 2, "trajectory %d cycles a missed chance without failure" % case_index):
			return false
		flow.advance_whale_ai(flow.sounding_seconds)
		if not _expect(flow.phase == 3, "trajectory %d resurfaces for another attempt" % case_index):
			return false
		if not _expect(flow.resolve_harpoon_attempt(true), "trajectory %d accepts a confirmed harpoon hit" % case_index):
			return false
		flow.advance_whale_ai(flow.tow_until_exhausted_seconds * 0.5)
		if not _expect(is_equal_approx(flow.get_whale_tow_speed_mps(), flow.whale_tow_speed_mps * 0.5), "trajectory %d slows the whale during Tow" % case_index):
			return false
		flow.advance_whale_ai(flow.tow_until_exhausted_seconds * 0.5 - flow.exhaustion_warning_seconds)
		if not _expect(cues.back() == &"exhaustion_warning", "trajectory %d telegraphs exhaustion" % case_index):
			return false
		flow.advance_whale_ai(flow.exhaustion_warning_seconds)
		if not _expect(flow.phase == 5 and emitted_calls.back() == 3, "trajectory %d reaches Exhausted" % case_index):
			return false
		flow.free()
	return true


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat AI/timing smoke failed: " + message)
	quit(1)
	return false
