extends Node2D
class_name WhaleboatSvga2DPrototype

## Native, playable 2D hunt inside the existing adventure project.
## Painted 2D scene/phase sprites, five separate crew sprites, and the shared HuntFlow
## provide the presentation and behavior. AI sprite candidates remain subject to art review.

const REFERENCE_SIZE := Vector2(1376.0, 768.0)
const CREW_REFERENCE_HEIGHT_PX := 260.0
const BACKGROUND_PATH := "res://previews/whaleboat-concept-close.png"
const SVGA_STATES_DIR := "res://previews/whaleboat-svga-states/"
const SVGA_PHASE_CROP_HEIGHT := 400.0
const ROUTE_SCENE := "res://godot/main.tscn"
const WHALE_SPRITE_PATH := "res://assets/whaleboat/whale-sperm-side-alpha-candidate.png"
const STARBUCK_SPRITE_PATH := "res://assets/whaleboat/crew/processed/starbuck-stern-back-alpha-candidate.png"
const ROWRER_SPRITE_PATHS := {
	&"unnamed_1": "res://assets/whaleboat/crew/processed/unnamed-rower-01-alpha-candidate.png",
	&"unnamed_2": "res://assets/whaleboat/crew/processed/unnamed-rower-02-alpha-candidate.png",
	&"unnamed_3": "res://assets/whaleboat/crew/processed/unnamed-rower-03-alpha-candidate.png",
}
const QUEEQUEG_SPRITESHEET_PATH := "res://assets/queequeg-sprite-sheet.png"
const QUEEQUEG_FRAME_SIZE := Vector2(64.0, 128.0)
const WHALE_COLLISION_SIZE_PX := Vector2(284.0, 82.0)

# Temporary 2D interaction mask copied from the existing map's whale aim guide.
# The source itself says this is a visual estimate, not a final hitbox. This use is
# an AANGENOMEN prototype hotspot and is kept separate from visual bounds/collision.
const TEST_WHALE_AIM_RECT := Rect2(540.0, 286.0, 334.0, 104.0)
const TEST_SPOUT_CENTER := Vector2(646.0, 274.0)
# Temporary SVGA-frame rope/throw anchors (screen-space only; AANGENOMEN).
const TEST_HARPOON_ORIGIN := Vector2(686.0, 442.0)
const TEST_HARPOON_TARGET := Vector2(575.0, 346.0)

# Graybox tuning mirrored from the current 3D hunt prototype; these are not
# measured production values and are not converted into 2D pixel distances.
const INITIAL_RANGE_M := 24.0
const WHALE_ESCAPE_RANGE_M := 42.0
const WHALE_ESCAPE_WARNING_MARGIN_M := 8.0
const WHALE_DRIFT_SPEED_MPS := 0.45
const ROW_ACCELERATION_MPS2 := 1.5
const ROW_MAX_FORWARD_MPS := 2.5
const ROW_MAX_REVERSE_MPS := 0.8
const ROW_COAST_DRAG_MPS2 := 1.0
const LINE_LIMIT_M := 40.0
const LINE_REEL_RATE_MPS := 1.0
const TOW_TENSION_BUILD_PER_SECOND := 0.14
const REEL_TENSION_BUILD_PER_SECOND := 0.24
const PAYOUT_TENSION_RELIEF_PER_SECOND := 0.34
const HOLD_TENSION_RELIEF_PER_SECOND := 0.28
const LINE_SNAP_THRESHOLD := 1.0
const CAPSIZE_TENSION_THRESHOLD := 0.82

const PHASE_OBSERVING := 0
const PHASE_APPROACH := 1
const PHASE_SOUNDING := 2
const PHASE_HARPOON_WINDOW := 3
const PHASE_TOW := 4
const PHASE_EXHAUSTED := 5
const PHASE_RESOLUTION := 6

const OUTCOME_CATCH := 0
const OUTCOME_CUT := 1
const OUTCOME_SNAPPED := 2
const OUTCOME_TOWED := 3
const OUTCOME_CAPSIZED := 4
const OUTCOME_ESCAPED := 5

const CREW_STARTS := {
	# Screen-space art placements are independent of sprite-size-derived collision;
	# they are not measurements or a pixel-to-world conversion.
	"starbuck": Vector2(690.0, 690.0),
	"queequeg": Vector2(690.0, 550.0),
	"unnamed_1": Vector2(600.0, 585.0),
	"unnamed_2": Vector2(870.0, 615.0),
	"unnamed_3": Vector2(480.0, 645.0),
}
const CREW_ORDER := [&"starbuck", &"queequeg", &"unnamed_1", &"unnamed_2", &"unnamed_3"]
const CREW_COLORS := {
	"starbuck": Color("#34363a"),
	"queequeg": Color("#4d483d"),
	"unnamed_1": Color("#383c3d"),
	"unnamed_2": Color("#4b473f"),
	"unnamed_3": Color("#3c3d3e"),
}
const RESULT_TITLES := ["Vangst", "Lijn gekapt", "Lijn geknapt", "Meegesleept", "Gekapseisd", "Walvis ontsnapt"]
const RESULT_COPY := [
	"De walvis is uitgeput. De testlus is afgerond.",
	"De lijn is gekapt; de walvis gaat vrij.",
	"De lijn is onder spanning gebroken.",
	"De walvis heeft de sloep tot het tijdelijke lijnlimiet meegesleept.",
	"De sloep is omgeslagen na een belaste koerswijziging.",
	"De walvis is buiten het tijdelijke bereik geraakt.",
]

@onready var hunt_flow: Node = $HuntFlow

