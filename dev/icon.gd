extends SceneTree


func _initialize():
	var svg = FileAccess.get_file_as_string("res://art/crest.svg")
	var out = FileAccess.open("res://../.tools/UNDERTOW.ico", FileAccess.WRITE)
	var sizes = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256]
	out.store_16(0)
	out.store_16(1)
	out.store_16(sizes.size())
	var images = []
	var offset = 6 + sizes.size() * 16
	for dim in sizes:
		var im = Image.new()
		var err = im.load_svg_from_string(svg, dim / 256.)
		if err != OK:
			quit(2)
			return
		var bytes = im.save_png_to_buffer()
		out.store_8(dim % 256)
		out.store_8(dim % 256)
		out.store_16(0)
		out.store_16(1)
		out.store_16(32)
		out.store_32(bytes.size())
		out.store_32(offset)
		images.append(bytes)
		offset += bytes.size()
	for data in images:
		out.store_buffer(data)
	out.close()
	quit()
