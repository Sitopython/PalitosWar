# Dibujos de tu aldea (la fogata y lo que construís) y los íconos de la barra de botones.
# Todo está en unidades del mundo: un palito del mapa mide unas 27 unidades de alto.
extends RefCounted

const PIEDRA := Color("a59d92")
const PIEDRA_OSC := Color("7a7268")
const MADERA := Color("c79a62")
const MADERA_OSC := Color("8f6438")
const TECHO := Color("a8442f")
const LINEA := Color(0.22, 0.15, 0.1, 0.85)
const VIDRIO := Color("38506a")

# Dónde están las ventanas (o faroles) de cada edificio, para encenderlas de noche.
const LUCES := {
	"casa": [Vector2(-10.5, -18.5), Vector2(11.5, -18.5)],
	"casa2": [Vector2(-11, -13), Vector2(11, -13), Vector2(-11, -27), Vector2(11, -27), Vector2(0, -27)],
	"entrenamiento": [Vector2(-27, -31)],
	"fogata": [Vector2(0, -7)],
	"minita": [Vector2(-13, -22)],
	"ayuntamiento": [Vector2(-22, -24), Vector2(22, -24), Vector2(-22, -40), Vector2(22, -40), Vector2(0, -62)],
}


# Qué tan grande se ve cada edificio en el mapa (los dibujos están hechos más grandes).
# Las casas quedan del tamaño de las de los pueblos.
const ESCALA := {"casa": 0.55, "campo": 0.7, "entrenamiento": 0.55, "minita": 0.6,
	"ayuntamiento": 0.5, "fogata": 1.0, "contenedor": 0.6}
# Qué tan lleno está tu Contenedor de oro (0 a 1). Lo actualiza juego.gd.
static var llenado := 0.5


