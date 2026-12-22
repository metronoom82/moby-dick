extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var preview := load("res://godot/whaleboat-art-preview.tscn").instantiate() as Node3D
	root.add_child(preview)
	await process_frame
	await process_frame
	if not _expect(bool(preview.get("lookdev_art_enabled")), "art preview mode is isolated to its own scene"):
		return
	var sea := preview.get_node_or_null("SeaPlanePlaceholder") as MeshInstance3D
	if not _expect(sea != null and sea.material_override.albedo_texture != null, "pixel-treated ocean albedo is loaded"):
		return
	var boat := preview.get_node_or_null("WhaleboatGraybox") as Node3D
	if not _expect(boat != null, "existing gameplay boat/collision root remains present"):
		return
	var hull := boat.get_node_or_null("HullSideBlockout_port_01") as MeshInstance3D
	if not _expect(hull != null and hull.material_override.albedo_texture != null, "weathered oak material is used on visible hull rail"):
		return
	var hull_port := boat.get_node_or_null("LookdevHullSkin_port") as MeshInstance3D
	var hull_starboard := boat.get_node_or_null("LookdevHullSkin_starboard") as MeshInstance3D
	if not _expect(hull_port != null and hull_port.mesh is ArrayMesh and hull_starboard != null and hull_starboard.mesh is ArrayMesh, "look-dev hull uses connected low-poly side skins over unchanged collision"):
		return
	var whale := preview.get_node_or_null("WhaleSilhouettePlaceholder/BodyBlockout") as MeshInstance3D
	if not _expect(whale != null and whale.mesh is ArrayMesh, "whale uses the authored low-poly sperm-whale silhouette"):
		return
	if not _expect(whale.material_override.albedo_texture != null, "neutral whale-skin pixel texture is assigned"):
		return
	var crew := boat.get_node_or_null("CrewSilhouettePlaceholders")
	if not _expect(crew != null and crew.get_child_count() == 5, "preview stages Starbuck plus four crew ahead"):
		return
	var crew_skeletons := crew.find_children("CrewSkeleton", "Skeleton3D", true, false)
	if not _expect(crew_skeletons.size() == 5, "look-dev crew uses five separate real-time Skeleton3D rigs"):
		return
	for actor_id in [&"starbuck", &"queequeg", &"unnamed_1", &"unnamed_2", &"unnamed_3"]:
		var crew_figure := crew.get_node_or_null("Crew_%s" % String(actor_id)) as Node3D
		if not _expect(crew_figure != null and crew_figure.get_meta("anchor_status", "").begins_with("AANGENOMEN"), "crew %s uses a clearly labeled temporary anchor" % String(actor_id)):
			return
		var skeleton := crew_figure.get_node_or_null("CrewSkeleton") as Skeleton3D if crew_figure != null else null
		if not _expect(skeleton != null and skeleton.get_bone_count() >= 17, "crew %s has a humanoid skeleton with articulated arms and seated legs" % String(actor_id)):
			return
		var crew_torso := crew_figure.get_node_or_null("CrewSkeleton/ChestAttachment/WoolCoatSilhouette") as MeshInstance3D if crew_figure != null else null
		var crew_hand := crew_figure.get_node_or_null("CrewSkeleton/HandAttachment_port/Hand") as MeshInstance3D if crew_figure != null else null
		if not _expect(crew_torso != null and crew_torso.mesh is ArrayMesh and crew_torso.material_override.albedo_texture != null, "crew %s has a custom faceted tunic mesh with textured wool" % String(actor_id)):
			return
		if not _expect(str(crew_figure.get_meta("visual_status", "")).contains("faceted-cloth"), "crew %s uses the refreshed painted-look look-dev path" % String(actor_id)):
			return
		if actor_id == &"queequeg":
			var back_yoke := crew_figure.get_node_or_null("CrewSkeleton/ChestAttachment/QueequegCanvasBackYoke") as MeshInstance3D
			if not _expect(back_yoke != null and back_yoke.mesh is ArrayMesh, "Queequeg has a layered canvas back yoke from the approved style reference"):
				return
		if not _expect(crew_hand != null, "crew %s has visible bone-attached hand detail" % String(actor_id)):
			return
		var deck_boot := crew_figure.get_node_or_null("CrewSkeleton/FootAttachment_port/DeckBoot") as MeshInstance3D
		if not _expect(deck_boot != null and crew_figure.position.y <= 0.6, "crew %s is seated at the thwart with articulated legs/boots, not floating above the boat" % String(actor_id)):
			return
	var flow := preview.get("hunt_flow") as Node
	var steering_pivot := boat.get_node("StarbuckSteeringOarPivot") as Node3D
	var fore_oar_pivot := boat.get_node("OarPivot_queequeg") as Node3D
	if not _expect(
		steering_pivot.get_meta("assigned_crew") == &"starbuck"
		and fore_oar_pivot.get_meta("assigned_crew") == &"queequeg",
		"initial steering/fore-oar props are assigned to the book-backed crew stations"
	):
		return
	preview.call("_animate_crew_station_swap")
	if not _expect(
		steering_pivot.visible
		and steering_pivot.get_meta("assigned_crew") == &"queequeg"
		and fore_oar_pivot.get_meta("assigned_crew") == &"starbuck",
		"the post-dart visual swap keeps the steering oar visible and reassigns both stations"
	):
		return
	flow.set("successful_dart_place_change_completed", true)
	var aft_steerer_skeleton := boat.get_node("CrewSilhouettePlaceholders/Crew_queequeg/CrewSkeleton") as Skeleton3D
	var steering_arm_bone := aft_steerer_skeleton.find_bone("upper_arm_port")
	var steering_arm_before := aft_steerer_skeleton.get_bone_pose_rotation(steering_arm_bone)
	preview.call("_tick_lookdev_rowing", 0.1, 1.0)
	var steering_arm_after := aft_steerer_skeleton.get_bone_pose_rotation(steering_arm_bone)
	if not _expect(absf(steering_arm_before.dot(steering_arm_after)) < 0.999, "after the dart, A/D steering animates Queequeg at the stern"):
		return
	flow.set("successful_dart_place_change_completed", false)
	preview.call("_reset_demo_crew_stations")
	var rowing_skeleton := boat.get_node("CrewSilhouettePlaceholders/Crew_unnamed_1/CrewSkeleton") as Skeleton3D
	var upper_arm_bone := rowing_skeleton.find_bone("upper_arm_port")
	var arm_before_row := rowing_skeleton.get_bone_pose_rotation(upper_arm_bone)
	var thigh_bone := rowing_skeleton.find_bone("thigh_port")
	var thigh_before_row := rowing_skeleton.get_bone_pose_rotation(thigh_bone)
	var spine_bone := rowing_skeleton.find_bone("spine")
	var spine_before_row := rowing_skeleton.get_bone_pose_rotation(spine_bone)
	flow.set("phase", 1)
	flow.set("_held_keys", {KEY_W: true})
	preview.call("_tick_lookdev_rowing", 0.1, 0.0)
	preview.call("_update_crew_brace_pose", 0.1)
	var arm_after_row := rowing_skeleton.get_bone_pose_rotation(upper_arm_bone)
	var thigh_after_row := rowing_skeleton.get_bone_pose_rotation(thigh_bone)
	var spine_after_row := rowing_skeleton.get_bone_pose_rotation(spine_bone)
	if not _expect(absf(arm_before_row.dot(arm_after_row)) < 0.999, "W rowing input animates a real crew skeleton arm bone"):
		return
	if not _expect(absf(thigh_before_row.dot(thigh_after_row)) < 0.9999, "W rowing input also drives a subtle seated leg/foot stroke"):
		return
	if not _expect(absf(spine_before_row.dot(spine_after_row)) < 0.9999, "rower torso cycle survives brace-pose updates"):
		return
	flow.set("_held_keys", {})
	var idle_head_bone := rowing_skeleton.find_bone("head")
	var idle_head_before := rowing_skeleton.get_bone_pose_rotation(idle_head_bone)
	preview.call("_tick_lookdev_rowing", 0.6, 0.0)
	var idle_head_after := rowing_skeleton.get_bone_pose_rotation(idle_head_bone)
	if not _expect(absf(idle_head_before.dot(idle_head_after)) < 0.999999, "crew head pose scans subtly while idle"):
		return
	var queequeg_skeleton := boat.get_node("CrewSilhouettePlaceholders/Crew_queequeg/CrewSkeleton") as Skeleton3D
	var throw_bone := queequeg_skeleton.find_bone("upper_arm_starboard")
	var arm_before_throw := queequeg_skeleton.get_bone_pose_rotation(throw_bone)
	var throw_windup: float = preview.call("_sample_queequeg_throw_pose", 0.25)
	var throw_release: float = preview.call("_sample_queequeg_throw_pose", 0.42)
	var throw_follow_through: float = preview.call("_sample_queequeg_throw_pose", 0.55)
	var throw_rest: float = preview.call("_sample_queequeg_throw_pose", 1.0)
	if not _expect(throw_windup < 0.0 and throw_release > 0.6 and throw_follow_through > 0.0 and absf(throw_rest) < 0.001, "throw has distinct wind-up, release, follow-through and recovery beats"):
		return
	flow.set("_held_keys", {})
	preview.set("queequeg_throw_elapsed", 0.21)
	preview.set("queequeg_throw_remaining", 0.21)
	preview.call("_tick_lookdev_rowing", 0.01, 0.0)
	var arm_after_throw := queequeg_skeleton.get_bone_pose_rotation(throw_bone)
	if not _expect(absf(arm_before_throw.dot(arm_after_throw)) < 0.999, "harpoon throw cue animates Queequeg's skeleton arm"):
		return
	var oar_port := boat.get_node_or_null("OarPivot_unnamed_1/OarShaft_unnamed_1") as MeshInstance3D
	var oar_starboard := boat.get_node_or_null("OarPivot_queequeg/OarBlade_queequeg") as MeshInstance3D
	var oar_pivots := boat.find_children("OarPivot_*", "Node3D", true, false)
	var wakes := boat.find_children("BoatWake_*", "MeshInstance3D", true, false)
	if not _expect(oar_pivots.size() == 4 and oar_port != null and oar_starboard != null, "four temporary demo rowers each have a moving oar"):
		return
	if not _expect(wakes.size() == 2, "subtle port/starboard wake strips are isolated to art mode"):
		return
	var harpoon := boat.get_node_or_null("HarpoonStowedArt")
	var harpoon_head := harpoon.get_node_or_null("ForgedIronHead") as MeshInstance3D if harpoon != null else null
	if not _expect(harpoon_head != null and harpoon_head.material_override.albedo_texture != null, "stowed ash-shaft harpoon has a textured forged-iron head"):
		return
	var flight_harpoon := preview.get_node_or_null("HarpoonFlightArt") as Node3D
	if not _expect(flight_harpoon != null and not flight_harpoon.visible, "throwing spear is a separate hidden visual, not a physics projectile"):
		return
	var player_camera := preview.get("player_camera") as Camera3D
	var queequeg_origin: Vector3 = preview.call("_get_queequeg_throw_origin")
	var queequeg: Node3D = preview.get("crew_actor_nodes").get(&"queequeg")
	if not _expect(queequeg_origin.distance_to(player_camera.global_position) > 0.5, "visual throw origin is separated from the player's camera aim ray"):
		return
	preview.call("_play_harpoon_throw_art", queequeg_origin, player_camera.global_position + Vector3(0.0, 0.0, -6.0))
	if not _expect(flight_harpoon.visible and not preview.get("harpoon_stowed_art").visible, "harpoon throw cue launches from Queequeg while aim remains player-controlled"):
		return
	preview.call("_tick_harpoon_throw_art", 1.0)
	if not _expect(not flight_harpoon.visible and preview.get("harpoon_stowed_art").visible, "harpoon throw cue resolves quickly and returns the stowed prop"):
		return
	var line := preview.get("tow_line_placeholder") as MeshInstance3D
	if not _expect(line != null and line.material_override.albedo_texture != null and line.mesh is CylinderMesh, "textured hemp is modeled as a round rope in art mode"):
		return
	var impact_ring := preview.get("harpoon_splash_disc") as MeshInstance3D
	if not _expect(impact_ring.mesh is TorusMesh, "harpoon water reaction uses a thin water ring in art mode"):
		return
	var splash := load("res://assets/whaleboat/textures/runtime/spout-splash-vfx-pixel.png") as Texture2D
	if not _expect(splash != null, "transparent spout/splash look-dev sprite imports"):
		return
	var whale_root := preview.get_node("WhaleSilhouettePlaceholder")
	var tail_fluke := whale_root.get_node_or_null("TailFlukeLookdev_port") as MeshInstance3D
	var pectoral_fin := whale_root.get_node_or_null("PectoralFinLookdev_starboard") as MeshInstance3D
	if not _expect(tail_fluke != null and pectoral_fin != null, "whale has modeled flukes and pectoral fins"):
		return
	var spout_sprite := whale_root.get_node_or_null("SpoutSplashArt") as Sprite3D
	var water_ring := whale_root.get_node_or_null("SpoutWaterDisturbanceRing") as MeshInstance3D
	var spout_blockout := whale_root.get_node_or_null("SpoutTelegraphPlaceholder") as MeshInstance3D
	if not _expect(spout_sprite != null and spout_sprite.texture == splash, "event-driven whale spout uses the splash art sprite"):
		return
	if not _expect(spout_sprite.visible and spout_blockout != null and not spout_blockout.visible, "live Spout call uses only the art sprite in look-dev mode"):
		return
	if not _expect(water_ring != null and water_ring.visible, "Spout call also disturbs the water surface around the whale"):
		return
	preview.call("_set_spout_cue", false)
	if not _expect(not spout_sprite.visible, "phase reset hides the spout art cue"):
		return
	preview.call("_set_spout_cue", true, 0.72)
	if not _expect(spout_sprite.visible and not spout_blockout.visible, "art-only Spout telegraph remains selected after reset"):
		return
	preview.call("_set_spout_cue", false)
	var camera := preview.get("player_camera") as Camera3D
	if not _expect(camera != null and is_equal_approx(camera.fov, 95.0), "approved camera contract is unchanged"):
		return
	if not _expect(not preview.has_node("TerminalRouteReturnPrompt"), "art preview adds no hunt HUD or subtitles"):
		return
	preview.call("_on_harpoon_result", true)
	if not _expect(float(preview.get("_whale_hit_reaction_remaining")) > 0.0, "hit cue starts a brief whale reaction"):
		return
	preview.call("_tick_whale_art_motion", 0.1)
	if not _expect(whale.position.y > 0.0, "hit reaction eases the whale body rather than snapping"):
		return
	var whale_before_escape: Vector3 = whale_root.global_position
	preview.call("_start_whale_escape_art")
	preview.call("_tick_whale_art_motion", 0.45)
	if not _expect(whale_root.global_position.distance_to(whale_before_escape) > 0.05, "escape cue animates a short dive and departure"):
		return
	preview.call("_tick_whale_art_motion", 0.5)
	if not _expect(not whale_root.visible, "escape art settles out of view after its short animation"):
		return

	print("Whaleboat look-dev smoke passed: five temporary Skeleton3D crew rigs, W/S bone animation, Queequeg throw bone, four rowers/oars, Starbuck steering, hull, rope, whale cues and gameplay contracts.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat art-preview smoke failed: " + message)
	quit(1)
	return false
