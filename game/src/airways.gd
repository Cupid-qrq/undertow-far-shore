extends RefCounted
# A sparse visibility graph handles routing around the central reactor,
# support columns, overhangs and underwater tanks. Local steering can
# concentrate on short range obstacle clearance and flock separation.
var graphs = {}
const EXTENT = .879
const UP = Vector3.UP


func nodes(zone):
	var pts = []
	match zone:
		0:
			for x in [-16., -7., 0., 7., 16.]:
				for z in [-15., -5., 5., 15.]:
					pts.append(Vector3(x, 7.77 if abs(x) > 10. else 6.78, z))
			for x in [-2.5, 2.5]:
				for z in [24.6, 35.]:
					pts.append(Vector3(x, 5.64, z))
		1:
			for x in [-16., -11.68, -6.12, .0, 6.12, 11.68, 16.]:
				for z in [-42., -52.75, -59., -65.25, -75.81]:
					if x == .0 and z == -59.:
						continue
					pts.append(Vector3(x, 7.69, z))
			pts.append(Vector3(0., 4., -35.85))
			for x in [-15., 15.]:
				for z in [-55., -62.]:
					pts.append(Vector3(x, 1.82, z))
		2:
			pts.append(Vector3(0., 12., -119.))
			for i in 12:
				pts.append(Vector3(sin(i * PI / 6.) * 14., 12., cos(i * PI / 6.) * 14. - 119.))
			pts.append(Vector3(0., 10., -96.))
		3:
			for x in [-23.63, -12.76, .0, 12.76, 23.63]:
				for z in [-39., -29., -17., -6., 6., 18., 29.]:
					for y in [-81., -70.]:
						pts.append(Vector3(x, y, z))
	return pts


func clear(world, a, b, width = EXTENT):
	if not world.trace(a, b).is_empty():
		return false
	var offset = (b - a).cross(UP).normalized() * width
	if offset.length_squared() < .01:
		offset = Vector3.RIGHT * width
	return world.trace(a + offset, b + offset).is_empty() and world.trace(a - offset, b - offset).is_empty()


func construct(world, zone):
	var graph = AStar3D.new()
	var points = nodes(zone)
	for i in points.size():
		graph.add_point(i, points[i])
		for j in i:
			var a = points[i]
			var b = points[j]
			if a.distance_squared_to(b) > 17.1 * 17.1:
				continue
			if clear(world, a, b):
				graph.connect_points(i, j)
	graphs[zone] = graph


func nearest(world, graph, p, clearance = false):
	var best = -1
	var cost = INF
	for i in graph.get_point_ids():
		var q = graph.get_point_position(i)
		var d = p.distance_squared_to(q)
		if d >= cost:
			continue
		if clearance:
			if not clear(world, p, q, .42):
				continue
		elif not world.trace(p, q).is_empty():
			continue
		best = i
		cost = d
	if best < 0:
		best = graph.get_closest_point(p)
	return best


func path(world, zone, start, goal):
	if not graphs.has(zone):
		construct(world, zone)
	var graph = graphs[zone]
	var a = nearest(world, graph, start, true)
	var b = nearest(world, graph, goal, false)
	var pts = graph.get_point_path(a, b, true)
	# Skip corners where the entire hull has clear passage.
	var i = pts.size() - 1
	while i > 0:
		if clear(world, start, pts[i]):
			return pts.slice(i)
		i -= 1
	return pts
