extends SceneTree


func _initialize() -> void:
	call_deferred("_export_preview")


func _export_preview() -> void:
	var packed := load("res://godot/whaleboat-art-preview.tscn") as PackedScene
	if packed == null:
		push_error("Could not load the whaleboat art preview scene.")
		quit(1)
		return
	var preview := packed.instantiate() as Node3D
	root.add_child(preview)
	await process_frame
	await process_frame

	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var result := document.append_from_scene(preview, state)
	if result != OK:
		push_error("Could not export the look-dev scene to glTF (%d)." % result)
		quit(1)
		return
	var output_path := "res://previews/whaleboat-art-preview.glb"
	result = document.write_to_filesystem(state, output_path)
	if result != OK:
		push_error("Could not write the glTF preview (%d)." % result)
		quit(1)
		return
	var viewer_output := "res://tools/whaleboat-art-viewer/public/art-preview.glb"
	result = document.write_to_filesystem(state, viewer_output)
	if result != OK:
		push_error("Could not write the browser-viewer glTF (%d)." % result)
		quit(1)
		return
	var splash_source := FileAccess.get_file_as_bytes("res://assets/whaleboat/textures/runtime/spout-splash-vfx-pixel.png")
	var splash_file := FileAccess.open("res://tools/whaleboat-art-viewer/public/spout-splash.png", FileAccess.WRITE)
	if splash_file == null:
		push_error("Could not copy the splash texture to the browser preview.")
		quit(1)
		return
	splash_file.store_buffer(splash_source)
	print("Exported Godot look-dev geometry/materials to %s and the browser preview bundle" % output_path)
	quit(0)