# Sin draw_set_transform: así funciona aunque el edificio entero esté achicado.
static func _elipse(ci: CanvasItem, c: Vector2, r: Vector2, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(c + Vector2(cos(TAU * i / 24.0) * r.x, sin(TAU * i / 24.0) * r.y))
	ci.draw_colored_polygon(pts, color)


static func escala(tipo: String) -> float:
	return float(ESCALA.get(tipo, 1.0))


# Las ventanas de un edificio ya ubicado en p (con su tamaño en el mapa).
static func luces(tipo: String, p: Vector2, nivel: int = 1) -> Array:
	var lista := []
	for w in LUCES.get("casa2" if tipo == "casa" and nivel >= 2 else tipo, []):
		lista.append(p + w * escala(tipo))
	return lista


static func _poli(ci: CanvasItem, p: Vector2, pts: Array, color: Color, borde: float = 0.0) -> void:
	var v := PackedVector2Array()
	for q in pts:
		v.append(p + q)
	ci.draw_colored_polygon(v, color)
	if borde > 0:
		v.append(v[0])
		ci.draw_polyline(v, LINEA, borde, true)


# tam < 0: el tamaño del mapa; tam > 0: ese tamaño (por ejemplo, 1 en el menú Construir).
static func dibujar(ci: CanvasItem, tipo: String, p: Vector2, nivel: int = 1, t: float = 0.0, tam: float = -1.0) -> void:
	var s := escala(tipo) if tam < 0 else tam
	ci.draw_set_transform(p * (1.0 - s), 0, Vector2(s, s))
	_dibujar(ci, tipo, p, nivel, t)
	ci.draw_set_transform(Vector2.ZERO)


static func _dibujar(ci: CanvasItem, tipo: String, p: Vector2, nivel: int, t: float) -> void:
	match tipo:
		"casa":
			if nivel >= 2:
				casa_piedra(ci, p, t)
			else:
				casa(ci, p, t)
		"campo": campo(ci, p)
		"entrenamiento": sala(ci, p, t)
		"fogata": fogata(ci, p, t)
		"minita": minita(ci, p, t)
		"ayuntamiento": ayuntamiento(ci, p, t)
		"contenedor": contenedor(ci, p, nivel, t)


# --------------------------------------------------------- contenedor de oro
# Un tonel grande y abierto: la montañita de monedas sube según cuánto oro tenés.
static func contenedor(ci: CanvasItem, p: Vector2, nivel: int, t: float) -> void:
	var piedra := nivel >= 2
	var cuerpo := Color("b4aa9b") if piedra else MADERA
	var junta := PIEDRA_OSC if piedra else MADERA_OSC
	var aro := Color("d9a93a") if piedra else Color("6d7482")
	_elipse(ci, p + Vector2(4, -1), Vector2(32, 9), Color(0, 0, 0, 0.22))
	# borde de atrás y el hueco
	_elipse(ci, p + Vector2(0, -30), Vector2(27, 9), junta)
	_elipse(ci, p + Vector2(0, -30), Vector2(23, 7), Color("2a1d12"))
	# el oro
	if llenado > 0.02:
		var alto := 4.0 + 16.0 * llenado
		var pts := PackedVector2Array()
		for i in 17:
			var a := PI + PI * i / 16.0
			pts.append(p + Vector2(cos(a) * 22.0, -29 + sin(a) * alto))
		ci.draw_colored_polygon(pts, Color("e0a52c"))
		for i in 11:
			var k := (i * 0.618) - floorf(i * 0.618)
			var x := -17.0 + i * 3.4
			var techo := alto * sqrt(maxf(0.0, 1.0 - x * x / 484.0))
			var q := p + Vector2(x, -30 - techo * (0.2 + 0.65 * k))
			_elipse(ci, q, Vector2(3.6, 2.5), Color("a8721a"))
			_elipse(ci, q + Vector2(0, -0.7), Vector2(3.4, 2.2), Color("ffd55c"))
		var b := p + Vector2(-6, -30 - alto * 0.7)   # un brillito
		var br := 2.0 + 2.0 * absf(sin(t * 2.0))
		ci.draw_line(b - Vector2(br, 0), b + Vector2(br, 0), Color(1, 1, 0.9, 0.9), 1.0, true)
		ci.draw_line(b - Vector2(0, br), b + Vector2(0, br), Color(1, 1, 0.9, 0.9), 1.0, true)
	# cuerpo, tapando la mitad de adelante del hueco
	var frente := PackedVector2Array()
	for i in 13:
		var a := PI * i / 12.0
		frente.append(p + Vector2(cos(a) * 27.0, -30 + sin(a) * 9.0))
	for i in 13:
		var a := PI - PI * i / 12.0
		frente.append(p + Vector2(cos(a) * 24.0, -6 + sin(a) * 7.0))
	ci.draw_colored_polygon(frente, cuerpo)
	for i in range(1, 8):
		var a := PI * i / 8.0
		ci.draw_line(p + Vector2(cos(a) * 27.0, -30 + sin(a) * 9.0), p + Vector2(cos(a) * 24.0, -6 + sin(a) * 7.0), junta, 1.0, true)
	for h in [0.22, 0.8]:
		var arco := PackedVector2Array()
		for i in 13:
			var a := PI * i / 12.0
			arco.append(p + Vector2(cos(a) * lerpf(27.2, 24.2, h), lerpf(-30.0, -6.0, h) + sin(a) * lerpf(9.0, 7.0, h)))
		ci.draw_polyline(arco, aro, 3.2, true)
	frente.append(frente[0])
	ci.draw_polyline(frente, LINEA, 1.0, true)
	# la moneda del frente
	ci.draw_circle(p + Vector2(0, -10), 6.5, Color("a8721a"), true, -1, true)
	ci.draw_circle(p + Vector2(0, -10), 5.3, Color("ffd55c"), true, -1, true)
	ci.draw_circle(p + Vector2(0, -12.2), 1.5, Color("a8721a"), true, -1, true)
	ci.draw_line(p + Vector2(0, -11), p + Vector2(0, -7), Color("a8721a"), 1.3, true)


# -------------------------------------------------------------------- minita
static func minita(ci: CanvasItem, p: Vector2, t: float) -> void:
	_elipse(ci, p + Vector2(4, 1), Vector2(32, 7), Color(0, 0, 0, 0.2))
	# lomita de roca
	_poli(ci, p, [Vector2(-30, 0), Vector2(-24, -20), Vector2(-10, -34), Vector2(8, -36), Vector2(24, -24), Vector2(30, 0)], Color("8f8676"), 1.2)
	_poli(ci, p, [Vector2(8, -36), Vector2(24, -24), Vector2(30, 0), Vector2(10, 0)], Color("756d60"))
	_poli(ci, p, [Vector2(-10, -34), Vector2(8, -36), Vector2(2, -28), Vector2(-8, -29)], Color("a89f90"))
	for q in [Vector2(-20, -8), Vector2(18, -14), Vector2(-4, -30), Vector2(22, -4)]:
		ci.draw_circle(p + q, 2.2, Color("6a6255"), true, -1, true)
	# entrada con marco de madera
	_poli(ci, p, [Vector2(-9, 0), Vector2(-9, -16), Vector2(0, -21), Vector2(9, -16), Vector2(9, 0)], Color("201812"))
	ci.draw_line(p + Vector2(-10, 0), p + Vector2(-10, -18), MADERA_OSC, 2.6, true)
	ci.draw_line(p + Vector2(10, 0), p + Vector2(10, -18), MADERA_OSC, 2.6, true)
	ci.draw_line(p + Vector2(-12, -18), p + Vector2(12, -18), MADERA, 3.0, true)
	# farol colgado
	ci.draw_line(p + Vector2(-13, -18), p + Vector2(-13, -20), Color("3b2a1e"), 1.0, true)
	ci.draw_circle(p + LUCES["minita"][0], 2.0, Color("ffd27a"), true, -1, true)
	# vías y carrito con piedras doradas
	ci.draw_line(p + Vector2(-4, 0), p + Vector2(-8, 10), Color("5b4630"), 1.2, true)
	ci.draw_line(p + Vector2(4, 0), p + Vector2(8, 10), Color("5b4630"), 1.2, true)
	var vaiven := sin(t * 1.5) * 1.5
	var c := p + Vector2(16 + vaiven, 4)
	_poli(ci, c, [Vector2(-7, -8), Vector2(7, -8), Vector2(5, 0), Vector2(-5, 0)], Color("6d7482"), 1.0)
	for q in [Vector2(-3, -9), Vector2(1, -10), Vector2(4, -8.5)]:
		ci.draw_circle(c + q, 2.0, Color("e2b347"), true, -1, true)
	ci.draw_circle(c + Vector2(-3.5, 0.5), 1.6, Color("2a1d12"), true, -1, true)
	ci.draw_circle(c + Vector2(3.5, 0.5), 1.6, Color("2a1d12"), true, -1, true)
	# pico apoyado
	ci.draw_line(p + Vector2(-22, 2), p + Vector2(-16, -12), MADERA, 1.6, true)
	ci.draw_arc(p + Vector2(-16, -12), 5, PI * 1.1, PI * 1.9, 10, Color("c9ccd4"), 1.8, true)


# -------------------------------------------------------------- ayuntamiento
static func ayuntamiento(ci: CanvasItem, p: Vector2, t: float) -> void:
	var pared := Color("e9dcc0")
	var pared_osc := Color("cdbd9c")
	_elipse(ci, p + Vector2(5, 1), Vector2(44, 9), Color(0, 0, 0, 0.2))
	# base de piedra y escalones
	ci.draw_rect(Rect2(p + Vector2(-38, -8), Vector2(76, 8)), PIEDRA)
	ci.draw_rect(Rect2(p + Vector2(-38, -8), Vector2(76, 8)), LINEA, false, 0.8)
	ci.draw_rect(Rect2(p + Vector2(-9, -3), Vector2(18, 3)), PIEDRA.lightened(0.15))
	# cuerpo de dos pisos
	ci.draw_rect(Rect2(p + Vector2(-34, -48), Vector2(68, 40)), pared)
	ci.draw_rect(Rect2(p + Vector2(14, -48), Vector2(20, 40)), pared_osc)
	ci.draw_line(p + Vector2(-34, -31), p + Vector2(34, -31), MADERA_OSC, 2.0, true)   # cornisa del primer piso
	for x in [-34.0, -12.0, 12.0, 34.0]:
		ci.draw_line(p + Vector2(x, -48), p + Vector2(x, -8), MADERA_OSC, 1.6, true)
	# puerta
	ci.draw_rect(Rect2(p + Vector2(-6, -22), Vector2(12, 14)), Color("5b3a20"))
	ci.draw_circle(p + Vector2(0, -22), 6, Color("5b3a20"), true, -1, true)
	ci.draw_line(p + Vector2(0, -28), p + Vector2(0, -8), Color("3b2a1e"), 0.8, true)
	# ventanas
	for i in 4:
		var c: Vector2 = p + LUCES["ayuntamiento"][i]
		ci.draw_rect(Rect2(c - Vector2(4, 4.5), Vector2(8, 9)), VIDRIO)
		ci.draw_rect(Rect2(c - Vector2(4, 4.5), Vector2(8, 9)), Color("6b4423"), false, 1.2)
		ci.draw_line(c - Vector2(0, 4.5), c + Vector2(0, 4.5), Color("6b4423"), 0.8, true)
		ci.draw_rect(Rect2(c + Vector2(-6, 4.5), Vector2(12, 1.8)), Color("6b4423"))   # macetero
		ci.draw_circle(c + Vector2(-3, 4), 1.4, Color("d9708a"), true, -1, true)
		ci.draw_circle(c + Vector2(2, 4), 1.4, Color("f2e05a"), true, -1, true)
	# techo y torre del reloj
	_poli(ci, p, [Vector2(-40, -46), Vector2(-28, -60), Vector2(28, -60), Vector2(40, -46)], Color("4d6a8a"), 1.2)
	_poli(ci, p, [Vector2(14, -60), Vector2(28, -60), Vector2(40, -46), Vector2(14, -46)], Color("3e5873"))
	ci.draw_rect(Rect2(p + Vector2(-9, -74), Vector2(18, 16)), pared)
	ci.draw_rect(Rect2(p + Vector2(-9, -74), Vector2(18, 16)), LINEA, false, 1.0)
	ci.draw_circle(p + LUCES["ayuntamiento"][4], 5.5, Color("f6f0e0"), true, -1, true)
	ci.draw_arc(p + LUCES["ayuntamiento"][4], 5.5, 0, TAU, 20, Color("3b2a1e"), 1.0, true)
	var ang := t * 0.2
	ci.draw_line(p + LUCES["ayuntamiento"][4], p + LUCES["ayuntamiento"][4] + Vector2.from_angle(ang) * 4.0, Color("3b2a1e"), 1.0, true)
	ci.draw_line(p + LUCES["ayuntamiento"][4], p + LUCES["ayuntamiento"][4] + Vector2.from_angle(ang * 12.0) * 2.6, Color("3b2a1e"), 1.0, true)
	_poli(ci, p, [Vector2(-12, -73), Vector2(0, -88), Vector2(12, -73)], Color("4d6a8a"), 1.2)
	ci.draw_line(p + Vector2(0, -88), p + Vector2(0, -98), Color("3b2a1e"), 1.2, true)
	_poli(ci, p, [Vector2(0, -98), Vector2(9 + sin(t * 3.0), -95), Vector2(0, -92)], Color("e2b347"))


# --------------------------------------------------------------------- casa
static func casa(ci: CanvasItem, p: Vector2, t: float) -> void:
	_elipse(ci, p + Vector2(4, 1), Vector2(26, 6), Color(0, 0, 0, 0.2))
	# zócalo de piedra
	ci.draw_rect(Rect2(p + Vector2(-20, -7), Vector2(40, 7)), PIEDRA)
	for x in [-14.0, -4.0, 7.0, 15.0]:
		ci.draw_line(p + Vector2(x, -7), p + Vector2(x, 0), PIEDRA_OSC, 0.8, true)
	ci.draw_line(p + Vector2(-20, -3.5), p + Vector2(20, -3.5), PIEDRA_OSC, 0.8, true)
	# paredes de tablas
	ci.draw_rect(Rect2(p + Vector2(-18, -29), Vector2(36, 22)), MADERA)
	ci.draw_rect(Rect2(p + Vector2(6, -29), Vector2(12, 22)), MADERA.darkened(0.15))
	for x in range(-15, 18, 4):
		ci.draw_line(p + Vector2(x, -28), p + Vector2(x, -7), MADERA_OSC, 0.7, true)
	# chimenea y humo
	ci.draw_rect(Rect2(p + Vector2(9, -46), Vector2(6, 12)), PIEDRA_OSC)
	ci.draw_rect(Rect2(p + Vector2(8, -47), Vector2(8, 2.5)), PIEDRA)
	for i in 4:
		var k := fmod(t * 0.35 + i * 0.25, 1.0)
		ci.draw_circle(p + Vector2(12 + sin(k * 6.0 + i) * 3.0 + k * 6.0, -50 - k * 24), 2.0 + k * 3.5,
				Color(0.85, 0.85, 0.85, 0.45 * (1.0 - k)), true, -1, true)
	# techo de tejas
	_poli(ci, p, [Vector2(-23, -27), Vector2(0, -45), Vector2(23, -27)], TECHO, 1.2)
	_poli(ci, p, [Vector2(0, -45), Vector2(23, -27), Vector2(9, -27)], TECHO.darkened(0.18))
	for k in 3:
		var y := -32.0 - k * 4.5
		var ancho := (y + 45.0) / 18.0 * 23.0
		ci.draw_line(p + Vector2(-ancho, y), p + Vector2(ancho, y), TECHO.darkened(0.3), 0.8, true)
	# puerta y ventanas
	ci.draw_rect(Rect2(p + Vector2(-4, -17), Vector2(8, 10)), Color("5b3a20"))
	ci.draw_circle(p + Vector2(0, -17), 4, Color("5b3a20"), true, -1, true)
	ci.draw_circle(p + Vector2(2.3, -12), 0.8, Color("e2b347"), true, -1, true)
	for c in LUCES["casa"]:
		ci.draw_rect(Rect2(p + c - Vector2(3.5, 3.5), Vector2(7, 7)), VIDRIO)
		ci.draw_rect(Rect2(p + c - Vector2(3.5, 3.5), Vector2(7, 7)), Color("6b4423"), false, 1.2)
		ci.draw_line(p + c - Vector2(3.5, 0), p + c + Vector2(3.5, 0), Color("6b4423"), 0.8, true)
		ci.draw_line(p + c - Vector2(0, 3.5), p + c + Vector2(0, 3.5), Color("6b4423"), 0.8, true)
	ci.draw_rect(Rect2(p + Vector2(-18, -29), Vector2(36, 22)), LINEA, false, 1.0)


# La casa mejorada (nivel 2): de piedra, más alta, con techo de pizarra y dos pisos de ventanas.
static func casa_piedra(ci: CanvasItem, p: Vector2, t: float) -> void:
	_elipse(ci, p + Vector2(4, 1), Vector2(28, 6), Color(0, 0, 0, 0.22))
	var piedra := Color("bdb4a6")
	ci.draw_rect(Rect2(p + Vector2(-20, -36), Vector2(40, 36)), piedra)
	ci.draw_rect(Rect2(p + Vector2(7, -36), Vector2(13, 36)), piedra.darkened(0.15))
	# hileras de piedras
	for fila in 6:
		var y := -6.0 - fila * 6.0
		ci.draw_line(p + Vector2(-20, y), p + Vector2(20, y), PIEDRA_OSC, 0.7, true)
		for k in 4:
			var x := -16.0 + k * 10.0 + (5.0 if fila % 2 == 1 else 0.0)
			ci.draw_line(p + Vector2(x, y), p + Vector2(x, y + 6), PIEDRA_OSC, 0.6, true)
	# esquinas de piedra más clara
	for x in [-20.0, 16.0]:
		for fila in 6:
			ci.draw_rect(Rect2(p + Vector2(x, -6.0 - fila * 6.0), Vector2(4, 5)), Color("d8d0c2"))
	# chimenea de piedra y humo
	ci.draw_rect(Rect2(p + Vector2(10, -58), Vector2(7, 14)), PIEDRA_OSC)
	for i in 4:
		var k := fmod(t * 0.35 + i * 0.25, 1.0)
		ci.draw_circle(p + Vector2(13.5 + sin(k * 6.0 + i) * 3.0 + k * 6.0, -62 - k * 24), 2.0 + k * 3.5,
				Color(0.85, 0.85, 0.85, 0.45 * (1.0 - k)), true, -1, true)
	# techo de pizarra
	var pizarra := Color("566273")
	_poli(ci, p, [Vector2(-24, -34), Vector2(0, -54), Vector2(24, -34)], pizarra, 1.2)
	_poli(ci, p, [Vector2(0, -54), Vector2(24, -34), Vector2(9, -34)], pizarra.darkened(0.2))
	for k in 3:
		var y := -39.0 - k * 4.5
		var ancho := (y + 54.0) / 20.0 * 24.0
		ci.draw_line(p + Vector2(-ancho, y), p + Vector2(ancho, y), pizarra.darkened(0.35), 0.8, true)
	# puerta con arco y ventanas en los dos pisos
	ci.draw_rect(Rect2(p + Vector2(-4.5, -11), Vector2(9, 11)), Color("4a2f18"))
	ci.draw_circle(p + Vector2(0, -11), 4.5, Color("4a2f18"), true, -1, true)
	ci.draw_arc(p + Vector2(0, -11), 5.5, PI, TAU, 10, Color("d8d0c2"), 1.6, true)
	for c in [Vector2(-11, -13), Vector2(11, -13), Vector2(-11, -27), Vector2(11, -27), Vector2(0, -27)]:
		ci.draw_rect(Rect2(p + c - Vector2(3, 3.5), Vector2(6, 7)), VIDRIO)
		ci.draw_rect(Rect2(p + c - Vector2(3, 3.5), Vector2(6, 7)), Color("d8d0c2"), false, 1.2)
	# macetas con flores
	for x in [-11.0, 11.0]:
		ci.draw_rect(Rect2(p + Vector2(x - 4, -9), Vector2(8, 2.5)), Color("8a5a2a"))
		for k in 3:
			ci.draw_circle(p + Vector2(x - 2.5 + k * 2.5, -10), 1.2, [Color("e05a7a"), Color("f2d04a"), Color("e05a7a")][k], true, -1, true)
	ci.draw_rect(Rect2(p + Vector2(-20, -36), Vector2(40, 36)), LINEA, false, 1.0)


# -------------------------------------------------------------------- campo
static func campo(ci: CanvasItem, p: Vector2) -> void:
	var esq := [Vector2(-30, -16), Vector2(28, -18), Vector2(31, 12), Vector2(-28, 14)]
	_poli(ci, p, esq, Color("9a7448"), 1.0)
	for f in 6:
		var k := (f + 0.5) / 6.0
		var a: Vector2 = esq[0].lerp(esq[3], k)
		var b: Vector2 = esq[1].lerp(esq[2], k)
		ci.draw_line(p + a + Vector2(2, 0), p + b - Vector2(2, 0), Color("7a5634"), 1.4, true)
		for s in 9:
			var q: Vector2 = p + a.lerp(b, (s + 0.5) / 9.0) + Vector2(0, -1)
			ci.draw_line(q, q + Vector2(-0.8, -4.5), Color("d9b44a"), 1.1, true)
			ci.draw_circle(q + Vector2(-0.8, -5), 1.1, Color("e8c95e"), true, -1, true)
	# cerquito
	for i in 4:
		var a: Vector2 = esq[i]
		var b: Vector2 = esq[(i + 1) % 4]
		ci.draw_line(p + a + Vector2(0, -3), p + b + Vector2(0, -3), Color("6b4423"), 1.0, true)
		ci.draw_line(p + a, p + a + Vector2(0, -5), Color("6b4423"), 1.4, true)


# ------------------------------------------------------ sala de entrenamiento
static func sala(ci: CanvasItem, p: Vector2, t: float) -> void:
	_elipse(ci, p + Vector2(3, -2), Vector2(44, 19), Color(0, 0, 0, 0.15))
	_elipse(ci, p + Vector2(0, -4), Vector2(42, 18), Color("d8c08a"))
	_elipse(ci, p + Vector2(0, -4), Vector2(36, 14), Color("e3cf9c"))
	# cerca de atrás
	for i in 9:
		var a := PI + PI * i / 8.0
		var q := p + Vector2(cos(a) * 42, sin(a) * 18 - 4)
		ci.draw_line(q, q + Vector2(0, -8), Color("6b4423"), 1.6, true)
	var pts := PackedVector2Array()
	for i in 17:
		var a := PI + PI * i / 16.0
		pts.append(p + Vector2(cos(a) * 42, sin(a) * 18 - 10))
	ci.draw_polyline(pts, Color("8a5a32"), 1.4, true)
	# alero con farol, a la izquierda
	ci.draw_line(p + Vector2(-34, -6), p + Vector2(-34, -30), Color("6b4423"), 2.0, true)
	ci.draw_line(p + Vector2(-16, -10), p + Vector2(-16, -32), Color("6b4423"), 2.0, true)
	_poli(ci, p, [Vector2(-40, -28), Vector2(-25, -40), Vector2(-10, -30), Vector2(-25, -22)], TECHO.darkened(0.1), 1.0)
	ci.draw_circle(p + LUCES["entrenamiento"][0], 2.2, Color("ffd27a"), true, -1, true)
	# estante de armas
	ci.draw_line(p + Vector2(-31, -14), p + Vector2(-19, -16), Color("6b4423"), 1.6, true)
	for k in 3:
		var x := -29.0 + k * 4.5
		ci.draw_line(p + Vector2(x, -10), p + Vector2(x + 1.5, -26), Color("c9ccd4"), 1.1, true)
	# muñecos de paja para practicar
	for d in [Vector2(4, -6), Vector2(22, -1)]:
		var q: Vector2 = p + d
		var bamboleo := sin(t * 3.0 + d.x) * 0.8
		ci.draw_line(q, q + Vector2(0, -20), Color("6b4423"), 1.8, true)
		ci.draw_line(q + Vector2(-6, -15), q + Vector2(6, -15), Color("6b4423"), 1.6, true)
		_elipse(ci, q + Vector2(bamboleo, -13), Vector2(4.5, 6), Color("e0c060"))
		ci.draw_line(q + Vector2(-4 + bamboleo, -11), q + Vector2(4 + bamboleo, -11), Color("a8862f"), 1.0, true)
		ci.draw_circle(q + Vector2(bamboleo, -22), 3.5, Color("e0c060"), true, -1, true)
	# blanco de tiro
	var b := p + Vector2(34, -18)
	ci.draw_line(b + Vector2(-3, 8), b, Color("6b4423"), 1.4, true)
	ci.draw_line(b + Vector2(3, 8), b, Color("6b4423"), 1.4, true)
	for k in 3:
		ci.draw_circle(b, 6.0 - k * 2.0, [Color("f4f1ea"), Color("c0392b"), Color("f4f1ea")][k], true, -1, true)


# -------------------------------------------------------------------- fogata
static func fogata(ci: CanvasItem, p: Vector2, t: float) -> void:
	# carpa del campamento
	_poli(ci, p, [Vector2(-46, 0), Vector2(-32, -22), Vector2(-18, 0)], Color("d9c9a3"), 1.0)
	_poli(ci, p, [Vector2(-32, -22), Vector2(-18, 0), Vector2(-27, 0)], Color("bba97f"))
	_poli(ci, p, [Vector2(-35, 0), Vector2(-32, -9), Vector2(-29, 0)], Color("5b4630"))
	# piedras, troncos y fuego
	for i in 8:
		var a := TAU * i / 8.0
		ci.draw_circle(p + Vector2(cos(a) * 9, sin(a) * 4), 2.6, PIEDRA_OSC if i % 2 == 0 else PIEDRA, true, -1, true)
	ci.draw_line(p + Vector2(-6, 1), p + Vector2(6, -3), Color("5c3a1f"), 2.6, true)
	ci.draw_line(p + Vector2(-6, -3), p + Vector2(6, 1), Color("6b4423"), 2.6, true)
	for k in 3:
		var alto := 12.0 - k * 3.5 + sin(t * 9.0 + k * 2.0) * 1.8
		var ancho := 5.0 - k * 1.3
		var col: Color = [Color("e8642c"), Color("f6a33a"), Color("ffe27a")][k]
		_poli(ci, p, [Vector2(-ancho, -1), Vector2(sin(t * 7.0 + k) * 1.5, -1 - alto), Vector2(ancho, -1)], col)
	# tronco para sentarse
	_elipse(ci, p + Vector2(22, 4), Vector2(8, 2.5), Color("6b4423"))
	_elipse(ci, p + Vector2(29, 4), Vector2(1.6, 2.5), Color("c79a62"))


# ------------------------------------------------------------------ íconos
static func icono(ci: CanvasItem, cual: String, c: Vector2, color: Color) -> void:
	var oscuro := Color("2a1d12")
	match cual:
		"construir":   # martillo
			ci.draw_line(c + Vector2(-9, 11), c + Vector2(5, -3), Color("b07a45"), 4.0, true)
			ci.draw_line(c + Vector2(-9, 11), c + Vector2(5, -3), oscuro, 1.0, true)
			var cab := PackedVector2Array([c + Vector2(-2, -8), c + Vector2(6, -16), c + Vector2(13, -9), c + Vector2(5, -1)])
			ci.draw_colored_polygon(cab, Color("c9ccd4"))
			cab.append(cab[0])
			ci.draw_polyline(cab, oscuro, 1.4, true)
			ci.draw_line(c + Vector2(6, -16), c + Vector2(13, -9), Color("8d93a0"), 2.5, true)
		"aldea":   # casita
			ci.draw_rect(Rect2(c + Vector2(-9, -2), Vector2(18, 13)), color)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-13, -1), c + Vector2(0, -13), c + Vector2(13, -1)]), Color("c25e3e"))
			ci.draw_rect(Rect2(c + Vector2(-2.5, 4), Vector2(5, 7)), oscuro)
		"palitos":   # tres palitos
			for k in 3:
				var q := c + Vector2(-9 + k * 9, 0) + Vector2(0, -3 if k == 1 else 0)
				ci.draw_circle(q + Vector2(0, -7), 3.4, color, true, -1, true)
				ci.draw_line(q + Vector2(0, -4), q + Vector2(0, 5), color, 2.2, true)
				ci.draw_line(q + Vector2(0, 5), q + Vector2(-3, 11), color, 2.0, true)
				ci.draw_line(q + Vector2(0, 5), q + Vector2(3, 11), color, 2.0, true)
				ci.draw_line(q + Vector2(-4, 0), q + Vector2(4, 0), color, 2.0, true)
		"arbol":   # árbol de mejoras: flechas que suben
			ci.draw_line(c + Vector2(0, 12), c + Vector2(0, -6), color, 2.4, true)
			ci.draw_line(c + Vector2(0, 3), c + Vector2(-9, -5), color, 2.0, true)
			ci.draw_line(c + Vector2(0, 3), c + Vector2(9, -5), color, 2.0, true)
			for q in [Vector2(0, -9), Vector2(-10, -8), Vector2(10, -8)]:
				ci.draw_circle(c + q, 3.6, Datos.ORO, true, -1, true)
		"heroes":   # estrella
			var pts := PackedVector2Array()
			for i in 10:
				var r := 13.0 if i % 2 == 0 else 5.5
				pts.append(c + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * r)
			ci.draw_colored_polygon(pts, Datos.ORO)
			pts.append(pts[0])
			ci.draw_polyline(pts, oscuro, 1.0, true)
		"ruleta":
			for i in 6:
				var a0 := TAU * i / 6.0 + 0.2
				var pts := PackedVector2Array([c])
				for k in 7:
					pts.append(c + Vector2.from_angle(a0 + TAU / 6.0 * k / 6.0) * 12.0)
				ci.draw_colored_polygon(pts, [Color("3a95de"), Color("e8822d"), Color("c0392b"), Color("4caf50"), Color("e6c84a"), Color("2e6b3f")][i])
			ci.draw_arc(c, 12, 0, TAU, 28, oscuro, 1.2, true)
			ci.draw_circle(c, 2.5, oscuro, true, -1, true)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -16), c + Vector2(4, -16), c + Vector2(0, -9)]), Color.WHITE)
		"villanos":   # calavera
			ci.draw_circle(c + Vector2(0, -2), 10, color, true, -1, true)
			ci.draw_rect(Rect2(c + Vector2(-6, 4), Vector2(12, 7)), color)
			ci.draw_circle(c + Vector2(-4, -2), 3, oscuro, true, -1, true)
			ci.draw_circle(c + Vector2(4, -2), 3, oscuro, true, -1, true)
			for x in [-3.0, 0.0, 3.0]:
				ci.draw_line(c + Vector2(x, 6), c + Vector2(x, 11), oscuro, 1.0, true)
		"ranking":   # copa
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -11), c + Vector2(9, -11), c + Vector2(6, 0),
					c + Vector2(0, 3), c + Vector2(-6, 0)]), Datos.ORO)
			ci.draw_arc(c + Vector2(-9, -6), 4, PI * 0.5, PI * 1.5, 12, Datos.ORO, 2.0, true)
			ci.draw_arc(c + Vector2(9, -6), 4, -PI * 0.5, PI * 0.5, 12, Datos.ORO, 2.0, true)
			ci.draw_rect(Rect2(c + Vector2(-1.5, 3), Vector2(3, 5)), Datos.ORO)
			ci.draw_rect(Rect2(c + Vector2(-7, 8), Vector2(14, 4)), Datos.ORO.darkened(0.2))
		"ayuda":
			ci.draw_circle(c, 12, Color("3a95de"), true, -1, true)
			ci.draw_arc(c, 12, 0, TAU, 28, oscuro, 1.2, true)
		"aliados":   # dos palitos de la mano, con una estrella arriba
			for k in 2:
				var q := c + Vector2(-6 + k * 12, 2)
				var col: Color = [Color("3a95de"), Color("e8822d")][k]
				ci.draw_circle(q + Vector2(0, -6), 3.6, col, true, -1, true)
				ci.draw_line(q + Vector2(0, -3), q + Vector2(0, 6), col, 2.2, true)
				ci.draw_line(q + Vector2(0, 6), q + Vector2(-3, 12), col, 2.0, true)
				ci.draw_line(q + Vector2(0, 6), q + Vector2(3, 12), col, 2.0, true)
			ci.draw_line(c + Vector2(-6, 0), c + Vector2(6, 0), color, 2.0, true)
			ci.draw_line(c + Vector2(-6, -1), c + Vector2(-10, 4), Color("3a95de"), 2.0, true)
			ci.draw_line(c + Vector2(6, -1), c + Vector2(10, 4), Color("e8822d"), 2.0, true)
			var pts := PackedVector2Array()
			for i in 10:
				pts.append(c + Vector2(0, -14) + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * (5.5 if i % 2 == 0 else 2.3))
			ci.draw_colored_polygon(pts, Datos.ORO)
		"comercio":   # carrito con trigo
			ci.draw_rect(Rect2(c + Vector2(-12, -4), Vector2(20, 8)), Color("9b6a3c"))
			ci.draw_rect(Rect2(c + Vector2(-12, -4), Vector2(20, 8)), oscuro, false, 1.0)
			for s in [-8.0, -2.0, 4.0]:
				ci.draw_circle(c + Vector2(s, -7), 4.0, Color("e7c66a"), true, -1, true)
			ci.draw_line(c + Vector2(8, 0), c + Vector2(14, -6), Color("b07a45"), 2.0, true)
			for x in [-7.0, 3.0]:
				ci.draw_circle(c + Vector2(x, 7), 4.0, oscuro, true, -1, true)
				ci.draw_circle(c + Vector2(x, 7), 1.6, Color("b08a5a"), true, -1, true)
		"ajustes":   # engranaje
			var pts := PackedVector2Array()
			for i in 48:
				var a := TAU * i / 48.0
				var r := 12.0 if (i / 3) % 2 == 0 else 9.0
				pts.append(c + Vector2.from_angle(a + 0.13) * r)
			ci.draw_colored_polygon(pts, Color("b9c0cc"))
			pts.append(pts[0])
			ci.draw_polyline(pts, oscuro, 1.2, true)
			ci.draw_circle(c, 4.5, Color("3a3024"), true, -1, true)
			ci.draw_arc(c, 4.5, 0, TAU, 16, oscuro, 1.0, true)


# Un candadito, para lo que todavía no está disponible.
static func candado(ci: CanvasItem, c: Vector2, tam: float = 1.0) -> void:
	var oscuro := Color("2a1d12")
	ci.draw_arc(c + Vector2(0, -4) * tam, 5.0 * tam, PI, TAU, 14, Color("c9ccd4"), 2.6 * tam, true)
	ci.draw_arc(c + Vector2(0, -4) * tam, 5.0 * tam, PI, TAU, 14, oscuro, 0.8 * tam, true)
	var r := Rect2(c + Vector2(-7.5, -4) * tam, Vector2(15, 12) * tam)
	ci.draw_rect(r, Datos.ORO)
	ci.draw_rect(r, oscuro, false, 1.2 * tam)
	ci.draw_circle(c + Vector2(0, 1) * tam, 2.0 * tam, oscuro, true, -1, true)
	ci.draw_line(c + Vector2(0, 1) * tam, c + Vector2(0, 5) * tam, oscuro, 1.4 * tam, true)
