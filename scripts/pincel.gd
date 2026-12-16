# Un "lienzo de mentira" que tiene los mismos métodos de dibujo que un CanvasItem
# (draw_circle, draw_colored_polygon, draw_line...), pero en vez de dibujar junta todos
# los triángulos en una sola malla. Así un pedazo del mapa con miles de árboles se dibuja
# de un solo golpe, sin llenar la memoria de la placa de video.
extends RefCounted

var v := PackedVector2Array()
var c := PackedColorArray()
var xf := Transform2D.IDENTITY


func draw_set_transform(pos: Vector2, rot: float = 0.0, escala: Vector2 = Vector2.ONE) -> void:
	xf = Transform2D(rot, escala, 0.0, pos)


func _tri(a: Vector2, b: Vector2, d: Vector2, col: Color) -> void:
	v.append(xf * a)
	v.append(xf * b)
	v.append(xf * d)
	c.append(col)
	c.append(col)
	c.append(col)


func draw_circle(p: Vector2, r: float, col: Color, _relleno: bool = true, _ancho: float = -1.0, _aa: bool = false) -> void:
	var n := clampi(int(r * 0.9), 8, 22)
	var prev := p + Vector2(r, 0)
	for i in range(1, n + 1):
		var sig := p + Vector2.from_angle(TAU * i / n) * r
		_tri(p, prev, sig, col)
		prev = sig


func draw_colored_polygon(pts: PackedVector2Array, col: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(pts)
	if idx.is_empty():
		for i in range(1, pts.size() - 1):
			_tri(pts[0], pts[i], pts[i + 1], col)
		return
	for i in range(0, idx.size(), 3):
		_tri(pts[idx[i]], pts[idx[i + 1]], pts[idx[i + 2]], col)


func draw_rect(r: Rect2, col: Color, relleno: bool = true, ancho: float = 1.0) -> void:
	if relleno:
		_tri(r.position, Vector2(r.end.x, r.position.y), r.end, col)
		_tri(r.position, r.end, Vector2(r.position.x, r.end.y), col)
		return
	var esq := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i in 4:
		draw_line(esq[i], esq[i + 1], col, ancho)


func draw_line(a: Vector2, b: Vector2, col: Color, ancho: float = 1.0, _aa: bool = false) -> void:
	if a == b:
		return
	var n := (b - a).orthogonal().normalized() * maxf(ancho, 0.8) * 0.5
	_tri(a - n, a + n, b + n, col)
	_tri(a - n, b + n, b - n, col)


func draw_polyline(pts: PackedVector2Array, col: Color, ancho: float = 1.0, _aa: bool = false) -> void:
	for i in pts.size() - 1:
		draw_line(pts[i], pts[i + 1], col, ancho)
		if ancho >= 3.0 and i > 0:
			draw_circle(pts[i], ancho * 0.5, col)


func vacio() -> bool:
	return v.is_empty()


func malla() -> ArrayMesh:
	var m := ArrayMesh.new()
	if v.is_empty():
		return m
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_COLOR] = c
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
