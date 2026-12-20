extends Node2D

## First Godot port slice for the existing fixed-screen adventure.
## The JSON sidecars remain the authority for scene pixels, collisions and depth.

const SCENE_ROOT := "res://assets/"
const SAVE_PATH := "user://moby-dick-progress-v1.json"
const DEFAULT_SCENE := "new-bedford-street"

var scene_data: Dictionary = {}
var sprite_data: Dictionary = {}
var journal_data: Dictionary = {}
var progress_flags: Dictionary = {}
var journal_ids: Array[String] = []
var current_scene_id := ""
var player_position := Vector2.ZERO
var player_facing := "down"
var player_moving := false
var player_running := false
var player_pose := 0
var player_pose_clock := 0.0
var animation_duration := 0.15
var debug_geometry := false
var dialogue_open := false
var pending_transition: Dictionary = {}
var pending_handoff: Dictionary = {}
var pending_choices: Array = []
var held_keys: Dictionary = {}
var background_texture: Texture2D
var player_texture: Texture2D
var water_material: ShaderMaterial
var water_animation_speed := 0.22
var npc_textures: Dictionary = {}

var background_sprite: Sprite2D
var water_sprite: Sprite2D
var debug_layer: Node2D
var prompt_label: Label
var objective_label: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var choices_label: Label
var journal_panel: PanelContainer
var journal_label: Label


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_create_scene_nodes()
	_create_ui()
	_load_save()
	_load_static_data()
	var checkpoint: Dictionary = {}
	var route_bridge := get_node_or_null("/root/WhaleboatRouteBridge")
	if route_bridge != null:
		checkpoint = route_bridge.call("consume_return_checkpoint")
	_load_scene(
		str(checkpoint.get("sceneId", DEFAULT_SCENE)),
		str(checkpoint.get("spawnId", ""))
	)


func _create_scene_nodes() -> void:
	background_sprite = Sprite2D.new()
	background_sprite.name = "Background"
	background_sprite.centered = false
	background_sprite.z_index = -1000
	background_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(background_sprite)

	water_sprite = Sprite2D.new()
	water_sprite.name = "MaskedWaterShimmer"
	water_sprite.centered = false
	water_sprite.z_index = -900
	water_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(water_sprite)

	debug_layer = Node2D.new()
	debug_layer.name = "GeometryDebug"
	debug_layer.z_index = 1000
	debug_layer.visible = false
	add_child(debug_layer)


func _create_ui() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "GameUI"
	add_child(canvas)

	objective_label = Label.new()
	objective_label.position = Vector2(24, 20)
	objective_label.size = Vector2(820, 54)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.add_theme_color_override("font_color", Color("#f4ead5"))
	objective_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	objective_label.add_theme_constant_override("shadow_offset_x", 2)
	objective_label.add_theme_constant_override("shadow_offset_y", 2)
	canvas.add_child(objective_label)

	prompt_label = Label.new()
	prompt_label.position = Vector2(24, 68)
	prompt_label.size = Vector2(760, 36)
	prompt_label.add_theme_color_override("font_color", Color("#fff0c8"))
	canvas.add_child(prompt_label)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.position = Vector2(28, 548)
	dialogue_panel.size = Vector2(1309, 194)
	dialogue_panel.visible = false
	canvas.add_child(dialogue_panel)
	var dialogue_box := VBoxContainer.new()
	dialogue_panel.add_child(dialogue_box)
	dialogue_label = Label.new()
	dialogue_label.custom_minimum_size = Vector2(1260, 92)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_box.add_child(dialogue_label)
	choices_label = Label.new()
	choices_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_box.add_child(choices_label)

	journal_panel = PanelContainer.new()
	journal_panel.position = Vector2(850, 26)
	journal_panel.size = Vector2(485, 700)
	journal_panel.visible = false
	canvas.add_child(journal_panel)
	journal_label = Label.new()
	journal_label.position = Vector2(14, 12)
	journal_label.size = Vector2(450, 670)
	journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_panel.add_child(journal_label)


func _load_static_data() -> void:
	sprite_data = _read_json(SCENE_ROOT + "ishmael-spritesheet.json")
	journal_data = _read_json(SCENE_ROOT + "journal-entries.json")


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Missing JSON data: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Invalid JSON object: " + path)
		return {}
	return parsed


