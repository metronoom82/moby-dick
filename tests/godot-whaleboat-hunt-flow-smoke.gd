extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var packed := load("res://godot/whaleboat-graybox.tscn") as PackedScene
	if not _expect(packed != null, "graybox scene with hunt flow loads"):
		return
	var scene := packed.instantiate() as Node3D
	var flow := scene.get_node_or_null("HuntFlow")
	if not _expect(flow != null, "hunt flow is attached to the standalone graybox"):
		return

	var calls: Array[int] = []
	var misses: Array[bool] = []
	var outcomes: Array[int] = []
	var actions: Array[StringName] = []
	flow.active_call_issued.connect(func(call): calls.append(call))
	flow.harpoon_result.connect(func(hit): misses.append(hit))
	flow.outcome_requested.connect(func(outcome): outcomes.append(outcome))
	flow.player_action_requested.connect(func(action, _value): actions.append(action))
	root.add_child(scene)
	await process_frame
	await process_frame

	var whale := scene.get_node("WhaleSilhouettePlaceholder") as Node3D
	var whale_body := scene.get_node("WhaleSilhouettePlaceholder/BodyBlockout") as MeshInstance3D
	var spout := scene.get_node("WhaleSilhouettePlaceholder/SpoutTelegraphPlaceholder") as MeshInstance3D
	var tow_line := scene.get_node("TowLinePlaceholder") as MeshInstance3D
	var harpoon_splash := scene.get_node("HarpoonWaterSplashCue") as Node3D
	var cut_line_end_a := scene.get_node("CutLineEnd_0") as MeshInstance3D
	var cut_line_end_b := scene.get_node("CutLineEnd_1") as MeshInstance3D
	var crew_bracer := scene.get_node("WhaleboatGraybox/CrewSilhouettePlaceholders/Crew_unnamed_1/WoolCoatSilhouette") as MeshInstance3D
	var starbuck_actor := scene.get_node("WhaleboatGraybox/CrewSilhouettePlaceholders/Crew_starbuck") as Node3D
	var queequeg_actor := scene.get_node("WhaleboatGraybox/CrewSilhouettePlaceholders/Crew_queequeg") as Node3D
	var pause_prompt := scene.get_node("WhaleboatGraybox/LookYaw/LookPitch/HelmsmanFirstPersonCamera/PauseWorldPrompt") as Label3D
	var help_prompt := scene.get_node("WhaleboatGraybox/LookYaw/LookPitch/HelmsmanFirstPersonCamera/HuntHelpWorldPrompt") as Label3D
	if not _expect(flow.phase == flow.Phase.APPROACH, "visible initial whale sighting enters approach"):
		return
	if not _expect(
		flow.headsman_station == flow.CrewStation.AFT_STEERING
		and flow.harpooneer_station == flow.CrewStation.FOREMOST_OAR
		and not flow.successful_dart_place_change_completed,
		"pre-dart roles use the book-backed stern/foremost stations without asserting coordinates"
	):
		return
	if not _expect(starbuck_actor != null and queequeg_actor != null and scene.get_node("WhaleboatGraybox/CrewSilhouettePlaceholders").get_child_count() == 5, "demo visibly stages Starbuck and four crew actors"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT] and spout.visible, "Spout call triggers its world-space placeholder cue"):
		return
	if not _expect(flow.whale_turn() and flow.whale_behavior == flow.WhaleBehavior.TURN, "Turn is modeled as whale behavior"):
		return
	if not _expect(not is_zero_approx(whale.rotation.y), "Turn rotates the whale blockout away from the boat"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT], "Turn does not emit a fifth call"):
		return

	var row := InputEventKey.new()
	row.keycode = KEY_W
	row.pressed = true
	if not _expect(flow.handle_input(row) and actions.back() == &"row_forward" and is_equal_approx(flow.get_row_axis(), 1.0), "W requests forward rowing during approach"):
		return
	var boat := scene.get_node("WhaleboatGraybox") as Node3D
	var row_oar := scene.get_node("WhaleboatGraybox/OarPivot_unnamed_1") as Node3D
	scene.call("_tick_lookdev_rowing", 0.25, 0.0)
	if not _expect(absf(row_oar.rotation.y) > 0.01, "W drives visible oar stroke animation"):
		return
	var z_before_row := boat.position.z
	scene.call("_apply_graybox_drive", 0.5)
	if not _expect(boat.position.z < z_before_row and scene.get("boat_speed_mps") > 0.0, "forward rowing moves the graybox boat through the world"):
		return
	row.pressed = false
	flow.handle_input(row)
	if not _expect(is_zero_approx(flow.get_row_axis()), "row input clears on key release"):
		return
	var select_crew := InputEventKey.new()
	select_crew.keycode = KEY_2
	select_crew.pressed = true
	if not _expect(flow.handle_input(select_crew) and flow.selected_crew == 2 and actions.back() == &"select_crew", "2 selects the second assigned crew slot"):
		return
	var binocular_toggle := InputEventMouseButton.new()
	binocular_toggle.button_index = MOUSE_BUTTON_MIDDLE
	binocular_toggle.pressed = true
	if not _expect(flow.handle_input(binocular_toggle) and flow.binoculars_active, "MMB toggles the binocular mode state"):
		return
	var help := InputEventKey.new()
	help.keycode = KEY_H
	help.pressed = true
	if not _expect(flow.handle_input(help) and flow.help_open, "H toggles the help state"):
		return
	scene.call("_sync_control_prompts")
	if not _expect(help_prompt.visible and not pause_prompt.visible, "H opens an on-demand in-world help sheet"):
		return
	flow.handle_input(help)
	scene.call("_sync_control_prompts")
	if not _expect(not help_prompt.visible, "H closes the help sheet"):
		return
	var steering_pivot := scene.get_node("WhaleboatGraybox/StarbuckSteeringOarPivot") as Node3D
	scene.call("_tick_lookdev_rowing", 0.25, -1.0)
	if not _expect(steering_pivot.rotation.y < -0.1, "A/D input visibly moves Starbuck's steering oar"):
		return
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	if not _expect(flow.handle_input(escape) and flow.paused, "Esc pauses the hunt flow"):
		return
	scene.call("_sync_control_prompts")
	if not _expect(pause_prompt.visible and not help_prompt.visible, "pause state displays a resume prompt"):
		return
	if not _expect(not flow.request_context_action(&"row_forward", true), "pause blocks gameplay actions"):
		return
	if not _expect(flow.handle_input(escape) and not flow.paused, "Esc resumes the hunt flow"):
		return
	scene.call("_sync_control_prompts")
	if not _expect(not pause_prompt.visible, "resume returns to the unobstructed hunt view"):
		return
	if not _expect(flow.whale_sounds(), "whale sounding enters the Sound phase"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT, flow.ActiveCall.SOUND], "Sound follows Spout in the call list"):
		return
	if not _expect(not whale_body.visible and not spout.visible, "Sounding dives the whale placeholder without a HUD cue"):
		return
	if not _expect(not flow.request_harpoon(), "harpoon is unavailable before surfacing"):
		return
	if not _expect(flow.whale_surfaces(), "surface opens the harpoon window"):
		return
	if not _expect(whale_body.visible, "surface restores the whale placeholder in the world"):
		return

	var look_yaw := scene.get_node("WhaleboatGraybox/LookYaw") as Node3D
	var look_pitch := scene.get_node("WhaleboatGraybox/LookYaw/LookPitch") as Node3D
	look_yaw.rotation.y = deg_to_rad(30.0)
	var right_mouse := InputEventMouseButton.new()
	right_mouse.button_index = MOUSE_BUTTON_RIGHT
	right_mouse.pressed = true
	flow.handle_input(right_mouse)
	var left_mouse := InputEventMouseButton.new()
	left_mouse.button_index = MOUSE_BUTTON_LEFT
	left_mouse.pressed = true
	await physics_frame
	if not _expect(flow.handle_input(left_mouse), "braced left-click requests a harpoon attempt in the window"):
		return
	if not _expect(flow.phase == flow.Phase.HARPOON_WINDOW and misses == [false], "off-target harpoon ray is a miss"):
		return
	if not _expect(
		flow.headsman_station == flow.CrewStation.AFT_STEERING
		and flow.harpooneer_station == flow.CrewStation.FOREMOST_OAR
		and not flow.successful_dart_place_change_completed,
		"a missed throw does not trigger the successful-dart place change"
	):
		return
	if not _expect(harpoon_splash.visible and float(scene.get("harpoon_splash_remaining")) > 0.0, "miss creates a short-lived world-space water splash"):
		return

	look_yaw.rotation.y = 0.0
	var camera := scene.get_node("WhaleboatGraybox/LookYaw/LookPitch/HelmsmanFirstPersonCamera") as Camera3D
	var aim_delta: Vector3 = scene.get_node("WhaleSilhouettePlaceholder").global_position - camera.global_position
	look_pitch.rotation.x = atan2(aim_delta.y, Vector2(aim_delta.x, aim_delta.z).length())
	camera.force_update_transform()
	await physics_frame
	if not _expect(flow.handle_input(left_mouse) and flow.phase == flow.Phase.TOW, "on-target harpoon ray hits the separate whale aim mask and starts Tow"):
		return
	if not _expect(
		flow.headsman_station == flow.CrewStation.BOW
		and flow.harpooneer_station == flow.CrewStation.AFT_STEERING
		and flow.successful_dart_place_change_completed,
		"a confirmed hit triggers the source-backed headsman/harpooneer station change"
	):
		return
	if not _expect(
		starbuck_actor.get_meta("station") == &"bow"
		and queequeg_actor.get_meta("station") == &"aft_steering"
		and scene.get("_crew_station_tween") is Tween,
		"successful dart visibly begins the temporary Starbuck/Queequeg place swap"
	):
		return
	if not _expect(float(scene.get("queequeg_throw_remaining")) > 0.0, "harpoon attempt animates Queequeg's throwing arm"):
		return
	var steering_oar := scene.get_node("WhaleboatGraybox/StarbuckSteeringOarPivot") as Node3D
	var fore_oar := scene.get_node("WhaleboatGraybox/OarPivot_queequeg") as Node3D
	if not _expect(
		steering_oar.visible
		and steering_oar.get_meta("assigned_crew") == &"queequeg"
		and fore_oar.get_meta("assigned_crew") == &"starbuck",
		"after the dart, Queequeg takes the stern steering oar and Starbuck takes the fore oar"
	):
		return
	var flight_art := scene.get_node("HarpoonFlightArt") as Node3D
	if not _expect(bool(scene.get("queued_harpoon_throw")) and not flight_art.visible, "harpoon art waits for the arm's release beat"):
		return
	scene.call("_tick_lookdev_rowing", 0.11, 0.0)
	if not _expect(flight_art.visible, "harpoon visual releases after the wind-up beat"):
		return
	var throw_start: Vector3 = scene.get("harpoon_flight_start")
	if not _expect(throw_start.distance_to(camera.global_position) > 0.5, "visible harpoon flight begins at Queequeg, not the camera"):
		return
	if not _expect(tow_line.visible, "Tow displays its world-space placeholder line"):
		return
	if not _expect(float(scene.get("harpoon_hit_flash_remaining")) > 0.0 and whale_body.material_override.albedo_color == Color("#eee2bc"), "hit flashes the whale at impact before the Tow feedback"):
		return
	if not _expect(misses == [false, true], "both harpoon outcomes are reported"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT, flow.ActiveCall.SOUND, flow.ActiveCall.TOW], "Tow call occurs on a confirmed hit"):
		return

	var line_in := InputEventKey.new()
	line_in.keycode = KEY_W
	line_in.pressed = true
	if not _expect(flow.handle_input(line_in) and actions.back() == &"line_in" and is_equal_approx(flow.get_line_axis(), 1.0), "W changes context to hauling line during Tow"):
		return
	var line_before_reel := float(scene.get("tow_line_paid_out_m"))
	var boat_z_before_reel := boat.position.z
	scene.call("_apply_tow_line", 0.25)
	if not _expect(float(scene.get("tow_line_paid_out_m")) < line_before_reel and boat.position.z < boat_z_before_reel, "reeling in shortens paid-out line and pulls the boat to its constraint"):
		return
	var line_out := InputEventKey.new()
	line_out.keycode = KEY_S
	line_out.pressed = true
	if not _expect(flow.handle_input(line_out) and actions.back() == &"line_out" and is_zero_approx(flow.get_line_axis()), "opposed W/S inputs cancel during Tow"):
		return
	line_in.pressed = false
	flow.handle_input(line_in)
	if not _expect(is_equal_approx(flow.get_line_axis(), -1.0), "S pays out line when W is released"):
		return
	var line_before_pay_out := float(scene.get("tow_line_paid_out_m"))
	scene.call("_apply_tow_line", 0.25)
	if not _expect(float(scene.get("tow_line_paid_out_m")) > line_before_pay_out, "paying out increases the rope budget"):
		return
	line_out.pressed = false
	flow.handle_input(line_out)
	if not _expect(is_zero_approx(flow.get_line_axis()), "line input clears on key release"):
		return
	var hold_on := InputEventKey.new()
	hold_on.keycode = KEY_E
	hold_on.pressed = true
	if not _expect(flow.handle_input(hold_on) and flow.hold_on_held and actions.back() == &"hold_on", "E requests hold-on while pressed in Tow"):
		return
	scene.set("tow_line_tension", 0.5)
	scene.call("_apply_tow_line", 0.5)
	scene.call("_update_crew_brace_pose", 0.25)
	if not _expect(float(scene.get("tow_line_tension")) < 0.5 and crew_bracer.rotation.x > 0.0, "E eases line tension and makes the crew brace visibly in the world"):
		return
	hold_on.pressed = false
	if not _expect(flow.handle_input(hold_on) and not flow.hold_on_held and actions.back() == &"hold_on", "E release clears the hold-on request"):
		return
	if not _expect(flow.whale_exhausted() and flow.phase == flow.Phase.EXHAUSTED, "Tow advances only when the resolver confirms exhaustion"):
		return
	if not _expect(whale_body.visible and whale_body.material_override.albedo_color == Color("#a39f94"), "Exhausted call has a distinct world-space placeholder telegraph"):
		return
	if not _expect(calls == [flow.ActiveCall.SPOUT, flow.ActiveCall.SOUND, flow.ActiveCall.TOW, flow.ActiveCall.EXHAUSTED], "the four specified calls are represented in order"):
		return
	if not _expect(flow.request_outcome(flow.HuntOutcome.CATCH), "resolver can submit a catch"):
		return
	if not _expect(outcomes == [flow.HuntOutcome.CATCH], "catch is recorded as a distinct outcome"):
		return
	if not _expect(flow.retry() and flow.phase == flow.Phase.OBSERVING, "retry resets temporary flow state"):
		return
	if not _expect(
		flow.headsman_station == flow.CrewStation.AFT_STEERING
		and flow.harpooneer_station == flow.CrewStation.FOREMOST_OAR
		and not flow.successful_dart_place_change_completed,
		"retry restores the initial book-backed stations"
	):
		return
	if not _expect(
		starbuck_actor.position == Vector3(0.0, 0.55, 2.30)
		and queequeg_actor.position == Vector3(0.30, 0.55, -1.85),
		"retry returns both temporary demo actors to their AANGENOMEN anchors"
	):
		return
	if not _expect(not tow_line.visible and not spout.visible and whale_body.visible, "retry restores neutral placeholder world state"):
		return
	if not _expect(not flow.request_context_action(&"line_in"), "Tow actions are unavailable after retry reset"):
		return

	if not _expect(flow.confirm_sighting() and flow.whale_sounds() and flow.whale_surfaces(), "retry can run the phases again"):
		return
	var retry_aim_delta: Vector3 = scene.get_node("WhaleSilhouettePlaceholder").global_position - camera.global_position
	look_pitch.rotation.x = atan2(retry_aim_delta.y, Vector2(retry_aim_delta.x, retry_aim_delta.z).length())
	camera.force_update_transform()
	flow.handle_input(right_mouse)
	await physics_frame
	if not _expect(flow.handle_input(left_mouse) and flow.phase == flow.Phase.TOW, "retry permits a fresh harpoon attempt"):
		return
	var cut := InputEventKey.new()
	cut.keycode = KEY_Q
	cut.pressed = true
	if not _expect(flow.handle_input(cut) and flow.phase == flow.Phase.RESOLUTION, "Q cuts the Tow line and resolves the hunt"):
		return
	if not _expect(not tow_line.visible and cut_line_end_a.visible and cut_line_end_b.visible, "Q shows controlled endpoint remnants, unlike a mid-line snap"):
		return
	if not _expect(outcomes == [flow.HuntOutcome.CATCH, flow.HuntOutcome.CUT], "catch and cut remain distinct outcomes"):
		return

	print("Whaleboat gameplay smoke passed: calls/Turn, contextual controls, propulsion, hit/miss cues, Tow/E brace, Q-cut remnants, outcomes, and retry reset.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat hunt-flow smoke failed: " + message)
	quit(1)
	return false
