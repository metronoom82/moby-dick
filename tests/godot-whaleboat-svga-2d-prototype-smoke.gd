extends SceneTree

# Screen-space comparison only: frozen plate centerline from bow crest (~y=400)
# to the 768px lower edge. This is not a world-scale or physical measurement.
const BOAT_CENTERLINE_SPAN_PX := 368.0


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var packed := load("res://godot/whaleboat-svga-2d-prototype.tscn") as PackedScene
	if not _expect(packed != null, "native 2D hunt prototype scene loads"):
		return
	var scene := packed.instantiate() as Node2D
	root.add_child(scene)
	await process_frame

	var background := scene.get_node_or_null("WhaleboatWorld2D/PaintedCloseReference/ApprovedCloseComposition1376x768") as Sprite2D
	if not _expect(background != null and background.texture != null, "frozen empty-boat composition remains the gameplay base"):
		return
	if not _expect(background.texture.get_size() == Vector2(1376.0, 768.0), "approved boat reference keeps its exact 1376x768 contract"):
		return
	if not _expect(background.get_meta("status", "").begins_with("FROZEN EMPTY-BOAT REFERENCE"), "base composition stays separate from interaction/collision"):
		return
	var phase_art := scene.get_node_or_null("WhaleboatWorld2D/PaintedCloseReference/SvgaWhalePhaseCrop") as Sprite2D
	if not _expect(phase_art != null and phase_art.texture != null and phase_art.region_enabled, "SVGA phase art is a separate native texture crop"):
		return
	if not _expect(is_equal_approx(phase_art.region_rect.size.y, 400.0), "phase crop excludes crew baked into the full-frame source art"):
		return
	if not _expect(phase_art.get_meta("status", "").begins_with("TEMPORARY SVGA-style"), "phase art remains temporary, not final art"):
		return

	var crew_stage := scene.get_node_or_null("WhaleboatWorld2D/Hunt2DVisualLayers/VisibleCrewSprites")
	if not _expect(crew_stage != null and crew_stage.get_child_count() == 5, "2D stage contains five separate named crew sprite anchors"):
		return
	if not _expect(crew_stage.get_meta("visible_actor_contract", "").begins_with("exactly five"), "the sprite layer keeps the five-visible-crew contract"):
		return
	for crew_id in ["starbuck", "queequeg", "unnamed_1", "unnamed_2", "unnamed_3"]:
		var sprite := scene.get_node_or_null("WhaleboatWorld2D/Hunt2DVisualLayers/VisibleCrewSprites/CrewAnchor_" + crew_id + "/Sprite_" + crew_id) as Sprite2D
		if not _expect(sprite != null and sprite.texture != null, "%s uses a standalone Sprite2D texture" % crew_id):
			return
		var visible_height_px := sprite.get_rect().size.y * sprite.scale.y
		var positions: Dictionary = scene.get("crew_positions")
		var depth_scale := float(scene.call("_crew_scale_for_depth", positions[StringName(crew_id)].y))
		var expected_height_px := 260.0 * depth_scale
		if not _expect(is_equal_approx(visible_height_px, expected_height_px), "%s is normalized to 260px at reference depth with the scene's screen-space perspective" % crew_id):
			return
		var hull_ratio := visible_height_px / BOAT_CENTERLINE_SPAN_PX
		if not _expect(hull_ratio >= 0.40 and hull_ratio <= 0.83, "%s occupies 40–83%% of the measured 368px screen-space boat span" % crew_id):
			return
		print("2D crew measure · %s: %.1f px tall = %.1f%% of boat-span reference" % [crew_id, visible_height_px, hull_ratio * 100.0])
	if not _expect(scene.get_node_or_null("WhaleboatWorld2D/Hunt2DVisualLayers/WhaleTargetArea2D") is Area2D, "whale interaction is a native 2D Area2D"):
		return
	if not _expect(scene.get_node_or_null("WhaleboatWorld2D/Hunt2DVisualLayers/WhaleTargetArea2D/WhaleCollisionShape2D") is CollisionShape2D, "whale Area2D has a separate collision shape"):
		return
	if not _expect(scene.get_node_or_null("WhaleboatWorld2D/Hunt2DVisualLayers/MovingWhaleSprite") is Sprite2D, "the moving whale is a separate 2D sprite"):
		return
	if not _expect(scene.find_children("*", "Node3D", true, false).is_empty(), "native 2D scene contains no 3D nodes"):
		return
	if not _expect(scene.get_node("HuntFlow").has_signal("process_tick"), "the hunt visuals consume the existing HuntFlow update tick"):
		return

	var flow := scene.get_node("HuntFlow")
	flow.set("automatic_whale_ai", false)
	if not _expect(bool(flow.get("paused")) and scene.get("help_open"), "controls are explained before the player starts"):
		return
	scene.call("_resume_from_help")
	if not _expect(int(flow.get("phase")) == WhaleboatHuntFlow.Phase.APPROACH, "starting the 2D scene confirms the sighting in the shared HuntFlow"):
		return
	if not _expect(str(scene.get("current_background_path")).ends_with("sound-dive.png"), "initial sighting uses the spout/surface art crop"):
		return
	var initial_positions: Dictionary = scene.get("crew_positions")
	if not _expect(initial_positions[&"starbuck"].y > initial_positions[&"queequeg"].y, "before the dart Starbuck is aft of Queequeg"):
		return
	var initial_crew_plan: Dictionary = scene.call("_crew_draw_plan")
	if not _expect(initial_crew_plan["visible_actors"].size() == 5, "only five crew actors are rendered on top of each cropped SVGA frame"):
		return
	if not _expect(initial_crew_plan["aft"] == &"starbuck" and initial_crew_plan["oar_rowers"].size() == 4 and initial_crew_plan["oar_rowers"][0] == &"queequeg", "Starbuck steers aft while Queequeg rows the foremost oar"):
		return
	var clock_before := float(scene.get("rowing_clock"))
	var queequeg_sprite := scene.get_node("WhaleboatWorld2D/Hunt2DVisualLayers/VisibleCrewSprites/CrewAnchor_queequeg/Sprite_queequeg") as Sprite2D
	var queequeg_frame_before := queequeg_sprite.region_rect.position.x
	var row_press := InputEventKey.new()
	row_press.keycode = KEY_W
	row_press.pressed = true
	flow.call("handle_input", row_press)
	flow.emit_signal("process_tick", 0.15)
	flow.emit_signal("process_tick", 0.35)
	if not _expect(float(scene.get("rowing_clock")) > clock_before and float(scene.get("row_speed_mps")) > 0.0, "W input animates the four oars and advances the 2D hunt"):
		return
	if not _expect(Vector2(scene.get("world_motion_offset")).x > 0.0, "rowing visibly shifts the painted 2D scene plate"):
		return
	if not _expect(queequeg_sprite.region_rect.position.x != queequeg_frame_before, "Queequeg's Sprite2D cycles through its existing back-facing sprite frames"):
		return
	var row_release := InputEventKey.new()
	row_release.keycode = KEY_W
	row_release.pressed = false
	flow.call("handle_input", row_release)
	flow.emit_signal("process_tick", 0.0)

	flow.call("whale_sounds")
	if not _expect(str(scene.get("current_background_path")).ends_with("escaped.png"), "sounding uses the diving-whale crop"):
		return
	flow.call("whale_surfaces")
	if not _expect(str(scene.get("current_background_path")).ends_with("sound-dive.png"), "surfacing returns to the harpoon-window art crop"):
		return
	flow.set("brace_held", true)
	scene.set("aim_position", Vector2(700.0, 340.0))
	if not _expect(bool(flow.call("request_harpoon")), "braced harpoon input is accepted in the visible 2D aiming window"):
		return
	if not _expect(int(flow.get("phase")) == WhaleboatHuntFlow.Phase.TOW, "visible whale aim resolves a hit into Tow without a hidden 3D raycast"):
		return
	if not _expect(str(scene.get("current_background_path")).ends_with("whale-hit.png"), "successful dart switches to the SVGA hit frame"):
		return
	if not _expect(bool(scene.get("crew_swap_active")), "successful dart begins the book-role station swap"):
		return
	var swap_destinations: Dictionary = scene.get("crew_swap_to")
	if not _expect(swap_destinations[&"starbuck"].y < swap_destinations[&"queequeg"].y, "after the dart Starbuck moves to the bow and Queequeg aft"):
		return
	scene.call("_advance_crew_swap", 0.425)
	var crossing_positions: Dictionary = scene.get("crew_positions")
	if not _expect(absf(crossing_positions[&"starbuck"].x - crossing_positions[&"queequeg"].x) > 60.0, "Starbuck and Queequeg take separate paths while changing stations"):
		return
	var crossing_plan: Dictionary = scene.call("_crew_draw_plan")
	if not _expect(crossing_plan["visible_actors"].size() == 5, "the crew remains five visible actors during the change"):
		return
	scene.call("_advance_crew_swap", 0.425)
	var tow_crew_plan: Dictionary = scene.call("_crew_draw_plan")
	if not _expect(tow_crew_plan["visible_actors"].size() == 5 and tow_crew_plan["aft"] == &"queequeg", "the completed book-role swap still renders five actors with Queequeg aft"):
		return
	if not _expect(tow_crew_plan["oar_rowers"].size() == 3, "Starbuck takes the bow station; only the three other rowers keep oars"):
		return
	# Tow travel may move the whale/line visually, but only explicit S line-out input
	# may increase rope payout. Guard the latest correction against regression.
	scene.set("tow_line_paid_out_m", 30.0)
	scene.set("whale_range_m", 10.0)
	scene.call("_update_tow_simulation", 1.0, 0.0)
	if not _expect(is_equal_approx(float(scene.get("tow_line_paid_out_m")), 30.0), "Tow travel does not automatically pay out additional rope"):
		return
	if not _expect(float(scene.get("whale_range_m")) > 10.0, "the whale can travel during Tow independently of rope payout"):
		return
	scene.set("hit_flash_remaining", 0.0)
	scene.call("_refresh_svga_background")
	if not _expect(str(scene.get("current_background_path")).ends_with("whale-tow.png"), "Tow switches from hit flash to the SVGA towing frame"):
		return
	if not _expect(scene.call("_outcome_slug", WhaleboatHuntFlow.HuntOutcome.CUT) == "cut", "outcome handoff helper maps the existing slug"):
		return

	# Exercise miss behavior with the same visible 2D test mask.
	flow.call("request_outcome", WhaleboatHuntFlow.HuntOutcome.CUT)
	scene.call("_retry_hunt")
	flow.set("automatic_whale_ai", false)
	flow.call("whale_sounds")
	flow.call("whale_surfaces")
	flow.set("brace_held", true)
	scene.set("aim_position", Vector2(1200.0, 120.0))
	flow.call("request_harpoon")
	if not _expect(int(flow.get("phase")) == WhaleboatHuntFlow.Phase.HARPOON_WINDOW, "miss stays in the timing window until its existing timer resolves"):
		return
	if not _expect(float(scene.get("splash_remaining")) > 0.0, "miss displays a water cue at the visible aim point"):
		return
	if not _expect(not bool(scene.get("crew_swap_active")), "a missed dart leaves Starbuck and Queequeg in their original stations"):
		return

	# All six terminal results must reach the same retry/route panel.
	var phases := [
		WhaleboatHuntFlow.Phase.EXHAUSTED,
		WhaleboatHuntFlow.Phase.TOW,
		WhaleboatHuntFlow.Phase.TOW,
		WhaleboatHuntFlow.Phase.TOW,
		WhaleboatHuntFlow.Phase.TOW,
		WhaleboatHuntFlow.Phase.APPROACH,
	]
	var outcomes := [
		WhaleboatHuntFlow.HuntOutcome.CATCH,
		WhaleboatHuntFlow.HuntOutcome.CUT,
		WhaleboatHuntFlow.HuntOutcome.SNAPPED,
		WhaleboatHuntFlow.HuntOutcome.TOWED,
		WhaleboatHuntFlow.HuntOutcome.CAPSIZED,
		WhaleboatHuntFlow.HuntOutcome.ESCAPED,
	]
	# The capsized full plate is excluded from the phase crop because it would reveal an extra partial person.
	var expected_svga_frames := ["whale-exhausted.png", "line-cut.png", "line-snapped.png", "whale-tow.png", "whale-tow.png", "escaped.png"]
	for index in range(outcomes.size()):
		if int(flow.get("phase")) == WhaleboatHuntFlow.Phase.RESOLUTION:
			scene.call("_retry_hunt")
		flow.set("phase", phases[index])
		if not _expect(bool(flow.call("request_outcome", outcomes[index])), "outcome %d is accepted in its existing legal phase" % outcomes[index]):
			return
		if not _expect(bool(scene.get("result_open")) and bool(scene.get("ui_shade").visible), "outcome %d opens visible retry/return choices" % outcomes[index]):
			return
		if not _expect(str(scene.get("current_background_path")).ends_with(expected_svga_frames[index]), "outcome %d selects its matching SVGA frame" % outcomes[index]):
			return
		if not _expect(scene.call("_outcome_slug", outcomes[index]) == ["catch", "cut", "snapped", "towed", "capsized", "escaped"][index], "outcome %d keeps the existing route slug" % outcomes[index]):
			return

	print("Whaleboat book-staging SVGA-style 2D smoke passed: five visible crew, Starbuck/Queequeg phase stations, crew-free SVGA crops, live aim/hit/miss, row input, Tow payout invariant, and all six result panels.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat native 2D smoke failed: " + message)
	quit(1)
	return false
