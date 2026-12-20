extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var start_error := change_scene_to_file("res://godot/main.tscn")
	if not _expect(start_error == OK, "route main scene starts"):
		return
	await process_frame
	await process_frame
	var game := _find_root_child("MobyDickGodot")
	if not _expect(game != null, "route main scene is active"):
		return
	if not _expect(game.get("current_scene_id") == "new-bedford-street", "route boots at its normal start"):
		return

	game.get("progress_flags")["pequodUnderway"] = true
	game.get("progress_flags")["ahabFirstSeen"] = true
	game.get("progress_flags")["quarterDeckSpeechHeard"] = true
	game.call("_load_scene", "pequod-voyage-bridge")
	var sighting: Dictionary = _find_object(game, "first-whale-watch")
	if not _expect(not sighting.is_empty(), "canonical first-sighting beat exists"):
		return
	game.set("player_position", Vector2(400, 700))
	game.call("_interact")
	if not _expect(game.get("dialogue_open"), "first sighting remains an authored dialogue beat"):
		return
	if not _expect(game.get("progress_flags").get("firstWhaleSightingReady", false), "sighting flag is set before launch"):
		return
	if not _expect(not get_root_bridge().get("hunt_active"), "hunt waits until the sighting dialogue is acknowledged"):
		return
	game.call("_finish_dialogue")
	await process_frame
	await process_frame

	var hunt := _find_root_child("WhaleboatGraybox")
	if not _expect(hunt != null, "canonical route enters the separate 3D graybox scene"):
		return
	if not _expect(get_root_bridge().get("hunt_active"), "handoff records an active hunt"):
		return
	if not _expect(get_root_bridge().get("return_scene_id") == "pequod-voyage-bridge", "handoff stores the return route checkpoint"):
		return
	if not _expect(get_root_bridge().get("return_spawn_id") == "from-whaleboat", "handoff stores the authored return spawn"):
		return
	if not _expect(hunt.get("route_exit_prompt") != null, "integrated hunt prepares a post-outcome return affordance"):
		return
	if not _expect(not hunt.get("route_exit_prompt").visible, "return prompt stays hidden during the hunt (no HUD/subtitles)"):
		return
	var expected_slugs := ["catch", "cut", "snapped", "towed", "capsized", "escaped"]
	for index in range(expected_slugs.size()):
		if not _expect(hunt.call("_outcome_slug", index) == expected_slugs[index], "all six terminal outcomes map across the route boundary"):
			return

	hunt.get("hunt_flow").set("last_outcome", 1)
	hunt.call("_on_hunt_outcome_requested", 1) # Cut; post-hunt prompt only, never shown during play.
	if not _expect(hunt.get("route_exit_prompt").visible, "terminal return prompt is shown after an outcome"):
		return
	var return_key := InputEventKey.new()
	return_key.keycode = KEY_ENTER
	return_key.pressed = true
	hunt.call("_unhandled_input", return_key)
	await process_frame
	await process_frame

	game = _find_root_child("MobyDickGodot")
	if not _expect(game != null, "terminal result returns to the fixed-screen route"):
		return
	if not _expect(game.get("current_scene_id") == "pequod-voyage-bridge", "route checkpoint is restored rather than restarting the prologue"):
		return
	if not _expect(game.get("progress_flags").get("firstWhaleSightingReady", false), "canonical progress flags survive the handoff"):
		return
	if not _expect(str(get_root_bridge().get("last_outcome")) == "cut", "terminal outcome crosses the boundary"):
		return
	if not _expect("lijn gekapt" in str(game.get("objective_label").text), "route reports the outcome after the hunt"):
		return

	game.set("player_position", Vector2(400, 700))
	var retry: Dictionary = game.call("_nearby_object")
	if not _expect(retry.get("id", "") == "whaleboat-hunt-retry", "deck retry hotspot is available at the checkpoint"):
		return
	game.call("_interact")
	await process_frame
	await process_frame
	hunt = _find_root_child("WhaleboatGraybox")
	if not _expect(hunt != null and get_root_bridge().get("hunt_active"), "retry starts a fresh isolated hunt"):
		return
	if not _expect(str(get_root_bridge().get("last_outcome")).is_empty(), "retry clears the prior result"):
		return

	print("Whaleboat route integration passed: first-sighting handoff, isolated hunt, outcome return, preserved checkpoint, and retry.")
	quit(0)


func _find_object(game: Node, object_id: String) -> Dictionary:
	for object in game.get("scene_data").get("objects", []):
		if object.get("id", "") == object_id:
			return object
	return {}


func _find_root_child(node_name: String) -> Node:
	for child in root.get_children():
		if child.name == node_name:
			return child
	return null


func get_root_bridge() -> Node:
	return root.get_node("WhaleboatRouteBridge")


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Whaleboat route integration failed: " + message)
	quit(1)
	return false
