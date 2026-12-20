extends SceneTree


func _initialize() -> void:
	call_deferred("_run_smoke")


func _run_smoke() -> void:
	var game := load("res://godot/main.tscn").instantiate() as Node2D
	root.add_child(game)
	await process_frame

	if not _expect(game.get("current_scene_id") == "new-bedford-street", "New Bedford loads"):
		return
	if not _expect(game.get("background_texture") != null, "initial background loads"):
		return
	var start: Vector2 = game.get("player_position")
	if not _expect(game.call("_try_move", 10.0, 0.0), "walkable movement succeeds"):
		return
	if not _expect(game.get("player_position") != start, "movement updates the player anchor"):
		return

	game.set("player_position", Vector2(930, 465))
	var target: Dictionary = game.call("_nearby_object")
	if not _expect(target.get("id", "") == "spouter-inn-door", "inn door is interactable"):
		return
	game.call("_interact")
	if not _expect(game.get("dialogue_open"), "door opens its dialogue"):
		return
	game.call("_finish_dialogue")
	await process_frame
	if not _expect(game.get("current_scene_id") == "spouter-inn-common-room", "door transition loads the inn"):
		return

	game.set("player_position", Vector2(1265, 590))
	target = game.call("_nearby_object")
	if not _expect(target.get("id", "") == "peter-coffin", "Peter is interactable"):
		return
	game.call("_interact")
	if not _expect(game.get("progress_flags").get("peterSpoken", false), "Peter's story flag is set"):
		return
	game.call("_finish_dialogue")

	game.set("player_position", Vector2(896, 477))
	target = game.call("_nearby_object")
	if not _expect(target.get("id", "") == "stairs-to-bedroom", "spoken-to flag unlocks the stairs"):
		return
	game.call("_interact")
	game.call("_finish_dialogue")
	await process_frame
	if not _expect(game.get("current_scene_id") == "spouter-inn-bedroom", "stair transition loads the bedroom"):
		return

	game.call("_load_scene", "pequod-masthead-watch")
	if not _expect(game.get("water_sprite").visible, "masthead water mask is enabled"):
		return
	if not _expect(game.get("water_material") != null, "masked water shader is created"):
		return

	print("Godot runtime smoke passed: boot, movement, interaction, flags, scene transitions, masked water.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("Godot smoke test failed: " + message)
	quit(1)
	return false