func _load_scene(scene_id: String, spawn_id: String = "") -> void:
	var next_scene := _read_json(SCENE_ROOT + scene_id + ".json")
	if next_scene.is_empty():
		return
	var background: Dictionary = next_scene.get("background", {})
	var texture_path := SCENE_ROOT + str(background.get("file", ""))
	var texture := load(texture_path) as Texture2D
	if texture == null:
		push_error("Missing scene background: " + texture_path)
		return

	scene_data = next_scene
	current_scene_id = scene_id
	background_texture = texture
	background_sprite.texture = texture
	background_sprite.position = Vector2.ZERO
	background_sprite.z_index = -1000
	_clear_children(debug_layer)
	_setup_water_animation()

	var spawn: Dictionary = scene_data.get("player", {}).get("start", {})
	if not spawn_id.is_empty():
		spawn = scene_data.get("spawns", {}).get(spawn_id, spawn)
	player_position = Vector2(float(spawn.get("x", 0)), float(spawn.get("y", 0)))
	player_facing = str(scene_data.get("player", {}).get("startFacing", player_facing))
	player_moving = false
	player_pose = 0
	player_pose_clock = 0.0
	pending_transition.clear()
	pending_handoff.clear()
	dialogue_open = false
	dialogue_panel.visible = false
	journal_panel.visible = false
	held_keys.clear()

	_build_actor_sprites()
	_build_debug_geometry()
	queue_redraw()
	_update_objective()
	_update_journal()


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _build_actor_sprites() -> void:
	if sprite_data.is_empty():
		return
	player_texture = load(SCENE_ROOT + str(sprite_data.get("file", ""))) as Texture2D
	if player_texture == null:
		push_error("Missing Ishmael sprite sheet")
	npc_textures.clear()
	for npc in scene_data.get("npcs", []):
		var path := str(npc.get("sprite", ""))
		var texture := load(SCENE_ROOT + path) as Texture2D
		if texture == null:
			push_error("Missing NPC sprite: " + path)
		else:
			npc_textures[str(npc.get("id", path))] = texture


func _setup_water_animation() -> void:
	water_sprite.texture = null
	water_sprite.material = null
	water_sprite.visible = false
	water_material = null
	water_animation_speed = 0.22
	var layers: Dictionary = scene_data.get("animationLayers", {})
	for layer_id in layers:
		var config: Dictionary = layers[layer_id]
		if not bool(config.get("enabled", false)) or str(config.get("type", "")) != "water-shimmer":
			continue
		var mask_path := SCENE_ROOT + str(config.get("maskFile", ""))
		var mask := load(mask_path) as Texture2D
		if mask == null:
			push_warning("Missing water animation mask: " + mask_path)
			return
		water_sprite.texture = mask
		water_animation_speed = float(config.get("speed", 0.22))
		water_sprite.position = Vector2.ZERO
		water_sprite.visible = true
		var shader := Shader.new()
		shader.code = """shader_type canvas_item;
uniform float phase = 0.0;
void fragment() {
	float mask_alpha = texture(TEXTURE, UV).a;
	float wave_a = sin(UV.y * 285.0 + UV.x * 19.0 - phase * 1.35);
	float wave_b = sin(UV.y * 171.0 - UV.x * 11.0 + phase * 0.82);
	float crest = smoothstep(0.91, 0.985, wave_a) * 0.72 + smoothstep(0.955, 0.998, wave_b) * 0.28;
	COLOR = vec4(0.72, 0.87, 0.86, mask_alpha * crest * 0.075);
}"""
		water_material = ShaderMaterial.new()
		water_material.shader = shader
		water_sprite.material = water_material
		return


