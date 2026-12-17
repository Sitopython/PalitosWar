# La barra de recursos de arriba: cada cosa con su dibujo (moneda, trigo, piedra...) y su número
# adentro de una barra que se va llenando. Sin palabras: si pasás el ratón te dice qué es.
extends RefCounted

const Util = preload("res://scripts/util.gd")
const BORDE := Color("2a1d12")
const ALTO := 30.0


# Una barra: dibujo a la izquierda (en una medalla), relleno de 0 a 1 y el número. Devuelve su rectángulo.
static func barra(ci: CanvasItem, p: Vector2, ancho: float, icono: String, txt: String, lleno: float, color: Color,
		t: float, chico: String = "") -> Rect2:
	var r := Rect2(p, Vector2(ancho, ALTO))
	# el canal: madera bien oscura, hundida, con un borde dorado gastado
	Util.panel(ci, r, Color("140d08"), BORDE, 15, 2, 5)
	Util.filete(ci, r.grow(-2), Color(Util.ORO_FILETE, 0.4), 13, 1)
	var dentro := r.grow(-4)
	dentro.position.x += 16   # lo que queda tapado por la medalla no se llena
	dentro.size.x -= 16
	ci.draw_rect(Rect2(dentro.position.x, dentro.position.y + 1, dentro.size.x, 3), Color(0, 0, 0, 0.35))   # sombra interna
	if lleno > 0.0:
		var w := maxf(dentro.size.y, dentro.size.x * clampf(lleno, 0.0, 1.0))
		var rl := Rect2(dentro.position, Vector2(w, dentro.size.y))
		Util.panel(ci, rl, color.darkened(0.25), Color(0, 0, 0, 0), 11, 0)
		Util.panel(ci, Rect2(rl.position, Vector2(w, rl.size.y * 0.62)), color, Color(0, 0, 0, 0), 11, 0)
		Util.panel(ci, Rect2(rl.position + Vector2(5, 2), Vector2(w - 10, 5)), Color(1, 1, 1, 0.32), Color(0, 0, 0, 0), 3, 0)
	var x := r.position.x + 36
	var w_txt := r.end.x - 8 - x
	Util.texto(ci, Vector2(x, r.position.y + (3 if chico == "" else -1)), txt, 18, Color("fff6e0"), w_txt, true, 5, Color(0.08, 0.04, 0.02, 0.95))
	if chico != "":
		Util.texto(ci, Vector2(x, r.position.y + 17), chico, 10, Color(1, 0.9, 0.7), w_txt, true, 3, Color(0.08, 0.04, 0.02, 0.95))
	var c := r.position + Vector2(14, ALTO / 2)
	if icono != "oro":   # la moneda ya es redonda; los demás van en una medalla de madera con aro dorado
		ci.draw_circle(c + Vector2(0, 1.5), 19, BORDE, true, -1, true)
		ci.draw_circle(c, 17.5, Color("3d2a1b"), true, -1, true)
		ci.draw_circle(c + Vector2(0, -3), 14, Color("4d3524"), true, -1, true)
		ci.draw_arc(c, 17.5, 0, TAU, 40, Util.ORO_FILETE, 2.0, true)
		ci.draw_arc(c, 14.8, PI * 1.1, PI * 1.6, 12, Color(1, 0.9, 0.7, 0.35), 1.5, true)
	dibujo(ci, icono, c, t, 0.82 if icono != "oro" else 1.0)
	return r


static func dibujo(ci: CanvasItem, cual: String, c: Vector2, t: float, escala: float = 1.0) -> void:
	if escala != 1.0:   # se dibuja alrededor del (0, 0) y se lleva a c, más chico
		ci.draw_set_transform(c, 0.0, Vector2(escala, escala))
		c = Vector2.ZERO
	_dibujo(ci, cual, c, t)
	if escala != 1.0:
		ci.draw_set_transform(Vector2.ZERO)