var background: Sprite2D
var phase_art: Sprite2D
var background_anchor: Node2D
var world_motion_stage: Node2D
var world_motion_offset := Vector2.ZERO
var current_background_path := ""
var crew_anchor_nodes: Dictionary = {}
var crew_sprite_nodes: Dictionary = {}
var crew_sprite_base_scales: Dictionary = {}
var whale_sprite: Sprite2D
var whale_target: Area2D
var whale_collision_shape: CollisionShape2D
var queequeg_sprite_sheet: Texture2D
var ui_layer: CanvasLayer
var ui_shade: ColorRect
var ui_panel: PanelContainer
var ui_title: Label
var ui_copy: Label
var ui_buttons: HBoxContainer
var help_open := true
var paused_before_help := false
var result_open := false
var current_phase := PHASE_OBSERVING
var current_call := ""
var current_telegraph := ""
var whale_behavior := 0
var whale_visible := true
var hit_flash_remaining := 0.0
var throw_remaining := 0.0
var throw_hit := false
var throw_from := Vector2.ZERO
var throw_to := Vector2.ZERO
var splash_remaining := 0.0
var rowing_clock := 0.0
var visual_clock := 0.0
var row_speed_mps := 0.0
var whale_range_m := INITIAL_RANGE_M
var tow_line_paid_out_m := 0.0
var tow_line_tension := 0.0
var tow_whale_travel_m := 0.0
var escape_warning_sent := false
var crew_positions: Dictionary = {}
var crew_swap_from: Dictionary = {}
var crew_swap_to: Dictionary = {}
var crew_swap_elapsed := 0.0
var crew_swap_active := false
var aim_position := Vector2(688.0, 384.0)
var hide_scene_started := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_world()
	_build_ui()
	_connect_hunt_flow()
	_set_artboard_transform()
	_set_svga_background(_art_path_for_phase())
	get_viewport().size_changed.connect(_set_artboard_transform)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var crew_layer := get_node("WhaleboatWorld2D/Hunt2DVisualLayers") as Node2D
	var crew_stage := Node2D.new()
	crew_stage.name = "VisibleCrewSprites"
	crew_stage.set_meta("status", "five separate 2D sprite assets; screen-space art anchors")
	crew_stage.set_meta("visible_actor_contract", "exactly five: Starbuck plus four rowers; Ishmael is not rendered")
	crew_layer.add_child(crew_stage)
	for crew_id in CREW_ORDER:
		var crew_key := String(crew_id)
		crew_positions[crew_id] = CREW_STARTS[crew_key]
		var anchor := Node2D.new()
		anchor.name = "CrewAnchor_" + crew_key
		anchor.position = CREW_STARTS[crew_key]
		anchor.set_meta("crew_id", crew_key)
		anchor.set_meta("status", "screen-space art anchor; not a scale or collision measurement")
		crew_stage.add_child(anchor)
		crew_anchor_nodes[crew_id] = anchor
	_build_crew_sprites()
	hunt_flow.set("paused", true)
	hunt_flow.set("help_open", true)
	_show_help(true)
	queue_redraw()


## Attach the five individual art candidates as 2D sprites; scene anchors stay separate from collision.
func _build_crew_sprites() -> void:
	queequeg_sprite_sheet = load(QUEEQUEG_SPRITESHEET_PATH) as Texture2D
	var starbuck_texture := load(STARBUCK_SPRITE_PATH) as Texture2D
	if starbuck_texture == null or queequeg_sprite_sheet == null:
		push_error("Missing a required 2D crew sprite texture.")
		return

	for crew_id in CREW_ORDER:
		var texture: Texture2D
		var base_scale: float
		var is_queequeg: bool = crew_id == &"queequeg"
		if crew_id == &"starbuck":
			texture = starbuck_texture
		elif is_queequeg:
			texture = queequeg_sprite_sheet
		else:
			texture = load(str(ROWRER_SPRITE_PATHS[crew_id])) as Texture2D
		if texture == null:
			push_error("Missing crew sprite for " + String(crew_id))
			continue

		var sprite := Sprite2D.new()
		sprite.name = "Sprite_" + String(crew_id)
		sprite.texture = texture
		sprite.centered = true
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.z_index = int(crew_positions[crew_id].y)
		sprite.set_meta("asset_status", "visual candidate; not final production art")
		if is_queequeg:
			sprite.region_enabled = true
			sprite.region_rect = Rect2(Vector2(0.0, QUEEQUEG_FRAME_SIZE.y), QUEEQUEG_FRAME_SIZE)
		var source_size := QUEEQUEG_FRAME_SIZE if is_queequeg else texture.get_size()
		base_scale = CREW_REFERENCE_HEIGHT_PX / source_size.y
		var depth_scale := _crew_scale_for_depth(crew_positions[crew_id].y)
		sprite.scale = Vector2.ONE * base_scale * depth_scale
		sprite.position = Vector2(0.0, -source_size.y * base_scale * depth_scale * 0.5)
		(crew_anchor_nodes[crew_id] as Node2D).add_child(sprite)
		crew_sprite_nodes[crew_id] = sprite
		crew_sprite_base_scales[crew_id] = base_scale


