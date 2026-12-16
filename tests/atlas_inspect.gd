extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(900, 990)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var grid := GridContainer.new()
	grid.columns = 9
	view.add_child(grid)
	var atlas = load("res://assets/game_assets/tilesets/Foozle_2DT0001_Science_Fiction_Labs_Tileset/Tileset/level_tileset.png")
	print("Lab atlas: ", atlas.get_size())
	for y in 9:
		for x in 9:
			var box := VBoxContainer.new()
			grid.add_child(box)
			var tex := TextureRect.new()
			var region := AtlasTexture.new()
			region.atlas = atlas
			region.region = Rect2(x * 32, y * 32, 32, 32)
			tex.texture = region
			tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tex.custom_minimum_size = Vector2(96, 80)
			tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			box.add_child(tex)
			var label := Label.new()
			label.text = "%d,%d" % [x,y]
			label.add_theme_font_size_override("font_size",18)
			box.add_child(label)
	await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png("/tmp/lab-atlas-contact.png")
	quit()
