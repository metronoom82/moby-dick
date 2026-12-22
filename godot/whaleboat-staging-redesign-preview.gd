extends Node2D

## Direct-startable layout-only look-dev scene. Candidate art is isolated from the routed hunt.
## All coordinates are screen-space staging points from the selected empty-boat concept plate.

const REFERENCE_SIZE := Vector2(1376.0, 768.0)
const BOAT_PATH := "res://previews/whaleboat-staging-redesign/v01-empty-boat.png"
const CREW_REFERENCE_HEIGHTS := {
	&"queequeg": 166.0,
	&"unnamed_1": 273.0,
	&"unnamed_2": 348.0,
	&"unnamed_3": 369.0,
	&"starbuck": 411.0,
}
const CREW_STATIONS := {
	&"queequeg": {"role": "bow boatsteerer", "lane": "centerline", "position": Vector2(718.0, 236.0), "seat_fraction": 0.58, "path": "res://previews/whaleboat-staging-redesign/processed/v01-queequeg-hsv-key-alpha-candidate.png"},
	&"unnamed_1": {"role": "port oarsman", "lane": "port", "position": Vector2(575.0, 292.0), "seat_fraction": 0.60, "path": "res://previews/whaleboat-staging-redesign/processed/v01-rower-01-hsv-key-alpha-candidate.png"},
	&"unnamed_2": {"role": "starboard oarsman", "lane": "starboard", "position": Vector2(894.0, 379.0), "seat_fraction": 0.60, "path": "res://previews/whaleboat-staging-redesign/processed/v01-rower-02-hsv-key-alpha-candidate.png"},
	&"unnamed_3": {"role": "port oarsman", "lane": "port", "position": Vector2(385.0, 490.0), "seat_fraction": 0.56, "path": "res://previews/whaleboat-staging-redesign/processed/v01-rower-03-hsv-key-alpha-candidate.png"},
	&"starbuck": {"role": "aft coxswain", "lane": "centerline", "position": Vector2(688.0, 620.0), "seat_fraction": 0.64, "path": "res://previews/whaleboat-staging-redesign/processed/v01-starbuck-hsv-key-alpha-candidate.png"},
}

var composition: Node2D
var boat_sprite: Sprite2D
var crew_sprites: Dictionary = {}
var station_anchors: Dictionary = {}


func _ready() -> void:
	composition = Node2D.new()
	composition.name = "StagingComposition1376x768"
	add_child(composition)
	boat_sprite = Sprite2D.new()
	boat_sprite.name = "EmptyBoatCandidatePlate"
	boat_sprite.centered = false
	boat_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	boat_sprite.texture = load(BOAT_PATH) as Texture2D
	boat_sprite.set_meta("candidate_status", "selected concept candidate; not production art or measured geometry")
	composition.add_child(boat_sprite)

	for crew_id in [&"queequeg", &"unnamed_1", &"unnamed_2", &"unnamed_3", &"starbuck"]:
		var station: Dictionary = CREW_STATIONS[crew_id]
		var texture := load(str(station["path"])) as Texture2D
		if texture == null:
			push_error("Missing selected staging candidate for " + String(crew_id))
			continue
		var sprite := Sprite2D.new()
		sprite.name = "Candidate_" + String(crew_id)
		sprite.texture = texture
		sprite.centered = true
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var target_height := float(CREW_REFERENCE_HEIGHTS[crew_id])
		sprite.scale = Vector2.ONE * target_height / texture.get_height()
		sprite.position = Vector2(
			float(station["position"].x),
			float(station["position"].y) + target_height * (0.5 - float(station["seat_fraction"]))
		)
		sprite.set_meta("candidate_status", "look-dev candidate only; explicit production review remains open")
		sprite.set_meta("crew_id", String(crew_id))
		sprite.set_meta("role", station["role"])
		sprite.set_meta("lane", station["lane"])
		sprite.set_meta("station_anchor_px", station["position"])
		sprite.set_meta("height_px", target_height)
		sprite.set_meta("seat_fraction", float(station["seat_fraction"]))
		composition.add_child(sprite)
		crew_sprites[crew_id] = sprite
		station_anchors[crew_id] = station["position"]

	_layout_reference_plate()
	get_viewport().size_changed.connect(_layout_reference_plate)


func _layout_reference_plate() -> void:
	if composition == null:
		return
	var viewport_size := get_viewport_rect().size
	var fit_scale := minf(viewport_size.x / REFERENCE_SIZE.x, viewport_size.y / REFERENCE_SIZE.y)
	composition.scale = Vector2.ONE * fit_scale
	composition.position = (viewport_size - REFERENCE_SIZE * fit_scale) * 0.5