func _build_world() -> void:
	world_motion_stage = Node2D.new()
	world_motion_stage.name = "WhaleboatWorld2D"
	add_child(world_motion_stage)
	var edge_fill := ColorRect.new()
	edge_fill.name = "OceanEdgeFill"
	edge_fill.position = Vector2(-40.0, -40.0)
	edge_fill.size = Vector2(1456.0, 848.0)
	edge_fill.color = Color("#293a40")
	edge_fill.z_index = -300
	world_motion_stage.add_child(edge_fill)

	background = Sprite2D.new()
	background.name = "ApprovedCloseComposition1376x768"
	background.centered = false
	background.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	background.z_index = 0
	background.texture = load(BACKGROUND_PATH) as Texture2D
	background.set_meta("reference_size_px", REFERENCE_SIZE)
	background.set_meta("status", "FROZEN EMPTY-BOAT REFERENCE; not an interaction/collision mask")

	background_anchor = Node2D.new()
	background_anchor.name = "PaintedCloseReference"
	background_anchor.z_index = 0
	background_anchor.add_child(background)

	phase_art = Sprite2D.new()
	phase_art.name = "SvgaWhalePhaseCrop"
	phase_art.centered = false
	phase_art.region_enabled = true
	phase_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	phase_art.z_index = 1
	phase_art.visible = false
	phase_art.set_meta("status", "2D phase plate; shown only for dive and resolution beats")
	background_anchor.add_child(phase_art)
	world_motion_stage.add_child(background_anchor)

	var art_layers := Node2D.new()
	art_layers.name = "Hunt2DVisualLayers"
	art_layers.z_index = 2
	art_layers.set_meta("crew_placements", "screen-space art anchors; separate from target collision")
	world_motion_stage.add_child(art_layers)

	whale_sprite = Sprite2D.new()
	whale_sprite.name = "MovingWhaleSprite"
	whale_sprite.texture = load(WHALE_SPRITE_PATH) as Texture2D
	whale_sprite.centered = true
	whale_sprite.position = TEST_WHALE_AIM_RECT.get_center()
	whale_sprite.scale = Vector2(0.34, 0.34)
	whale_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	whale_sprite.z_index = 10
	whale_sprite.set_meta("status", "isolated 2D whale sprite candidate; art bounds do not define collision")
	art_layers.add_child(whale_sprite)

	whale_target = Area2D.new()
	whale_target.name = "WhaleTargetArea2D"
	whale_target.position = TEST_WHALE_AIM_RECT.get_center()
	whale_target.monitoring = true
	whale_target.monitorable = true
	whale_target.collision_layer = 1
	whale_target.collision_mask = 0
	whale_target.set_meta("status", "independent screen-space collision tuning; not derived from sprite pixels")
	art_layers.add_child(whale_target)
	whale_collision_shape = CollisionShape2D.new()
	whale_collision_shape.name = "WhaleCollisionShape2D"
	var whale_shape := RectangleShape2D.new()
	whale_shape.size = WHALE_COLLISION_SIZE_PX
	whale_collision_shape.shape = whale_shape
	whale_target.add_child(whale_collision_shape)

	var aim_mask := Node2D.new()
	aim_mask.name = "HarpoonAimGuide2D"
	aim_mask.set_meta("status", "visual aim cue; intentionally separate from collision")
	aim_mask.set_meta("bounds_px", TEST_WHALE_AIM_RECT)
	art_layers.add_child(aim_mask)


func _art_path_for_phase() -> String:
	if current_phase == PHASE_RESOLUTION:
		var outcome := int(hunt_flow.get("last_outcome"))
		match outcome:
			OUTCOME_CATCH:
				return SVGA_STATES_DIR + "whale-exhausted.png"
			OUTCOME_CUT:
				return SVGA_STATES_DIR + "line-cut.png"
			OUTCOME_SNAPPED:
				return SVGA_STATES_DIR + "line-snapped.png"
			OUTCOME_TOWED:
				return SVGA_STATES_DIR + "whale-tow.png"
			OUTCOME_CAPSIZED:
				# The capsized plate would add baked-in crew beyond the five sprite actors;
				# keep the separate crew layer and let the result panel carry the outcome.
				return SVGA_STATES_DIR + "whale-tow.png"
			OUTCOME_ESCAPED:
				return SVGA_STATES_DIR + "escaped.png"
	if current_phase == PHASE_OBSERVING or current_phase == PHASE_APPROACH:
		return SVGA_STATES_DIR + "sound-dive.png"
	if current_phase == PHASE_SOUNDING:
		return SVGA_STATES_DIR + "escaped.png"
	if current_phase == PHASE_HARPOON_WINDOW:
		return SVGA_STATES_DIR + "sound-dive.png"
	if current_phase == PHASE_TOW:
		return SVGA_STATES_DIR + ("whale-hit.png" if hit_flash_remaining > 0.0 else "whale-tow.png")
	if current_phase == PHASE_EXHAUSTED:
		return SVGA_STATES_DIR + "whale-exhausted.png"
	return SVGA_STATES_DIR + "sound-dive.png"


func _set_svga_background(path: String) -> void:
	if path.is_empty() or path == current_background_path:
		return
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("Missing SVGA-style prototype frame: " + path)
		return
	# Keep only the source's upper sea/whale band. The full-frame images embed
	# variable crew counts below the crop; the dedicated five-sprite crew stays separate.
	var source_size := texture.get_size()
	var crop_width := minf(source_size.x, REFERENCE_SIZE.x)
	var crop_height := minf(SVGA_PHASE_CROP_HEIGHT, source_size.y)
	phase_art.texture = texture
	phase_art.region_rect = Rect2(0.0, 0.0, crop_width, crop_height)
	phase_art.position = Vector2((REFERENCE_SIZE.x - crop_width) * 0.5, 0.0)
	phase_art.set_meta("source_path", path)
	phase_art.set_meta("source_size_px", source_size)
	phase_art.set_meta("visible_region_px", phase_art.region_rect.size)
	phase_art.set_meta("status", "TEMPORARY SVGA-style sea/whale crop; embedded crew excluded")
	current_background_path = path
	queue_redraw()


func _refresh_svga_background() -> void:
	_set_svga_background(_art_path_for_phase())


func _set_artboard_transform() -> void:
	if not is_inside_tree():
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	# Preserve the separate 1376x768 reference contract inside the adventure's
	# 1365x768 viewport: uniform fit with letterboxing, never non-uniform stretch.
	var fit_scale := minf(viewport_size.x / REFERENCE_SIZE.x, viewport_size.y / REFERENCE_SIZE.y)
	scale = Vector2.ONE * fit_scale
	position = (viewport_size - REFERENCE_SIZE * fit_scale) * 0.5
	queue_redraw()


