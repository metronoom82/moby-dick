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
	if not _expect(crew != null and crew.get_child_count() == 4, "preview contains four anonymous seated crew figures"):
		return
	for crew_index in range(4):
		var crew_figure := crew.get_node_or_null("AnonymousCrewLookdev_%02d" % (crew_index + 1))
		var crew_torso := crew_figure.get_node_or_null("WoolCoatSilhouette") as MeshInstance3D if crew_figure != null else null
		var crew_hand := crew_figure.get_node_or_null("Hand_port") as MeshInstance3D if crew_figure != null else null
		if not _expect(crew_torso != null and crew_torso.material_override.albedo_texture != null, "crew %d has textured wool clothing" % (crew_index + 1)):
			return
		if not _expect(crew_hand != null, "crew %d has visible arm/hand pose detail" % (crew_index + 1)):
			return
		var deck_boot := crew_figure.get_node_or_null("DeckBoot_port") as MeshInstance3D
		if not _expect(deck_boot != null and crew_figure.position.y <= 0.6, "crew %d is seated at the thwart with legs/boots, not floating above the boat" % (crew_index + 1)):
			return
		var approximate_boot_bottom: float = crew_figure.position.y + deck_boot.position.y - deck_boot.scale.y
		if not _expect(approximate_boot_bottom >= 0.42 and approximate_boot_bottom <= 0.53, "crew %d boots sit near the boat floor" % (crew_index + 1)):
			return
	var oar_port := boat.get_node_or_null("OarPivot_port_1/OarShaft_port") as MeshInstance3D
	var oar_starboard := boat.get_node_or_null("OarPivot_starboard_2/OarBlade_starboard") as MeshInstance3D
	var oar_pivots := boat.find_children("OarPivot_*", "Node3D", true, false)
	var wakes := boat.find_children("BoatWake_*", "MeshInstance3D", true, false)
	if not _expect(oar_pivots.size() == 4 and oar_port != null and oar_starboard != null, "four port/starboard oars are built across both rowing benches"):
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
	preview.call("_play_harpoon_throw_art", player_camera.global_position, player_camera.global_position + Vector3(0.0, 0.0, -6.0))
	if not _expect(flight_harpoon.visible, "harpoon throw cue starts from the helmsman camera"):
		return
	preview.call("_tick_harpoon_throw_art", 1.0)
	if not _expect(not flight_harpoon.visible, "harpoon throw cue resolves quickly and hides"):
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

	print("Whaleboat production look-dev smoke passed: curved hull, four crew/oars, wake, stowed/thrown harpoon, rope, whale anatomy, live water cues, whale reactions and unchanged gameplay contracts.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat art-preview smoke failed: " + message)
	quit(1)
	return false