static func _dibujo(ci: CanvasItem, cual: String, c: Vector2, t: float) -> void:
	match cual:
		"oro":   # una moneda con un palito grabado
			ci.draw_circle(c + Vector2(0, 2), 19, BORDE, true, -1, true)
			ci.draw_circle(c + Vector2(0, 1.5), 17, Color("a8701a"), true, -1, true)
			ci.draw_circle(c, 17, Color("f2b632"), true, -1, true)
			ci.draw_circle(c, 13, Color("d8942a"), true, -1, true)
			ci.draw_circle(c + Vector2(0, 0.8), 12, Color("ffd75e"), true, -1, true)
			var g := Color("a8701a")
			ci.draw_circle(c + Vector2(0, -5), 3.2, g, true, -1, true)
			ci.draw_line(c + Vector2(0, -2), c + Vector2(0, 4), g, 2.2, true)
			ci.draw_line(c + Vector2(-4.5, 0), c + Vector2(4.5, 0), g, 2.0, true)
			ci.draw_line(c + Vector2(0, 4), c + Vector2(-3.5, 8.5), g, 2.0, true)
			ci.draw_line(c + Vector2(0, 4), c + Vector2(3.5, 8.5), g, 2.0, true)
			ci.draw_arc(c, 15, PI * 1.05, PI * 1.5, 14, Color(1, 1, 0.85, 0.9), 2.0, true)
			var k := fmod(t, 3.0)   # un destello cada tanto
			if k < 0.6:
				var s := sin(k / 0.6 * PI) * 6.0
				var b := c + Vector2(9, -10)
				ci.draw_line(b - Vector2(s, 0), b + Vector2(s, 0), Color.WHITE, 1.6, true)
				ci.draw_line(b - Vector2(0, s), b + Vector2(0, s), Color.WHITE, 1.6, true)
		"comida":   # un atado de trigo
			for k in [-1, 1, 0]:
				var punta := c + Vector2(k * 9.0, -15 + absf(k) * 3)
				ci.draw_line(c + Vector2(-k * 4.0, 15), punta, BORDE, 5.0, true)
				ci.draw_line(c + Vector2(-k * 4.0, 15), punta, Color("cf9a35"), 2.4, true)
				for j in 4:
					var q := punta.lerp(c, j * 0.2)
					for lado in [-1, 1]:
						ci.draw_circle(q + Vector2(lado * 3.0, 0), 3.4, BORDE, true, -1, true)
						ci.draw_circle(q + Vector2(lado * 2.8, 0), 2.5, Color("ffd465"), true, -1, true)
			ci.draw_line(c + Vector2(-6, 6), c + Vector2(6, 6), BORDE, 6.0, true)
			ci.draw_line(c + Vector2(-5, 6), c + Vector2(5, 6), Color("c8452f"), 3.4, true)
		"madera":   # tres troncos apilados
			for q in [Vector2(-8, 7), Vector2(8, 7), Vector2(0, -6)]:
				var m: Vector2 = c + q
				ci.draw_circle(m, 9.5, BORDE, true, -1, true)
				ci.draw_circle(m, 7.8, Color("8a5730"), true, -1, true)
				ci.draw_circle(m, 6.0, Color("dcae72"), true, -1, true)
				ci.draw_arc(m, 3.8, 0, TAU, 18, Color("a8743f"), 1.3, true)
				ci.draw_circle(m, 1.4, Color("a8743f"), true, -1, true)
		"piedra":
			var pts := PackedVector2Array([c + Vector2(-16, 9), c + Vector2(-13, -5), c + Vector2(-3, -14), c + Vector2(9, -11),
					c + Vector2(16, 1), c + Vector2(13, 12), c + Vector2(-9, 14)])
			ci.draw_colored_polygon(pts, Color("9aa3b0"))
			ci.draw_colored_polygon(PackedVector2Array([pts[1], pts[2], pts[3], c + Vector2(2, -3)]), Color("cdd4de"))
			ci.draw_colored_polygon(PackedVector2Array([pts[3], pts[4], pts[5], c + Vector2(2, -3)]), Color("757e8c"))
			pts.append(pts[0])
			ci.draw_polyline(pts, BORDE, 2.4, true)
		"poder":   # dos espadas cruzadas
			for s in [-1.0, 1.0]:
				var a := c + Vector2(-11 * s, 12)
				var b := c + Vector2(11 * s, -14)
				ci.draw_line(a, b, BORDE, 7.0, true)
				ci.draw_line(a.lerp(b, 0.25), b, Color("e6ebf3"), 3.6, true)
				ci.draw_line(a, a.lerp(b, 0.25), Color("8a5a2a"), 3.6, true)
				var g := a.lerp(b, 0.28)
				ci.draw_line(g + Vector2(-5, -4 * s), g + Vector2(5, 4 * s), Color("f2b632"), 3.4, true)
		"palitos":
			for capa in 2:   # primero el borde, después el palito
				var col := Color("f6efe0") if capa == 0 else Color("1c1a1d")
				var e := 5.0 if capa == 0 else 0.0
				ci.draw_circle(c + Vector2(0, -9), 6.0 + e / 2, col, true, -1, true)
				for s in [[Vector2(0, -4), Vector2(0, 6)], [Vector2(-7, 2), Vector2(0, -2)], [Vector2(7, 2), Vector2(0, -2)],
						[Vector2(0, 6), Vector2(-5, 15)], [Vector2(0, 6), Vector2(5, 15)]]:
					ci.draw_line(c + s[0], c + s[1], col, 3.0 + e, true)
			ci.draw_line(c + Vector2(-4, -3), c + Vector2(4, -3), Color("e2b347"), 3.4, true)


# El cartelito que aparece al pasar el ratón.
static func cartel(ci: CanvasItem, r: Rect2, txt: String) -> void:
	var w := Util.ancho(txt, 14) + 28
	var c := Rect2(clampf(r.get_center().x - w / 2, 12, Datos.ANCHO - w - 12), r.end.y + 8, w, 30)
	Util.marco(ci, c, 8, 6)
	Util.texto(ci, c.position + Vector2(0, 5), txt, 14, Datos.TEXTO, w)