func _connect_hunt_flow() -> void:
	hunt_flow.process_tick.connect(_on_hunt_flow_process_tick)
	hunt_flow.phase_changed.connect(_on_phase_changed)
	hunt_flow.active_call_issued.connect(_on_active_call_issued)
	hunt_flow.whale_behavior_changed.connect(_on_whale_behavior_changed)
	hunt_flow.whale_telegraph_changed.connect(_on_whale_telegraph_changed)
	hunt_flow.harpoon_result.connect(_on_harpoon_result)
	hunt_flow.player_action_requested.connect(_on_player_action_requested)
	hunt_flow.crew_station_changed.connect(_on_crew_station_changed)
	hunt_flow.outcome_requested.connect(_on_outcome_requested)


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.name = "PrototypeMenusOnly"
	ui_layer.layer = 20
	add_child(ui_layer)

	ui_shade = ColorRect.new()
	ui_shade.name = "MenuShade"
	ui_shade.color = Color(0.02, 0.04, 0.05, 0.82)
	ui_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui_shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_shade.add_child(center)

	ui_panel = PanelContainer.new()
	ui_panel.custom_minimum_size = Vector2(560.0, 240.0)
	center.add_child(ui_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_bottom", 22)
	ui_panel.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	ui_title = Label.new()
	ui_title.add_theme_font_size_override("font_size", 28)
	layout.add_child(ui_title)

	ui_copy = Label.new()
	ui_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ui_copy.custom_minimum_size = Vector2(500.0, 88.0)
	layout.add_child(ui_copy)

	ui_buttons = HBoxContainer.new()
	ui_buttons.add_theme_constant_override("separation", 10)
	layout.add_child(ui_buttons)

	ui_shade.visible = false


func _show_help(is_initial := false) -> void:
	ui_shade.visible = true
	ui_title.text = "Sloepjacht · speelbare SVGA-stijlproef"
	ui_copy.text = (
		"SVGA-zee/walvisbeelden wisselen per fase; vijf tijdelijke bemanningsfiguren blijven ervoor zichtbaar. "
		+ "Vóór de worp stuurt Starbuck achterin en roeit Queequeg voorin. Pas na een geslaagde dart en wanneer de walvis wegtrekt wisselen zij van plaats.\n\n"
		+ "W/S roeien of beheren de lijn · A/D sturen · muis richt · RMB vasthouden + LMB harpoenpoging · "
		+ "E lijn houden · Q lijn kappen · 1/2 bemanningsrol · H hulp · Esc pauze.\n\n"
		+ "De vijf 2D-crewsprites en de walvis zijn afzonderlijke beeldassets; ze blijven conceptkandidaten, geen productie-art. Collision en aim gebruiken eigen 2D-vormen en worden niet uit de beeldpixels afgeleid."
	)
	_clear_ui_buttons()
	_add_ui_button("Begin jacht" if is_initial else "Verder", _resume_from_help)
	if not is_initial:
		_add_ui_button("Terug naar dek", _return_to_route)


func _show_pause() -> void:
	ui_shade.visible = true
	ui_title.text = "Jacht gepauzeerd"
	ui_copy.text = "De huntflow is gepauzeerd. Hervatten behoudt de huidige fase en de tijdelijke testwaarden."
	_clear_ui_buttons()
	_add_ui_button("Hervatten", _resume_from_pause)
	_add_ui_button("Besturing", _open_help_from_pause)


func _show_result(outcome: int) -> void:
	result_open = true
	ui_shade.visible = true
	ui_title.text = RESULT_TITLES[outcome] if outcome >= 0 and outcome < RESULT_TITLES.size() else "Jacht afgerond"
	ui_copy.text = RESULT_COPY[outcome] if outcome >= 0 and outcome < RESULT_COPY.size() else "De jacht is beëindigd."
	ui_copy.text += "\n\nUitkomst en terugkeer zijn test-handoff in het bestaande adventureproject."
	_clear_ui_buttons()
	_add_ui_button("Opnieuw uitvaren", _retry_hunt)
	_add_ui_button("Terug naar dek", _return_to_route)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _clear_ui_buttons() -> void:
	for child in ui_buttons.get_children():
		ui_buttons.remove_child(child)
		child.queue_free()


func _add_ui_button(label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(160.0, 42.0)
	button.pressed.connect(callback)
	ui_buttons.add_child(button)


func _resume_from_help() -> void:
	ui_shade.visible = false
	help_open = false
	result_open = false
	hunt_flow.set("help_open", false)
	hunt_flow.set("paused", false)
	if current_phase == PHASE_OBSERVING:
		hunt_flow.call("confirm_sighting")


func _resume_from_pause() -> void:
	ui_shade.visible = false
	hunt_flow.set("paused", false)


func _open_help_from_pause() -> void:
	paused_before_help = true
	hunt_flow.set("help_open", true)
	hunt_flow.set("paused", true)
	help_open = true
	_show_help(false)


func _retry_hunt() -> void:
	result_open = false
	if not bool(hunt_flow.call("retry")):
		return
	_reset_visuals()
	ui_shade.visible = false
	hunt_flow.call("confirm_sighting")


func _outcome_slug(outcome: int) -> String:
	var slugs := ["catch", "cut", "snapped", "towed", "capsized", "escaped"]
	return slugs[outcome] if outcome >= 0 and outcome < slugs.size() else ""


func _return_to_route() -> void:
	var route_bridge := get_node_or_null("/root/WhaleboatRouteBridge")
	if route_bridge != null and bool(route_bridge.get("hunt_active")):
		var outcome := int(hunt_flow.get("last_outcome"))
		var error: int = route_bridge.call("finish_hunt", _outcome_slug(outcome))
		if error != OK:
			push_error("Could not return to the Pequod route (error %d)." % error)
		return
	var error := get_tree().change_scene_to_file(ROUTE_SCENE)
	if error != OK:
		push_error("Could not open the adventure route scene (error %d)." % error)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not bool(hunt_flow.get("paused")) and not help_open and not result_open:
			aim_position = to_local(event.position)
			queue_redraw()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_H:
			_toggle_help()
			return
		if event.keycode == KEY_ESCAPE:
			_toggle_pause()
			return

	if event is InputEventMouseButton:
		aim_position = to_local(event.position)
		queue_redraw()
	if result_open or help_open or bool(hunt_flow.get("paused")):
		return
	hunt_flow.call("handle_input", event)


func _toggle_help() -> void:
	if result_open:
		return
	if help_open:
		help_open = false
		hunt_flow.set("help_open", false)
		hunt_flow.set("paused", paused_before_help)
		ui_shade.visible = paused_before_help
		if paused_before_help:
			_show_pause()
	else:
		paused_before_help = bool(hunt_flow.get("paused"))
		help_open = true
		hunt_flow.set("help_open", true)
		hunt_flow.set("paused", true)
		_show_help(false)


func _toggle_pause() -> void:
	if result_open:
		return
	if help_open:
		help_open = false
		hunt_flow.set("help_open", false)
		hunt_flow.set("paused", true)
		_show_pause()
		return
	var should_pause := not bool(hunt_flow.get("paused"))
	hunt_flow.set("paused", should_pause)
	if should_pause:
		_show_pause()
	else:
		ui_shade.visible = false


## Consume the shared HuntFlow tick so this scene does not create a second gameplay loop.
func _on_hunt_flow_process_tick(delta: float) -> void:
	if hunt_flow == null:
		return
	current_phase = int(hunt_flow.get("phase"))
	visual_clock += delta
	_update_world_motion()
	_update_crew_sprite_motion(delta)
	_update_whale_sprite_motion()
	if bool(hunt_flow.get("paused")) or help_open or result_open:
		queue_redraw()
		return

	var turn_axis := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	if current_phase == PHASE_APPROACH:
		var row_axis := float(hunt_flow.call("get_row_axis"))
		if row_axis > 0.0:
			row_speed_mps = minf(row_speed_mps + ROW_ACCELERATION_MPS2 * delta, ROW_MAX_FORWARD_MPS)
		elif row_axis < 0.0:
			row_speed_mps = maxf(row_speed_mps - ROW_ACCELERATION_MPS2 * delta, -ROW_MAX_REVERSE_MPS)
		else:
			row_speed_mps = move_toward(row_speed_mps, 0.0, ROW_COAST_DRAG_MPS2 * delta)
		if not is_zero_approx(row_axis):
			rowing_clock += delta * 7.0
		whale_range_m += WHALE_DRIFT_SPEED_MPS * delta - row_speed_mps * delta
		whale_range_m = maxf(0.0, whale_range_m)
	elif current_phase in [PHASE_SOUNDING, PHASE_HARPOON_WINDOW]:
		whale_range_m += WHALE_DRIFT_SPEED_MPS * delta
	elif current_phase == PHASE_TOW:
		_update_tow_simulation(delta, turn_axis)

	if current_phase in [PHASE_APPROACH, PHASE_SOUNDING, PHASE_HARPOON_WINDOW, PHASE_TOW]:
		if not escape_warning_sent and whale_range_m >= WHALE_ESCAPE_RANGE_M - WHALE_ESCAPE_WARNING_MARGIN_M:
			escape_warning_sent = true
			hunt_flow.call("announce_world_telegraph", &"escape_warning")
		if whale_range_m >= WHALE_ESCAPE_RANGE_M:
			hunt_flow.call("request_outcome", OUTCOME_ESCAPED)

	if throw_remaining > 0.0:
		throw_remaining = maxf(0.0, throw_remaining - delta)
	if hit_flash_remaining > 0.0:
		hit_flash_remaining = maxf(0.0, hit_flash_remaining - delta)
	if splash_remaining > 0.0:
		splash_remaining = maxf(0.0, splash_remaining - delta)
	if crew_swap_active:
		_advance_crew_swap(delta)
	if current_call == "Sound" and current_phase == PHASE_HARPOON_WINDOW:
		current_call = ""
	_update_world_motion()
	_update_crew_sprite_motion(0.0)
	_update_whale_sprite_motion()
	_refresh_svga_background()
	queue_redraw()


## Shift the painted boat/ocean plate and its sprite layers together for visible 2D rowing/steering response.
func _update_world_motion() -> void:
	if world_motion_stage == null:
		return
	var turn_axis := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	var bob := sin(visual_clock * 4.2) * 1.4
	var forward_sway := clampf(row_speed_mps * 1.15, -3.0, 4.0)
	world_motion_offset = Vector2(-turn_axis * 3.5 + forward_sway, bob + forward_sway * 0.45)
	world_motion_stage.position = world_motion_offset


## Animate the layered crew sprites in place and order them by screen-space depth.
func _update_crew_sprite_motion(_delta: float) -> void:
	var index := 0
	for crew_id in CREW_ORDER:
		var sprite := crew_sprite_nodes.get(crew_id) as Sprite2D
		var anchor := crew_anchor_nodes.get(crew_id) as Node2D
		if sprite == null or anchor == null:
			index += 1
			continue
		var position_px: Vector2 = crew_positions[crew_id]
		var base_scale := float(crew_sprite_base_scales.get(crew_id, 0.12))
		var depth_scale := _crew_scale_for_depth(position_px.y)
		var source_height := QUEEQUEG_FRAME_SIZE.y if crew_id == &"queequeg" else sprite.texture.get_size().y
		var breathe := sin(visual_clock * 2.2 + float(index) * 0.63) * 1.15
		var rowing := current_phase == PHASE_APPROACH
		var stroke := sin(visual_clock * 7.0 + float(index) * 0.72) * (0.025 if rowing else 0.008)
		anchor.position = position_px
		anchor.z_index = int(position_px.y)
		sprite.scale = Vector2.ONE * base_scale * depth_scale
		sprite.position = Vector2(0.0, -source_height * base_scale * depth_scale * 0.5 + breathe)
		sprite.rotation = stroke
		if crew_id == &"queequeg" and rowing:
			var frame := int(floor(visual_clock * 6.0)) % 9
			sprite.region_rect.position.x = float(frame) * QUEEQUEG_FRAME_SIZE.x
		index += 1


## Keep the 2D whale sprite and its independent Area2D collider in sync with hunt distance.
func _update_whale_sprite_motion() -> void:
	if whale_sprite == null or whale_target == null:
		return
	var range_delta := whale_range_m - INITIAL_RANGE_M
	var swim_offset := clampf(range_delta * 3.0, -48.0, 126.0)
	var bob := sin(visual_clock * 1.8) * 3.0
	var target_position := TEST_WHALE_AIM_RECT.get_center() + Vector2(swim_offset, bob)
	whale_sprite.position = target_position
	whale_target.position = target_position
	var far_scale := clampf(1.0 - maxf(0.0, range_delta) * 0.004, 0.72, 1.08)
	whale_sprite.scale = Vector2.ONE * 0.34 * far_scale
	whale_sprite.rotation = sin(visual_clock * 1.25) * 0.018
	var phase_uses_plate := current_phase == PHASE_SOUNDING or current_phase == PHASE_RESOLUTION
	whale_sprite.visible = whale_visible and not phase_uses_plate
	phase_art.visible = phase_uses_plate


## Test the mouse point against the separate RectangleShape2D attached to WhaleTargetArea2D.
func _aim_hits_whale(point: Vector2) -> bool:
	if whale_target == null or whale_collision_shape == null:
		return false
	var shape := whale_collision_shape.shape as RectangleShape2D
	if shape == null:
		return false
	var point_in_area := whale_target.to_local(to_global(point)) - whale_collision_shape.position
	return Rect2(-shape.size * 0.5, shape.size).has_point(point_in_area)


func _update_tow_simulation(delta: float, turn_axis: float) -> void:
	var line_axis := float(hunt_flow.call("get_line_axis"))
	var hold_brace := bool(hunt_flow.get("hold_on_held"))
	var whale_speed := float(hunt_flow.call("get_whale_tow_speed_mps"))
	var speed_load := whale_speed / maxf(0.01, float(hunt_flow.get("whale_tow_speed_mps")))
	var tension_delta := TOW_TENSION_BUILD_PER_SECOND * speed_load
	tension_delta += maxf(0.0, line_axis) * REEL_TENSION_BUILD_PER_SECOND
	tension_delta -= maxf(0.0, -line_axis) * PAYOUT_TENSION_RELIEF_PER_SECOND
	if hold_brace:
		tension_delta -= HOLD_TENSION_RELIEF_PER_SECOND
	tow_line_tension = clampf(tow_line_tension + tension_delta * delta, 0.0, 1.0)
	tow_line_paid_out_m = maxf(0.0, tow_line_paid_out_m - line_axis * LINE_REEL_RATE_MPS * delta)
	tow_whale_travel_m += whale_speed * delta
	# The boat is pulled along with a taut line; do not convert visual travel into
	# rope length. Only explicit line-out input increases the payout in this proxy.
	whale_range_m = minf(tow_line_paid_out_m, whale_range_m + whale_speed * delta)
	if tow_line_tension >= CAPSIZE_TENSION_THRESHOLD and not hold_brace and not is_zero_approx(turn_axis):
		hunt_flow.call("request_outcome", OUTCOME_CAPSIZED)
	elif tow_line_tension >= LINE_SNAP_THRESHOLD:
		hunt_flow.call("request_outcome", OUTCOME_SNAPPED)
	elif tow_line_paid_out_m >= LINE_LIMIT_M:
		hunt_flow.call("request_outcome", OUTCOME_TOWED)


func _on_phase_changed(previous_phase: int, next_phase: int) -> void:
	current_phase = next_phase
	if next_phase == PHASE_OBSERVING:
		_reset_visuals()
	if previous_phase == PHASE_HARPOON_WINDOW and next_phase == PHASE_TOW:
		tow_line_tension = 0.0
		tow_line_paid_out_m = whale_range_m
		tow_whale_travel_m = 0.0
		_begin_crew_swap()
	if next_phase == PHASE_SOUNDING:
		whale_visible = false
	elif next_phase == PHASE_HARPOON_WINDOW:
		whale_visible = true
	_refresh_svga_background()
	queue_redraw()


func _on_active_call_issued(active_call: int) -> void:
	match active_call:
		0:
			current_call = "Spout"
			whale_visible = true
		1:
			current_call = "Sound"
			whale_visible = false
		2:
			current_call = "Tow"
			whale_visible = true
		3:
			current_call = "Exhausted"
			whale_visible = true
	queue_redraw()


func _on_whale_behavior_changed(behavior: int) -> void:
	whale_behavior = behavior
	# Turn is behavior, not a new active call. The art layer does not add a cue label.
	queue_redraw()


func _on_whale_telegraph_changed(telegraph: StringName) -> void:
	current_telegraph = String(telegraph)
	queue_redraw()


func _on_harpoon_result(hit: bool) -> void:
	throw_hit = hit
	hit_flash_remaining = 0.42 if hit else 0.0
	splash_remaining = 0.48 if not hit else 0.0
	_refresh_svga_background()
	queue_redraw()


func _on_player_action_requested(action: StringName, _value: Variant) -> void:
	if action != &"harpoon_attempt":
		return
	var hit := _aim_hits_whale(aim_position)
	throw_from = crew_positions[&"queequeg"] + Vector2(0.0, -18.0)
	throw_to = aim_position
	throw_hit = hit
	throw_remaining = 0.22
	hunt_flow.call("resolve_harpoon_attempt", hit)
	queue_redraw()


func _on_crew_station_changed(role: StringName, station: int) -> void:
	if role == &"headsman" and station == 2:
		_begin_crew_swap()


func _begin_crew_swap() -> void:
	if crew_swap_active:
		return
	crew_swap_from = crew_positions.duplicate(true)
	crew_swap_to = crew_positions.duplicate(true)
	crew_swap_to[&"starbuck"] = crew_positions[&"queequeg"]
	crew_swap_to[&"queequeg"] = crew_positions[&"starbuck"]
	crew_swap_elapsed = 0.0
	crew_swap_active = true


func _advance_crew_swap(delta: float) -> void:
	crew_swap_elapsed = minf(0.85, crew_swap_elapsed + delta)
	var t := crew_swap_elapsed / 0.85
	var eased := t * t * (3.0 - 2.0 * t)
	var crossing_separation := sin(t * PI) * 36.0
	for crew_id in [&"starbuck", &"queequeg"]:
		var side_step := crossing_separation if crew_id == &"starbuck" else -crossing_separation
		crew_positions[crew_id] = crew_swap_from[crew_id].lerp(crew_swap_to[crew_id], eased) + Vector2(side_step, 0.0)
		(crew_anchor_nodes[crew_id] as Node2D).position = crew_positions[crew_id]
	if crew_swap_elapsed >= 0.85:
		crew_swap_active = false
		crew_positions = crew_swap_to.duplicate(true)
		for crew_id in [&"starbuck", &"queequeg"]:
			(crew_anchor_nodes[crew_id] as Node2D).position = crew_positions[crew_id]


func _reset_visuals() -> void:
	for crew_id in CREW_ORDER:
		var crew_key := String(crew_id)
		crew_positions[crew_id] = CREW_STARTS[crew_key]
		(crew_anchor_nodes[crew_id] as Node2D).position = crew_positions[crew_id]
	row_speed_mps = 0.0
	whale_range_m = INITIAL_RANGE_M
	tow_line_paid_out_m = 0.0
	tow_line_tension = 0.0
	tow_whale_travel_m = 0.0
	current_call = ""
	current_telegraph = ""
	whale_visible = true
	hit_flash_remaining = 0.0
	throw_remaining = 0.0
	splash_remaining = 0.0
	escape_warning_sent = false
	crew_swap_active = false
	rowing_clock = 0.0
	_refresh_svga_background()
	queue_redraw()


func _on_outcome_requested(outcome: int) -> void:
	current_phase = PHASE_RESOLUTION
	if outcome == OUTCOME_ESCAPED:
		whale_visible = false
	_refresh_svga_background()
	_show_result(outcome)
	queue_redraw()


func _draw() -> void:
	draw_set_transform(world_motion_offset, 0.0, Vector2.ONE)
	_draw_phase_cues()
	_draw_crew_and_oars()
	_draw_interaction_guides()
	_draw_harpoon_and_tow_line()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_aim_reticle()


func _draw_phase_cues() -> void:
	if current_call == "Spout" or current_telegraph == "surface_warning":
		var pulse := 0.5 + 0.5 * sin(visual_clock * 4.5)
		var radius := 14.0 + pulse * 10.0
		draw_arc(TEST_SPOUT_CENTER, radius, 0.0, TAU, 36, Color(0.80, 0.91, 0.92, 0.72), 2.0)
		draw_arc(TEST_SPOUT_CENTER, radius + 8.0, 0.0, TAU, 36, Color(0.80, 0.91, 0.92, 0.34), 1.0)

	if hit_flash_remaining > 0.0:
		var alpha := hit_flash_remaining / 0.42
		var whale_center := whale_target.position if whale_target != null else TEST_WHALE_AIM_RECT.get_center()
		draw_arc(whale_center, 42.0 + (1.0 - alpha) * 18.0, 0.0, TAU, 40, Color(1.0, 0.93, 0.72, alpha), 3.0)
	if splash_remaining > 0.0:
		var alpha := splash_remaining / 0.48
		draw_arc(aim_position, 10.0 + (1.0 - alpha) * 30.0, 0.0, TAU, 28, Color(0.78, 0.89, 0.9, alpha), 2.0)

	if current_phase == PHASE_EXHAUSTED or (current_phase == PHASE_RESOLUTION and int(hunt_flow.get("last_outcome")) == OUTCOME_CATCH):
		draw_arc(TEST_WHALE_AIM_RECT.get_center(), 49.0, 0.0, TAU, 40, Color(0.84, 0.87, 0.81, 0.5), 2.0)
	if current_phase == PHASE_RESOLUTION and int(hunt_flow.get("last_outcome")) == OUTCOME_ESCAPED:
		draw_arc(TEST_WHALE_AIM_RECT.get_center(), 30.0, 0.0, TAU, 36, Color(0.78, 0.89, 0.9, 0.68), 2.0)


func _draw_target_brackets(rect: Rect2, color: Color) -> void:
	const CORNER := 16.0
	var a := rect.position
	var b := rect.position + rect.size
	for p in [a, Vector2(b.x, a.y), Vector2(a.x, b.y), b]:
		var sx := 1.0 if p.x == a.x else -1.0
		var sy := 1.0 if p.y == a.y else -1.0
		draw_line(p, p + Vector2(CORNER * sx, 0.0), color, 2.0)
		draw_line(p, p + Vector2(0.0, CORNER * sy), color, 2.0)


func _crew_draw_plan() -> Dictionary:
	# The aft station is occupied by Starbuck before the successful dart, then
	# Queequeg after the book-described fore/aft place change when the whale runs.
	var aft_id: StringName = &"starbuck" if crew_positions[&"starbuck"].y >= crew_positions[&"queequeg"].y else &"queequeg"
	var oar_rowers: Array[StringName] = []
	for crew_id in CREW_ORDER:
		if crew_id != aft_id and crew_id != &"starbuck":
			oar_rowers.append(crew_id)
	return {"aft": aft_id, "oar_rowers": oar_rowers, "visible_actors": CREW_ORDER.duplicate()}


## Draw only the simple wooden oars and steering sweep; crew bodies are separate Sprite2D assets.
func _draw_crew_and_oars() -> void:
	var plan := _crew_draw_plan()
	var aft_id: StringName = plan["aft"]
	var moving := current_phase == PHASE_APPROACH
	var oar_index := 0
	for crew_id in plan["oar_rowers"]:
		var p: Vector2 = crew_positions[crew_id]
		var scale_value := _crew_scale_for_depth(p.y)
		var stroke := sin(visual_clock * 7.0 + float(oar_index) * 0.72) * 0.22 if moving else 0.0
		var side := -1.0 if oar_index % 2 == 0 else 1.0
		var pivot := p + Vector2(side * 10.0 * scale_value, -8.0 * scale_value)
		var blade := pivot + Vector2(side * (82.0 + oar_index * 7.0) * scale_value, 25.0 * scale_value + stroke * 25.0 * scale_value)
		draw_line(pivot, blade, Color("#241f1b"), 6.0 * scale_value)
		draw_line(pivot, blade, Color("#796b57"), 3.0 * scale_value)
		oar_index += 1

	if aft_id != &"starbuck":
		var aft_position: Vector2 = crew_positions[aft_id]
		var turn_axis := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
		var steering_base := aft_position + Vector2(18.0, -12.0)
		var steering_end := steering_base + Vector2(42.0, -34.0).rotated(turn_axis * 0.32)
		draw_line(steering_base, steering_end, Color("#241f1b"), 7.0)
		draw_line(steering_base, steering_end, Color("#a38a62"), 4.0)


func _crew_scale_for_depth(y: float) -> float:
	# Calibrated to the visible boat stations: bow thwart at y=550, stern at y=690.
	return lerpf(0.58, 1.16, clampf((y - 550.0) / 140.0, 0.0, 1.0))


func _draw_interaction_guides() -> void:
	if current_phase == PHASE_HARPOON_WINDOW:
		var target_center := whale_target.position if whale_target != null else TEST_WHALE_AIM_RECT.get_center()
		var aim_rect := Rect2(target_center - TEST_WHALE_AIM_RECT.size * 0.5, TEST_WHALE_AIM_RECT.size)
		_draw_target_brackets(aim_rect, Color(0.91, 0.82, 0.58, 0.72))
	if current_telegraph == "escape_warning":
		draw_arc(Vector2(688.0, 338.0), 66.0, 0.0, TAU, 40, Color(0.84, 0.56, 0.36, 0.78), 2.0)
	if current_phase == PHASE_TOW or (current_phase == PHASE_RESOLUTION and int(hunt_flow.get("last_outcome")) in [OUTCOME_CUT, OUTCOME_SNAPPED, OUTCOME_TOWED]):
		var tension_color := Color(0.70, 0.62, 0.46, 0.9).lerp(Color(0.9, 0.39, 0.30, 0.96), tow_line_tension)
		var midpoint := TEST_HARPOON_ORIGIN.lerp(TEST_HARPOON_TARGET, 0.5)
		var payout_ratio := clampf(tow_line_paid_out_m / LINE_LIMIT_M, 0.0, 1.0)
		var bend := Vector2(0.0, 6.0 + (1.0 - tow_line_tension) * (8.0 + payout_ratio * 24.0))
		if current_phase == PHASE_RESOLUTION and int(hunt_flow.get("last_outcome")) == OUTCOME_CUT:
			draw_line(TEST_HARPOON_ORIGIN, midpoint - Vector2(5.0, 0.0), tension_color, 3.0)
			draw_line(midpoint + Vector2(5.0, 0.0), TEST_HARPOON_TARGET, tension_color, 3.0)
		elif current_phase == PHASE_RESOLUTION and int(hunt_flow.get("last_outcome")) == OUTCOME_SNAPPED:
			draw_line(TEST_HARPOON_ORIGIN, midpoint - Vector2(18.0, 4.0), tension_color, 3.0)
			draw_line(midpoint + Vector2(20.0, 5.0), TEST_HARPOON_TARGET, tension_color, 3.0)
		else:
			draw_line(TEST_HARPOON_ORIGIN, midpoint + bend, tension_color, 3.0)
			draw_line(midpoint + bend, TEST_HARPOON_TARGET, tension_color, 3.0)


func _draw_harpoon_and_tow_line() -> void:
	if throw_remaining > 0.0:
		var progress := 1.0 - throw_remaining / 0.22
		var point := throw_from.lerp(throw_to, progress)
		draw_line(throw_from, point, Color("#e9dfc7"), 3.0)
		draw_circle(point, 4.0, Color("#f5ecd4"))


func _draw_aim_reticle() -> void:
	if result_open or help_open or bool(hunt_flow.get("paused")):
		return
	var color := Color(0.96, 0.92, 0.79, 0.92)
	draw_line(aim_position - Vector2(10, 0), aim_position + Vector2(10, 0), color, 1.5)
	draw_line(aim_position - Vector2(0, 10), aim_position + Vector2(0, 10), color, 1.5)
	draw_circle(aim_position, 2.5, color)
