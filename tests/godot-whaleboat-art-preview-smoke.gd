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
	if not _expect(hull != null and hull.material_override.albedo_texture != null, "weathered oak material is used on visible hull"):
		return
	var whale := preview.get_node_or_null("WhaleSilhouettePlaceholder/BodyBlockout") as MeshInstance3D
	if not _expect(whale != null and whale.mesh is ArrayMesh, "whale uses the authored low-poly sperm-whale silhouette"):
		return
	if not _expect(whale.material_override.albedo_texture != null, "neutral whale-skin pixel texture is assigned"):
		return
	var crew := boat.get_node_or_null("CrewSilhouettePlaceholders")
	if not _expect(crew != null and crew.get_child_count() == 1, "preview contains one anonymous sculpted crew silhouette"):
		return
	var crew_torso := crew.get_node_or_null("AnonymousCrewLookdev/WoolCoatSilhouette") as MeshInstance3D
	if not _expect(crew_torso != null and crew_torso.material_override.albedo_texture != null, "crew coat has its wool pixel texture"):
		return
	var line := preview.get("tow_line_placeholder") as MeshInstance3D
	if not _expect(line != null and line.material_override.albedo_texture != null, "hemp texture is assigned to tow line"):
		return
	var splash := load("res://assets/whaleboat/textures/runtime/spout-splash-vfx-pixel.png") as Texture2D
	if not _expect(splash != null, "transparent spout/splash look-dev sprite imports"):
		return
	var whale_root := preview.get_node("WhaleSilhouettePlaceholder")
	var spout_sprite := whale_root.get_node_or_null("SpoutSplashArt") as Sprite3D
	var spout_blockout := whale_root.get_node_or_null("SpoutTelegraphPlaceholder") as MeshInstance3D
	if not _expect(spout_sprite != null and spout_sprite.texture == splash, "event-driven whale spout uses the splash art sprite"):
		return
	if not _expect(spout_sprite.visible and spout_blockout != null and not spout_blockout.visible, "live Spout call uses only the art sprite in look-dev mode"):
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

	print("Whaleboat art-preview smoke passed: ocean, oak, hemp, whale skin, wool, splash asset, low-poly whale and anonymous crew; gameplay camera/scene unchanged.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat art-preview smoke failed: " + message)
	quit(1)
	return false
