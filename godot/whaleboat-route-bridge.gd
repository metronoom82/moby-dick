extends Node

## Explicit boundary between the fixed-screen route and the existing 3D graybox hunt.
## The native 2D hunt remains directly startable as a look-dev prototype; route handoff stays unchanged.

const HUNT_SCENE := "res://godot/whaleboat-graybox.tscn"
const ROUTE_SCENE := "res://godot/main.tscn"

var hunt_active := false
var return_scene_id := ""
var return_spawn_id := ""
var last_outcome := ""


func begin_hunt(route_scene_id: String, route_spawn_id: String, scene_path: String = HUNT_SCENE) -> Error:
	if hunt_active:
		return ERR_BUSY
	if route_scene_id != "pequod-voyage-bridge" or scene_path not in ["", HUNT_SCENE]:
		return ERR_INVALID_PARAMETER
	return_scene_id = route_scene_id
	return_spawn_id = route_spawn_id
	last_outcome = ""
	hunt_active = true
	var error := get_tree().change_scene_to_file(HUNT_SCENE)
	if error != OK:
		hunt_active = false
		return_scene_id = ""
		return_spawn_id = ""
	return error


func finish_hunt(outcome: String) -> Error:
	if not hunt_active or outcome not in ["catch", "cut", "snapped", "towed", "capsized", "escaped"]:
		return ERR_INVALID_PARAMETER
	last_outcome = outcome
	hunt_active = false
	var error := get_tree().change_scene_to_file(ROUTE_SCENE)
	if error != OK:
		hunt_active = true
		last_outcome = ""
	return error


func consume_return_checkpoint() -> Dictionary:
	if return_scene_id.is_empty():
		return {}
	var checkpoint := {"sceneId": return_scene_id, "spawnId": return_spawn_id}
	return_scene_id = ""
	return_spawn_id = ""
	return checkpoint