func _build_debug_geometry() -> void:
	var ground := _points_from_json(scene_data.get("ground", {}).get("walkablePolygon", []))
	if ground.size() >= 3:
		var ground_overlay := Polygon2D.new()
		ground_overlay.name = "WalkableArea"
		ground_overlay.polygon = ground
		ground_overlay.color = Color(0.05, 0.85, 0.72, 0.18)
		debug_layer.add_child(ground_overlay)
	for prop in scene_data.get("props", []):
		var collision := _points_from_json(prop.get("solidPolygon", []))
		if collision.size() < 3:
			continue
		var overlay := Polygon2D.new()
		overlay.name = "Collision_" + str(prop.get("id", "prop"))
		overlay.polygon = collision
		overlay.color = Color(1.0, 0.15, 0.1, 0.3)
		debug_layer.add_child(overlay)


func _points_from_json(source: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for value in source:
		if value is Dictionary:
			result.append(Vector2(float(value.get("x", 0)), float(value.get("y", 0))))
	return result


func _process(delta: float) -> void:
	if water_material != null:
		water_material.set_shader_parameter(
			"phase", float(Time.get_ticks_msec()) / 1000.0 * water_animation_speed
		)
	if scene_data.is_empty() or dialogue_open or journal_panel.visible:
		return
	_update_player(delta)
	_update_interaction_prompt()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	var key := int(key_event.physical_keycode)
	if key_event.pressed and not key_event.echo and _handle_pressed_key(key):
		return
	if key_event.pressed:
		held_keys[key] = true
	else:
		held_keys.erase(key)


func _handle_pressed_key(key: int) -> bool:
	var handled := true
	if key == KEY_F3:
		debug_geometry = not debug_geometry
		debug_layer.visible = debug_geometry
	elif key == KEY_J:
		journal_panel.visible = not journal_panel.visible
		_update_journal()
	elif key == KEY_ESCAPE:
		if journal_panel.visible:
			journal_panel.visible = false
		elif dialogue_open:
			_finish_dialogue()
	elif journal_panel.visible:
		pass
	elif key in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		if dialogue_open:
			_finish_dialogue()
		else:
			_interact()
	elif dialogue_open and key >= KEY_1 and key <= KEY_9:
		_choose_dialogue_option(key - KEY_1)
	else:
		handled = false
	return handled


func _update_player(delta: float) -> void:
	var dx := int(_is_held(KEY_D) or _is_held(KEY_RIGHT)) - int(_is_held(KEY_A) or _is_held(KEY_LEFT))
	var dy := int(_is_held(KEY_S) or _is_held(KEY_DOWN)) - int(_is_held(KEY_W) or _is_held(KEY_UP))
	player_moving = dx != 0 or dy != 0
	player_running = _is_held(KEY_SHIFT)
	if player_moving:
		var direction := Vector2(dx, dy).normalized()
		var speed_key := "runSpeed" if player_running else "walkSpeed"
		var speed_default := 188 if player_running else 112
		var speed := float(scene_data.get("player", {}).get(speed_key, speed_default))
		var distance := speed * minf(delta, 0.05)
		var steps := maxi(1, ceili(distance / 7.0))
		for step in range(steps):
			_try_move(direction.x * distance / steps, 0)
			_try_move(0, direction.y * distance / steps)
		if absf(direction.x) > absf(direction.y):
			player_facing = "left" if direction.x < 0 else "right"
		else:
			player_facing = "up" if direction.y < 0 else "down"
		var animation: Dictionary = sprite_data.get("animation", {})
		var frame_time_key := "runFrameDurationMs" if player_running else "walkFrameDurationMs"
		var frame_time_default := 95 if player_running else 150
		animation_duration = float(animation.get(frame_time_key, frame_time_default)) / 1000.0
		player_pose_clock += delta
		while player_pose_clock >= animation_duration:
			player_pose_clock -= animation_duration
			var columns: Array = sprite_data.get("walkColumns", [1, 2, 3, 4, 5, 6])
			player_pose = (player_pose + 1) % maxi(1, columns.size())
	else:
		player_pose = 0
		player_pose_clock = 0.0
	queue_redraw()


func _is_held(key: int) -> bool:
	return held_keys.has(key)


func _try_move(dx: float, dy: float) -> bool:
	var candidate := player_position + Vector2(dx, dy)
	var walkable := _points_from_json(scene_data.get("ground", {}).get("walkablePolygon", []))
	var radius := _player_radius()
	if walkable.size() < 3 or not Geometry2D.is_point_in_polygon(candidate, walkable):
		return false
	for index in range(walkable.size()):
		var edge_distance := _distance_to_segment(
			candidate, walkable[index], walkable[(index + 1) % walkable.size()]
		)
		if edge_distance < radius:
			return false
	for prop in scene_data.get("props", []):
		var solid := _points_from_json(prop.get("solidPolygon", []))
		if solid.size() >= 3 and _circle_touches_polygon(candidate, radius, solid):
			return false
	player_position = candidate
	return true


func _circle_touches_polygon(center: Vector2, radius: float, polygon: PackedVector2Array) -> bool:
	if Geometry2D.is_point_in_polygon(center, polygon):
		return true
	for index in range(polygon.size()):
		var edge_distance := _distance_to_segment(
			center, polygon[index], polygon[(index + 1) % polygon.size()]
		)
		if edge_distance <= radius:
			return true
	return false


func _distance_to_segment(point: Vector2, a: Vector2, b: Vector2) -> float:
	var edge := b - a
	var length_squared := edge.length_squared()
	var weight := (
		0.0
		if length_squared == 0.0
		else clampf((point - a).dot(edge) / length_squared, 0.0, 1.0)
	)
	return point.distance_to(a + edge * weight)


func _player_radius() -> float:
	var radii: Dictionary = scene_data.get("player", {}).get("collisionRadius", {})
	var depth := _depth()
	return lerpf(float(radii.get("far", 11)), float(radii.get("near", 34)), depth)


func _depth() -> float:
	var config: Dictionary = scene_data.get("player", {}).get("depthScale", {})
	var far_y := float(config.get("farY", 421))
	var near_y := float(config.get("nearY", 690))
	return clampf((player_position.y - far_y) / (near_y - far_y), 0.0, 1.0)


func _perspective_scale() -> float:
	var config: Dictionary = scene_data.get("player", {}).get("depthScale", {})
	var curve: Dictionary = config.get("curve", {})
	var far_y := float(config.get("farY", 421))
	var near_y := float(config.get("nearY", 690))
	var preserve := float(curve.get("preserveNearFraction", 0.7))
	var breakpoint_scale := float(curve.get("preservedBreakpointScale", 1.248))
	var far_scale := float(config.get("farScale", 1.0))
	var near_scale := float(config.get("nearScale", 1.55))
	var exponent := float(curve.get("farEaseExponent", 0.72))
	var scale_at_y: Callable = func(sample_y: float) -> float:
		var sample_depth := clampf((sample_y - far_y) / maxf(near_y - far_y, 0.0001), 0.0, 1.0)
		if sample_depth >= preserve:
			return breakpoint_scale + (
				((sample_depth - preserve) / maxf(1.0 - preserve, 0.0001))
				* (near_scale - breakpoint_scale)
			)
		var eased := pow(sample_depth / maxf(preserve, 0.0001), exponent)
		return far_scale + eased * (breakpoint_scale - far_scale)
	var result: float = float(scale_at_y.call(player_position.y))
	for zone in config.get("scaleZones", []):
		if (
			player_position.x < float(zone.get("xMin", 0))
			or player_position.y < float(zone.get("yMin", 0))
			or player_position.y >= float(zone.get("referenceY", 0))
		):
			continue
		var zone_width := float(zone.get("xMax", 1)) - float(zone.get("xMin", 0))
		var progress := clampf(
			(player_position.x - float(zone.get("xMin", 0))) / maxf(zone_width, 0.0001),
			0.0,
			1.0
		)
		var blend := progress * progress * (3.0 - 2.0 * progress)
		var reference_scale: float = float(
			scale_at_y.call(float(zone.get("referenceY", player_position.y)))
		)
		result += (reference_scale - result) * blend
	return result * float(scene_data.get("player", {}).get("renderScaleMultiplier", 1.0))


func _draw() -> void:
	if scene_data.is_empty() or background_texture == null:
		return
	var actors: Array[Dictionary] = []
	for npc in scene_data.get("npcs", []):
		if _npc_is_visible(npc):
			var anchor: Dictionary = npc.get("anchor", {})
			actors.append({"kind": "npc", "data": npc, "y": float(anchor.get("y", 0))})
	actors.append({"kind": "player", "data": {}, "y": player_position.y})
	actors.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.get("y", 0)) < float(b.get("y", 0))
	)
	for actor in actors:
		if actor["kind"] == "player":
			_draw_player_actor()
			_draw_foreground_for_actor(player_position.y, [])
		else:
			var npc: Dictionary = actor["data"]
			_draw_npc_actor(npc)
			_draw_foreground_for_actor(float(actor["y"]), npc.get("occlusionPropIds", []))


func _draw_player_actor() -> void:
	if player_texture == null:
		return
	var directions: Array = sprite_data.get("directionsByRow", ["up", "right", "down", "left"])
	var row := maxi(0, directions.find(player_facing))
	var frame: Dictionary = sprite_data.get("frameSize", {"width": 160, "height": 260})
	var columns: Array = sprite_data.get("walkColumns", [1, 2, 3, 4, 5, 6])
	var column := int(sprite_data.get("idleColumn", 0))
	if player_moving and not columns.is_empty():
		column = int(columns[player_pose % columns.size()])
	var frame_width := float(frame.get("width", 160))
	var frame_height := float(frame.get("height", 260))
	var scale_value := _perspective_scale()
	var anchors: Array = sprite_data.get("footAnchorYByFrame", [])
	var anchor_y := float(sprite_data.get("frameAnchor", {}).get("y", frame_height))
	if row < anchors.size() and column < anchors[row].size():
		anchor_y = float(anchors[row][column])
	var anchor_x := float(sprite_data.get("frameAnchor", {}).get("x", frame_width / 2.0))
	var destination := Rect2(
		player_position - Vector2(anchor_x, anchor_y) * scale_value,
		Vector2(frame_width, frame_height) * scale_value
	)
	var region := Rect2(column * frame_width, row * frame_height, frame_width, frame_height)
	draw_set_transform(
		Vector2(player_position.x, player_position.y - 2.0 * scale_value),
		0.0,
		Vector2(14.0 * scale_value, 3.0 * scale_value)
	)
	draw_circle(Vector2.ZERO, 1.0, Color(0.055, 0.074, 0.074, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_texture_rect_region(player_texture, destination, region, Color.WHITE, false)


func _draw_npc_actor(npc: Dictionary) -> void:
	var texture: Texture2D = npc_textures.get(str(npc.get("id", "")))
	if texture == null:
		return
	var anchor: Dictionary = npc.get("anchor", {})
	var height := float(npc.get("heightPx", 160))
	var width := height * texture.get_width() / maxf(float(texture.get_height()), 1.0)
	var position := Vector2(
		float(anchor.get("x", 0)) - width * 0.5,
		float(anchor.get("y", 0)) - height
	)
	draw_texture_rect(texture, Rect2(position, Vector2(width, height)), false, Color.WHITE)


func _draw_foreground_for_actor(actor_y: float, explicit_prop_ids: Array) -> void:
	for prop in scene_data.get("props", []):
		var polygon := _points_from_json(prop.get("occlusionPolygon", []))
		if polygon.size() < 3:
			continue
		var occludes: bool
		if explicit_prop_ids.is_empty():
			occludes = actor_y < float(prop.get("depthY", 0))
		else:
			occludes = explicit_prop_ids.has(str(prop.get("id", "")))
		if not occludes:
			continue
		var bg_data: Dictionary = scene_data.get("background", {})
		var background_size := Vector2(
			float(bg_data.get("width", 1365)),
			float(bg_data.get("height", 768))
		)
		var colors := PackedColorArray()
		var uvs := PackedVector2Array()
		for point in polygon:
			colors.append(Color.WHITE)
			uvs.append(Vector2(point.x / background_size.x, point.y / background_size.y))
		draw_polygon(polygon, colors, uvs, background_texture)


func _npc_is_visible(npc: Dictionary) -> bool:
	var condition := str(npc.get("visibleWhen", "always"))
	return condition == "always" or bool(progress_flags.get(condition, false))


func _update_interaction_prompt() -> void:
	var target := _nearby_object()
	if target.is_empty():
		prompt_label.text = "WASD/bewegen · E/interactie · J/logboek · F3/geometry"
		return
	prompt_label.text = "E · " + str(target.get("prompt", "Onderzoek " + str(target.get("label", ""))))


func _nearby_object() -> Dictionary:
	var best: Dictionary = {}
	var best_distance := INF
	var objects: Array = scene_data.get("objects", [])
	for object in objects:
		if not object is Dictionary or not _object_available(object):
			continue
		var raw_dialogue: Variant = object.get("dialogue", null)
		var raw_transition: Variant = object.get("transition", null)
		var raw_choices: Variant = object.get("choices", null)
		var raw_action: Variant = object.get("action", null)
		var raw_handoff: Variant = object.get("godotHandoff", null)
		var can_interact: bool = (
			(raw_dialogue is String and not raw_dialogue.is_empty())
			or (raw_transition is Dictionary and not raw_transition.is_empty())
			or (raw_action is String and not raw_action.is_empty())
			or (raw_choices is Array and not raw_choices.is_empty())
			or (raw_handoff is Dictionary and not raw_handoff.is_empty())
		)
		if not can_interact:
			continue
		var anchor: Dictionary = object.get("anchor", {})
		var target := Vector2(float(anchor.get("x", 0)), float(anchor.get("y", 0)))
		var distance := player_position.distance_to(target)
		if distance <= float(object.get("interactionRadius", 0)) and distance < best_distance:
			best = object
			best_distance = distance
	return best


func _object_available(object: Dictionary) -> bool:
	var available_when := str(object.get("availableWhen", ""))
	var unavailable_when := str(object.get("unavailableWhen", ""))
	if not available_when.is_empty() and not bool(progress_flags.get(available_when, false)):
		return false
	if not unavailable_when.is_empty() and bool(progress_flags.get(unavailable_when, false)):
		return false
	return true


func _interact() -> void:
	var object := _nearby_object()
	if object.is_empty():
		return
	if object.get("action", "") == "queequeg-arrives":
		progress_flags["queequegArrived"] = true
	var flag := str(object.get("setFlag", ""))
	if not flag.is_empty():
		progress_flags[flag] = true
	var journal_entry := str(object.get("journalEntry", ""))
	if not journal_entry.is_empty():
		_add_journal_entry(journal_entry)
	var raw_transition: Variant = object.get("transition", {})
	pending_transition = raw_transition if raw_transition is Dictionary else {}
	var raw_handoff: Variant = object.get("godotHandoff", {})
	pending_handoff = raw_handoff if raw_handoff is Dictionary else {}
	var raw_choices: Variant = object.get("choices", [])
	pending_choices = raw_choices if raw_choices is Array else []
	var raw_dialogue: Variant = object.get("dialogue", "")
	var dialogue_text: String = raw_dialogue if raw_dialogue is String else ""
	_update_objective()
	queue_redraw()
	if dialogue_text.is_empty() and pending_choices.is_empty():
		if not pending_transition.is_empty():
			_save_progress()
			var next_scene := str(pending_transition.get("sceneId", ""))
			var next_spawn := str(pending_transition.get("spawnId", ""))
			_load_scene(next_scene, next_spawn)
			return
		if not pending_handoff.is_empty():
			_save_progress()
			_start_route_handoff(pending_handoff)
			return
	dialogue_open = true
	dialogue_panel.visible = true
	dialogue_label.text = dialogue_text
	choices_label.text = _format_choices(pending_choices)
	_save_progress()


func _format_choices(choices: Array) -> String:
	var lines: PackedStringArray = []
	for index in range(choices.size()):
		var choice: Dictionary = choices[index]
		lines.append("%d. %s" % [index + 1, str(choice.get("label", "Verder"))])
	if not lines.is_empty():
		lines.append("Kies een nummer; E/Enter bevestigt of sluit.")
	return "\n".join(lines)


func _choose_dialogue_option(index: int) -> void:
	if index < 0 or index >= pending_choices.size():
		return
	var choice: Dictionary = pending_choices[index]
	var available_when := str(choice.get("availableWhen", ""))
	if not available_when.is_empty() and not bool(progress_flags.get(available_when, false)):
		dialogue_label.text = str(
			choice.get("lockedResponse", "Ik weet nog niet genoeg om dit te kiezen.")
		)
		return
	var flag := str(choice.get("setFlag", ""))
	if not flag.is_empty():
		progress_flags[flag] = true
	var journal_entry := str(choice.get("journalEntry", ""))
	if not journal_entry.is_empty():
		_add_journal_entry(journal_entry)
	dialogue_label.text = str(choice.get("response", ""))
	_update_objective()
	queue_redraw()
	pending_transition = choice.get("transition", {})
	if not pending_transition.is_empty():
		pending_choices.clear()
		choices_label.text = "E/Enter om door te gaan."
	_save_progress()


func _finish_dialogue() -> void:
	dialogue_open = false
	dialogue_panel.visible = false
	if not pending_transition.is_empty():
		var transition := pending_transition
		pending_transition = {}
		_load_scene(str(transition.get("sceneId", "")), str(transition.get("spawnId", "")))
	elif not pending_handoff.is_empty():
		var handoff := pending_handoff
		pending_handoff = {}
		_start_route_handoff(handoff)
	else:
		pending_choices.clear()
	queue_redraw()


func _start_route_handoff(handoff: Dictionary) -> void:
	var route_bridge := get_node_or_null("/root/WhaleboatRouteBridge")
	if route_bridge == null:
		push_error("Whaleboat route handoff is unavailable; check the project autoload.")
		return
	var result: int = route_bridge.call(
		"begin_hunt",
		str(handoff.get("returnSceneId", "pequod-voyage-bridge")),
		str(handoff.get("returnSpawnId", "from-whaleboat")),
		str(handoff.get("scenePath", ""))
	)
	if result != OK:
		push_error("Could not start the whaleboat scene (error %d)." % result)
		prompt_label.text = "Sloepjacht kon niet worden gestart; de route blijft behouden."


func _load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if parsed is Dictionary:
		progress_flags = parsed.get("flags", {})
		journal_ids.assign(parsed.get("journalEntries", []))


func _save_progress() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write Moby Dick save: " + SAVE_PATH)
		return
	file.store_string(JSON.stringify({"flags": progress_flags, "journalEntries": journal_ids}))


func _add_journal_entry(entry_id: String) -> void:
	if entry_id.is_empty() or journal_ids.has(entry_id):
		return
	journal_ids.append(entry_id)
	_save_progress()
	_update_journal()


func _update_journal() -> void:
	if journal_label == null:
		return
	var entries: Array = journal_data.get("entries", [])
	var by_id: Dictionary = {}
	for entry in entries:
		by_id[str(entry.get("id", ""))] = entry
	var lines := PackedStringArray(["ISHMAELS LOGBOEK", ""])
	for entry_id in journal_ids:
		if by_id.has(entry_id):
			var entry: Dictionary = by_id[entry_id]
			lines.append(str(entry.get("category", "")) + " · " + str(entry.get("title", "")))
			lines.append(str(entry.get("summary", "")))
			lines.append("")
	journal_label.text = "\n".join(lines)


func _update_objective() -> void:
	var objective := str(scene_data.get("objective", ""))
	for item in scene_data.get("objectiveByState", []):
		if bool(progress_flags.get(str(item.get("flag", "")), false)):
			objective = str(item.get("text", objective))
	var route_bridge := get_node_or_null("/root/WhaleboatRouteBridge")
	if route_bridge != null and current_scene_id == "pequod-voyage-bridge":
		var outcome := str(route_bridge.get("last_outcome"))
		if not outcome.is_empty():
			objective = "Jachtuitkomst: %s. Je bent terug op het routecheckpoint op het dek; E start desgewenst een nieuwe sloepjacht." % _outcome_label(outcome)
	var heading := str(scene_data.get("heading", scene_data.get("title", current_scene_id)))
	objective_label.text = heading + "\n" + objective


func _outcome_label(outcome: String) -> String:
	var labels := {
		"catch": "gevangen",
		"cut": "lijn gekapt",
		"snapped": "lijn gebroken",
		"towed": "meegesleept",
		"capsized": "gekapseisd",
		"escaped": "ontsnapt",
	}
	return str(labels.get(outcome, outcome))

