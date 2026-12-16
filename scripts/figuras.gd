# Dibujos de los personajes en estilo ilustrado (vectorial, sin pixel art):
# los palitos del árbol de mejoras, los héroes y los villanos.
#
# Uso:  Figuras.dibujar(canvas_item, "naranja", pie, escala, tiempo)
# "pie" es el punto entre los dos pies; la figura mide unas 60 unidades * escala.
extends RefCounted

const Util = preload("res://scripts/util.gd")

const NEGRO := Color("15161c")
const CONTORNO := Color(0.08, 0.07, 0.09, 0.9)
const ACERO := Color("b9c0cc")
const ACERO_OSC := Color("6d7482")
const MADERA := Color("8a5a32")
const MADERA_OSC := Color("5c3a1f")
const ORO := Color("e2b347")
const PAJA := Color("e8bd55")
const PIEL_TRAPO := Color("efd9b0")

static var ci: CanvasItem
static var o := Vector2.ZERO     # origen (pies)
static var s := 1.0              # escala
static var t := 0.0              # tiempo, para animar brillos y humo
static var espejo := 1.0         # 1 = mira a la derecha, -1 = a la izquierda
static var ultra := false        # calidad ultra: los palitos del mapa caminan con más detalle


# ------------------------------------------------------------ punto de entrada
static func dibujar(p_ci: CanvasItem, id: String, pie: Vector2, escala: float = 1.0,
		tiempo: float = 0.0, extra: Dictionary = {}) -> void:
	ci = p_ci
	o = pie
	s = escala
	t = tiempo
	espejo = -1.0 if extra.get("izquierda", false) else 1.0
	match id:
		"palito": cuerpo(NEGRO)
		"granjero1": _granjero(1)
		"granjero2": _granjero(2)
		"minero1": _minero(1)
		"minero2": _minero(2)
		"guerrero": _guerrero()
		"espadachin1": _espadachin(1)
		"espadachin2": _espadachin(2)
		"caballero": _caballero()
		"arquero1": _arquero(1)
		"arquero2": _arquero(2)
		"arquero3": _arquero(3)
		"magia1": _mago(1)
		"magia2": _mago(2)
		"mago": _mago(3)
		"cian": _cian(str(extra.get("piedra", "ataque")))
		"celeste": _celeste()
		"naranja": _naranja()
		"rojo": _rojo()
		"verde": _verde()
		"amarillo": _amarillo()
		"oshi": _oshi()
		"maestro": _maestro()
		"ouster": _ouster()
		"marron": _marron()
		"muneca": _muneca(true)
		"cristal": _cristal()
		_: cuerpo(NEGRO)


# Palito chiquito para el mapa (negro, con una banda del color de su nación).
# Un palito del mapa. "ropa" dice su oficio y los colores de su ropa:
# {"oficio": campesino, minero, soldado, lenador, mercader, dama, monje o nino,
#  "tela": Color, "tela2": Color, "mira": 1 o -1}
const OFICIOS := ["campesino", "campesino", "minero", "soldado", "soldado", "lenador", "mercader", "dama", "dama", "monje", "nino"]


static func palito_mapa(p_ci: CanvasItem, pie: Vector2, escala: float, color_nacion: Color,
		fase: float, caminando: bool, ropa: Dictionary = {}) -> void:
	ci = p_ci
	o = pie
	var oficio: String = ropa.get("oficio", "")
	s = escala * (0.72 if oficio == "nino" else 1.0)
	espejo = float(ropa.get("mira", 1.0))
	var tela: Color = ropa.get("tela", color_nacion)
	var tela2: Color = ropa.get("tela2", MADERA)
	var paso := sin(fase) * 6.0 if caminando else 0.0
	var pose := {"pi": Vector2(-3 - paso, 0), "pd": Vector2(3 + paso, 0),
		"mi": Vector2(-8 + paso * 0.8, -25), "md": Vector2(8 - paso * 0.8, -25),
		"grosor": 5.0, "sin_brillo": true}
	if ultra:
		pose = _pose_ultra(fase, caminando)
	if oficio == "soldado" or oficio == "minero" or oficio == "lenador" or oficio == "campesino":
		pose["md"] = Vector2(9, -30) + (pose.get("cue", Vector2(0, -43)) - Vector2(0, -43))   # mano que sostiene la herramienta
	cuerpo(NEGRO, pose)
	if ultra:   # en ultra la ropa acompaña el balanceo del cuerpo
		o += (pose["cue"] - Vector2(0, -43)) * s * Vector2(espejo, 1)
	var cab := Vector2(0, -52)
	var tunica := [Vector2(-4.5, -41), Vector2(4.5, -41), Vector2(6.5, -19), Vector2(-6.5, -19)]
	match oficio:
		"campesino":
			poli(tunica, tela, 1.0, tela.darkened(0.5))
			L(Vector2(-6, -24), Vector2(6, -24), tela2, 2)                 # cinturón de soga
			L(Vector2(9, -44), Vector2(9, -12), MADERA, 2.2)              # azada
			poli([Vector2(9, -12), Vector2(15, -10), Vector2(14, -7), Vector2(9, -9)], ACERO_OSC, 0.8)
			elipse(cab + Vector2(0, -6), Vector2(14, 3.2), PAJA, 0.9)      # sombrero de paja
			poli([cab + Vector2(-6, -6), cab + Vector2(-4, -13), cab + Vector2(4, -13), cab + Vector2(6, -6)], PAJA, 0.9)
		"minero":
			poli(tunica, tela.darkened(0.2), 1.0, Color(0, 0, 0, 0.6))
			L(Vector2(9, -44), Vector2(9, -16), MADERA, 2.2)              # pico
			arco(Vector2(9, -38), 9, PI * 1.15, PI * 1.85, ACERO, 2.6)
			poli([cab + Vector2(-8.5, -1), cab + Vector2(-7, -8), cab + Vector2(0, -10.5), cab + Vector2(7, -8), cab + Vector2(8.5, -1)], Color("e5c03a"), 1.0)
			C(cab + Vector2(0, -6), 2.4, Color("fff4b0"))                  # lámpara del casco
		"soldado":
			poli(tunica, tela, 1.0, tela.darkened(0.5))
			L(Vector2(-6.5, -27), Vector2(6.5, -27), Color("3b2a1e"), 2)
			L(Vector2(9, -62), Vector2(9, -4), MADERA, 2.0)               # lanza
			poli([Vector2(9, -70), Vector2(11.5, -61), Vector2(6.5, -61)], ACERO, 0.8)
			elipse(Vector2(-9, -28), Vector2(5, 7), tela.darkened(0.2), 1.0)   # escudo
			C(Vector2(-9, -28), 1.6, ORO)
			poli([cab + Vector2(-8.6, 1), cab + Vector2(-8, -6), cab + Vector2(0, -10), cab + Vector2(8, -6), cab + Vector2(8.6, 1)], ACERO, 1.0)
			L(cab + Vector2(0, -10), cab + Vector2(0, -14), tela, 2.4)    # penacho
		"lenador":
			poli(tunica, tela, 1.0, tela.darkened(0.5))
			L(Vector2(-5, -33), Vector2(5, -33), tela.darkened(0.35), 1.4)  # cuadros
			L(Vector2(-6, -26), Vector2(6, -26), tela.darkened(0.35), 1.4)
			L(Vector2(9, -46), Vector2(9, -16), MADERA, 2.2)              # hacha
			poli([Vector2(9, -46), Vector2(16, -48), Vector2(16, -39), Vector2(9, -41)], ACERO, 0.8)
			poli([cab + Vector2(-8, -2), cab + Vector2(-6, -9), cab + Vector2(6, -9), cab + Vector2(8, -2)], tela.darkened(0.25), 0.9)
		"mercader":
			poli([Vector2(-4.5, -41), Vector2(4.5, -41), Vector2(8, -10), Vector2(-8, -10)], tela, 1.0, tela.darkened(0.5))
			L(Vector2(0, -41), Vector2(0, -10), ORO, 1.2)
			elipse(Vector2(-9, -32), Vector2(5, 7), tela2, 1.0)            # bolso
			L(Vector2(-4, -41), Vector2(-9, -38), tela2.darkened(0.3), 1.2)
			elipse(cab + Vector2(0, -6), Vector2(10, 2.4), tela.darkened(0.3), 0.8)
			poli([cab + Vector2(-5, -6), cab + Vector2(-4, -17), cab + Vector2(4, -17), cab + Vector2(5, -6)], tela.darkened(0.3), 0.8)
		"dama":
			poli([Vector2(-4, -41), Vector2(4, -41), Vector2(5, -30), Vector2(12, -3), Vector2(-12, -3), Vector2(-5, -30)], tela, 1.0, tela.darkened(0.5))
			L(Vector2(-5, -30), Vector2(5, -30), tela2, 2)
			C(cab + Vector2(-6, -4), 4.5, tela2.darkened(0.4))             # rodete de pelo
			C(cab + Vector2(-2, -6), 3, tela2.darkened(0.4))
		"monje":
			poli([Vector2(-5, -42), Vector2(5, -42), Vector2(9, -2), Vector2(-9, -2)], tela, 1.0, tela.darkened(0.5))
			L(Vector2(-6, -24), Vector2(6, -24), Color("e8dcb8"), 1.6)
			arco(cab, 9.5, PI * 0.95, PI * 2.05, tela, 4)                  # capucha
		"nino":
			poli([Vector2(-4, -41), Vector2(4, -41), Vector2(5, -27), Vector2(-5, -27)], tela, 1.0, tela.darkened(0.5))
			C(cab + Vector2(0, -7), 3.5, tela2)                            # gorrito
		_:
			pass
	# bufanda de su nación (los palitos sin reino la llevan gris)
	if oficio != "monje" and oficio != "dama":
		L(Vector2(-6, -43), Vector2(6, -43), color_nacion, 3.4)
		L(Vector2(-5, -43), Vector2(-10, -38 + sin(fase * 2) * 1.5), color_nacion, 2.6)


# Calidad ultra: el cuerpo sube y baja con cada paso, se inclina hacia adelante, las rodillas y
# los codos se doblan de verdad y el pie de atrás se levanta. Quieto, respira.
static func _pose_ultra(fase: float, caminando: bool) -> Dictionary:
	if not caminando:
		var resp := sin(fase * 0.25) * 0.6
		return {"cab": Vector2(0, -52 + resp), "cue": Vector2(0, -43 + resp), "hom": Vector2(0, -40 + resp),
			"cad": Vector2(0, -22), "pi": Vector2(-3.5, 0), "pd": Vector2(3.5, 0),
			"mi": Vector2(-7, -24 + resp), "md": Vector2(7, -24 + resp), "grosor": 5.0, "sin_brillo": true,
			"rod_i": Vector2(-3, -11), "rod_d": Vector2(3, -11)}
	var sf := sin(fase)
	var cf := cos(fase)
	var bote := -absf(cf) * 1.8                     # más alto cuando las piernas se cruzan
	var inclina := 1.6
	var cad := Vector2(0, -22 + bote)
	var pi := Vector2(-sf * 7.0, -maxf(0.0, -cf) * 3.5 * (1.0 if sf < 0 else 0.4))
	var pd := Vector2(sf * 7.0, -maxf(0.0, cf) * 3.5 * (1.0 if sf > 0 else 0.4))
	var rod_i := cad.lerp(pi, 0.5) + Vector2(2.5 + maxf(0.0, -sf) * 2.0, 0)
	var rod_d := cad.lerp(pd, 0.5) + Vector2(2.5 + maxf(0.0, sf) * 2.0, 0)
	var hom := Vector2(inclina, -40 + bote)
	return {"cab": Vector2(inclina * 1.4, -52 + bote), "cue": Vector2(inclina, -43 + bote), "hom": hom, "cad": cad,
		"pi": pi, "pd": pd, "rod_i": rod_i, "rod_d": rod_d,
		"mi": hom + Vector2(sf * 7.5, 15) , "md": hom + Vector2(-sf * 7.5, 15),
		"codo_i": hom + Vector2(sf * 3.5 - 1.0, 8), "codo_d": hom + Vector2(-sf * 3.5 - 1.0, 8),
		"grosor": 5.0, "sin_brillo": true}


# --------------------------------------------------------------- primitivas
static func P(v: Vector2) -> Vector2:
	return o + Vector2(v.x * espejo, v.y) * s


static func L(a: Vector2, b: Vector2, color: Color, w: float = 3.0) -> void:
	ci.draw_line(P(a), P(b), color, maxf(1.0, w * s), true)
	if w * s > 2.5:
		ci.draw_circle(P(a), w * s / 2.0, color, true, -1, true)
		ci.draw_circle(P(b), w * s / 2.0, color, true, -1, true)


static func C(c: Vector2, r: float, color: Color) -> void:
	ci.draw_circle(P(c), r * s, color, true, -1, true)


static func aro(c: Vector2, r: float, color: Color, w: float = 1.5) -> void:
	ci.draw_arc(P(c), r * s, 0, TAU, maxi(12, int(r * s)), color, maxf(1.0, w * s), true)


static func arco(c: Vector2, r: float, a0: float, a1: float, color: Color, w: float = 2.0) -> void:
	if espejo < 0:
		var b0 := PI - a1
		a1 = PI - a0
		a0 = b0
	ci.draw_arc(P(c), r * s, a0, a1, 24, color, maxf(1.0, w * s), true)


static func poli(pts: Array, color: Color, borde: float = 1.2, color_borde: Color = CONTORNO) -> void:
	var v := PackedVector2Array()
	for p in pts:
		v.append(P(p))
	if Geometry2D.triangulate_polygon(v).is_empty():
		return
	ci.draw_colored_polygon(v, color)
	if borde > 0:
		v.append(v[0])
		ci.draw_polyline(v, color_borde, maxf(1.0, borde * s), true)


static func elipse(c: Vector2, r: Vector2, color: Color, borde: float = 1.2) -> void:
	var pts := []
	for i in 28:
		var a := TAU * i / 28.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	poli(pts, color, borde)


static func elipse_linea(c: Vector2, r: Vector2, color: Color, w: float = 1.5) -> void:
	var v := PackedVector2Array()
	for i in 33:
		var a := TAU * i / 32.0
		v.append(P(c + Vector2(cos(a) * r.x, sin(a) * r.y)))
	ci.draw_polyline(v, color, maxf(1.0, w * s), true)


static func brillo(c: Vector2, r: float, color: Color, fuerza: float = 0.6) -> void:
	Util.brillo(ci, P(c), r * s, color, fuerza * (0.85 + 0.15 * sin(t * 2.5)))


static func sombra_piso(ancho: float = 16.0) -> void:
	ci.draw_set_transform(P(Vector2(0, 1)), 0, Vector2(1, 0.22))
	ci.draw_circle(Vector2.ZERO, ancho * s, Color(0, 0, 0, 0.18), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)


# Cristal rosa (diamante alargado).
static func cristal(c: Vector2, tam: float, ang: float, color: Color = Color("f06aae")) -> void:
	var pts := [Vector2(0, -1.2), Vector2(0.55, -0.35), Vector2(0.4, 0.9), Vector2(-0.4, 0.9), Vector2(-0.55, -0.35)]
	var rot := []
	for p in pts:
		rot.append(c + (p * tam).rotated(ang))
	poli(rot, color, 1.0, color.darkened(0.45))
	L(c + Vector2(0, -1.2 * tam).rotated(ang), c + Vector2(0.1 * tam, 0.9 * tam).rotated(ang), color.lightened(0.45), 0.8)


static func engranaje(c: Vector2, r: float, color: Color, giro: float) -> void:
	var pts := []
	for i in 16:
		var a := TAU * i / 16.0 + giro
		var rr := r if i % 2 == 0 else r * 0.72
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	poli(pts, color, 1.0, color.darkened(0.5))
	C(c, r * 0.3, color.darkened(0.4))


# ------------------------------------------------------------- el cuerpo
# Palito base. pose puede cambiar: cab, cue, cad, hom, mi, md, pi, pd, grosor, r.
static func cuerpo(color: Color, pose: Dictionary = {}) -> void:
	var cab: Vector2 = pose.get("cab", Vector2(0, -52))
	var cue: Vector2 = pose.get("cue", Vector2(0, -43))
	var cad: Vector2 = pose.get("cad", Vector2(0, -22))
	var hom: Vector2 = pose.get("hom", Vector2(0, -40))
	var mi: Vector2 = pose.get("mi", Vector2(-11, -25))
	var md: Vector2 = pose.get("md", Vector2(11, -25))
	var pi: Vector2 = pose.get("pi", Vector2(-9, 0))
	var pd: Vector2 = pose.get("pd", Vector2(9, 0))
	var g: float = pose.get("grosor", 4.2)
	var r: float = pose.get("r", 8.0)
	if not pose.get("sin_sombra", false):
		sombra_piso(14)
	# rodillas y codos apenas doblados para que no sea tan rígido
	var rodilla_i: Vector2 = pose.get("rod_i", cad.lerp(pi, 0.5) + Vector2(-1.5, 0))
	var rodilla_d: Vector2 = pose.get("rod_d", cad.lerp(pd, 0.5) + Vector2(1.5, 0))
	L(cad, rodilla_i, color, g)
	L(rodilla_i, pi, color, g)
	L(cad, rodilla_d, color, g)
	L(rodilla_d, pd, color, g)
	L(cue, cad, color, g)
	var codo_i: Vector2 = pose.get("codo_i", hom.lerp(mi, 0.5) + Vector2(-1.5, 1))
	var codo_d: Vector2 = pose.get("codo_d", hom.lerp(md, 0.5) + Vector2(1.5, 1))
	L(hom, codo_i, color, g * 0.9)
	L(codo_i, mi, color, g * 0.9)
	L(hom, codo_d, color, g * 0.9)
	L(codo_d, md, color, g * 0.9)
	C(cab, r, color)
	if not pose.get("sin_brillo", false):
		C(cab + Vector2(-r * 0.35, -r * 0.4), r * 0.28, Color(1, 1, 1, 0.28))
		if not pose.get("sin_ojo", false):
			C(cab + Vector2(r * 0.42, -r * 0.08), r * 0.16, Color(1, 1, 1, 0.9))


static func palito_en(base: Vector2, escala: float, color: Color, pose: Dictionary = {}) -> void:
	var o0 := o
	var s0 := s
	o = P(base)
	s = s * escala
	cuerpo(color, pose)
	o = o0
	s = s0


static func capa(color: Color, largo: float = 1.0) -> void:
	var ondea := sin(t * 3.0) * 2.0
	poli([Vector2(-3, -41), Vector2(3, -41), Vector2(-2, -24 * largo),
		Vector2(-8 + ondea, -6 + 4 * (1 - largo)), Vector2(-17 + ondea, -8 + 4 * (1 - largo)), Vector2(-9, -30)],
		color, 1.2, color.darkened(0.45))
	L(Vector2(-3, -40), Vector2(-12 + ondea, -10), color.darkened(0.25), 1.2)


static func espada(mano: Vector2, punta: Vector2, hoja: Color = ACERO, w: float = 2.6) -> void:
	var dir := (punta - mano).normalized()
	var perp := Vector2(-dir.y, dir.x)
	L(mano - dir * 4, mano, MADERA_OSC, 2.4)
	L(mano + perp * 4.5, mano - perp * 4.5, ORO.darkened(0.2), 2.0)
	poli([mano + perp * w * 0.6, punta, mano - perp * w * 0.6], hoja, 0.9, hoja.darkened(0.5))
	L(mano + dir * 2, punta - dir * 3, hoja.lightened(0.5), 0.7)


static func sombrero_paja() -> void:
	elipse(Vector2(0, -58), Vector2(14, 3.2), PAJA)
	poli([Vector2(-7, -59), Vector2(-6, -67), Vector2(6, -67), Vector2(7, -59)], PAJA.darkened(0.05))
	L(Vector2(-6.5, -61.5), Vector2(6.5, -61.5), Color("c8352c"), 2.2)


static func capucha(color: Color) -> void:
	poli([Vector2(-10, -50), Vector2(-9, -59), Vector2(-2, -63), Vector2(6, -62), Vector2(10, -55),
		Vector2(10, -48), Vector2(5, -45), Vector2(-6, -44), Vector2(-15, -45)], color, 1.2)
	C(Vector2(1.5, -51), 6.5, NEGRO)
	C(Vector2(3.5, -52), 1.2, Color(1, 1, 1, 0.9))


static func tunica(color: Color, largo: float = -6.0) -> void:
	poli([Vector2(-4, -41), Vector2(4, -41), Vector2(7, -24), Vector2(10, largo), Vector2(-10, largo), Vector2(-7, -24)],
		color, 1.2)
	L(Vector2(0, -40), Vector2(0, largo + 2), color.darkened(0.25), 1.0)


static func arco_y_flecha(color_flecha: Color, tensa: bool, brilla: bool) -> void:
	var c := Vector2(9, -33)
	arco(c, 14, -1.15, 1.15, MADERA, 2.6)
	var arriba := c + Vector2(cos(-1.15), sin(-1.15)) * 14
	var abajo := c + Vector2(cos(1.15), sin(1.15)) * 14
	var cuerda := Vector2(2, -33) if tensa else c + Vector2(cos(0) * 3, 0)
	L(arriba, cuerda, Color(0.9, 0.9, 0.9, 0.85), 0.8)
	L(cuerda, abajo, Color(0.9, 0.9, 0.9, 0.85), 0.8)
	if tensa:
		L(Vector2(2, -33), Vector2(30, -33), color_flecha.darkened(0.2), 1.6)
		poli([Vector2(30, -36), Vector2(36, -33), Vector2(30, -30)], color_flecha, 0.8)
		if brilla:
			brillo(Vector2(32, -33), 14, color_flecha, 0.9)


static func carcaj() -> void:
	poli([Vector2(-9, -46), Vector2(-4, -47), Vector2(-7, -27), Vector2(-12, -28)], MADERA, 1.0)
	for i in 3:
		L(Vector2(-8 + i * 1.6, -47), Vector2(-8.5 + i * 1.6, -51), Color("c8352c"), 1.4)


# -------------------------------------------------------- árbol de mejoras
static func _granjero(nv: int) -> void:
	if nv == 1:
		cuerpo(NEGRO)
		sombrero_paja()
		L(Vector2(11, -25), Vector2(13, -33), MADERA, 2.2)
		arco(Vector2(17, -35), 5.5, PI, TAU, ACERO, 1.8)
	else:
		cuerpo(NEGRO, {"md": Vector2(12, -30)})
		sombrero_paja()
		L(Vector2(14, -2), Vector2(10, -66), MADERA, 2.4)
		L(Vector2(6, -66), Vector2(14, -66), ACERO_OSC, 1.8)
		for x in [6.0, 10.0, 14.0]:
			L(Vector2(x, -66), Vector2(x, -74), ACERO, 1.4)
		for i in 4:   # manojo de trigo
			var x := -14.0 + i * 1.8
			L(Vector2(-11, -24), Vector2(x, -38), Color("c9a03a"), 1.2)
			elipse(Vector2(x, -40), Vector2(1.3, 2.6), PAJA, 0.6)


static func _minero(nv: int) -> void:
	cuerpo(NEGRO, {"md": Vector2(12, -34)})
	if nv == 1:
		L(Vector2(-8, -55), Vector2(8, -55), Color("c8352c"), 2.6)
		L(Vector2(-8, -55), Vector2(-14, -52), Color("c8352c"), 1.6)
	else:
		poli([Vector2(-9, -54), Vector2(-8, -59), Vector2(-3, -62), Vector2(3, -62), Vector2(8, -59), Vector2(9, -54)],
			Color("f0c331"), 1.2)
		L(Vector2(-11, -54), Vector2(11, -54), Color("c99a22"), 2.0)
		brillo(Vector2(5, -59), 14, Color("fff2a0"), 0.9)
		C(Vector2(5, -59), 2.2, Color("fffbe0"))
		C(Vector2(-12, -20), 5.5, Color("7a5531"))
		C(Vector2(-13.5, -21), 1.3, Color("4fa3ff"))
		C(Vector2(-10.5, -19), 1.1, Color("4fa3ff"))
	L(Vector2(12, -34), Vector2(18, -54), MADERA, 2.4)
	poli([Vector2(9, -55), Vector2(18, -57), Vector2(28, -50), Vector2(18, -54.5)], ACERO, 1.0)


static func _guerrero() -> void:
	cuerpo(NEGRO, {"md": Vector2(12, -28)})
	espada(Vector2(12, -28), Vector2(19, -50))
	C(Vector2(-11, -26), 7.0, Color("7a4b26"))
	aro(Vector2(-11, -26), 7.0, MADERA_OSC, 1.4)
	C(Vector2(-11, -26), 2.2, ACERO_OSC)


static func _espadachin(nv: int) -> void:
	capa(Color("d63a32"))
	cuerpo(NEGRO, {"md": Vector2(13, -31)})
	if nv == 2:
		L(Vector2(-8, -55), Vector2(8, -55), Color("d63a32"), 2.6)
		L(Vector2(-8, -55), Vector2(-15, -51 + sin(t * 4)), Color("d63a32"), 1.6)
		brillo(Vector2(22, -50), 14, Color("bfe0ff"), 0.6)
		espada(Vector2(13, -31), Vector2(26, -60), ACERO, 3.2)
	else:
		espada(Vector2(13, -31), Vector2(22, -54))


static func _caballero() -> void:
	capa(Color("d63a32"))
	cuerpo(NEGRO, {"md": Vector2(13, -36)})
	poli([Vector2(-5, -41), Vector2(5, -41), Vector2(4, -28), Vector2(-4, -28)], ACERO, 1.0)
	C(Vector2(0, -52), 9.0, ACERO_OSC)
	C(Vector2(-3, -55), 3, Color(1, 1, 1, 0.25))
	poli([Vector2(-2, -54), Vector2(9, -54), Vector2(9, -50), Vector2(-2, -50)], NEGRO, 0)
	C(Vector2(6, -52), 1.3, Color("ffd34a"))
	poli([Vector2(-2, -61), Vector2(-14, -66), Vector2(-9, -60), Vector2(-4, -59)], Color("d63a32"), 1.0)
	brillo(Vector2(24, -60), 18, Color("ff7a2a"), 0.9)
	espada(Vector2(13, -36), Vector2(30, -70), Color("e0403a"), 3.4)


static func _arquero(nv: int) -> void:
	carcaj()
	cuerpo(NEGRO, {"md": Vector2(9, -33), "mi": Vector2(2, -33)})
	if nv >= 2:
		capucha(Color("2d5a2e") if nv == 2 else Color("23472a"))
		poli([Vector2(-6, -42), Vector2(-16, -20), Vector2(-9, -22)], Color("2d5a2e"), 1.0)
	if nv == 3:
		C(Vector2(4, -52), 1.6, Color("5cff7a"))
	arco_y_flecha(Color("5cff7a") if nv == 3 else ACERO_OSC, nv >= 2, nv == 3)


static func _mago(nv: int) -> void:
	var morado := Color("4b3389")
	if nv >= 2:
		tunica(morado)
	cuerpo(NEGRO, {"md": Vector2(12, -30)})
	if nv == 1:
		L(Vector2(-4, -24), Vector2(4, -24), Color("7a5ad6"), 2.4)
	elif nv == 2:
		capucha(morado)
	else:
		poli([Vector2(-11, -58), Vector2(11, -58), Vector2(4, -72), Vector2(-4, -86), Vector2(-2, -70)], morado, 1.2)
		elipse(Vector2(0, -58), Vector2(14, 2.8), morado.darkened(0.2))
		L(Vector2(-8, -61), Vector2(8, -61), ORO, 1.8)
	L(Vector2(13, -2), Vector2(11, -62), MADERA, 2.4)
	brillo(Vector2(11, -65), 14 if nv < 3 else 20, Color("b56bff"), 1.0)
	C(Vector2(11, -65), 3.6 if nv < 3 else 4.6, Color("b56bff"))
	C(Vector2(10, -66.5), 1.3, Color(1, 1, 1, 0.8))


# ------------------------------------------------------------------ héroes
static func _cian(piedra: String) -> void:
	var col_piedra: Color = Datos.PIEDRAS.get(piedra, Datos.PIEDRAS["ataque"])["color"]
	brillo(Vector2(0, -40), 50, Color("12a6b8"), 0.6)
	sombra_piso(26)
	for i in 4:   # humo de la chimenea
		var k := fposmod(t * 0.5 + i * 0.25, 1.0)
		C(Vector2(15 + k * 6, -84 - k * 28), 3 + k * 5, Color(0.85, 0.85, 0.85, 0.55 * (1 - k)))
	poli([Vector2(12, -66), Vector2(18, -66), Vector2(18, -86), Vector2(12, -86)], Color("4a4d55"), 1.0)
	# piernas de viga y ruedas de carreta
	L(Vector2(-10, -22), Vector2(-14, -9), MADERA_OSC, 4)
	L(Vector2(10, -22), Vector2(14, -9), MADERA_OSC, 4)
	for x in [-14.0, 14.0]:
		C(Vector2(x, -8), 8.5, Color("6b4423"))
		C(Vector2(x, -8), 6.2, Color("c79a64"))
		for k in 4:
			var a := TAU * k / 8.0 + t
			L(Vector2(x, -8) + Vector2(cos(a), sin(a)) * 6, Vector2(x, -8) - Vector2(cos(a), sin(a)) * 6, MADERA_OSC, 1.2)
		C(Vector2(x, -8), 1.8, ACERO_OSC)
	# brazos
	L(Vector2(-20, -55), Vector2(-31, -40), MADERA, 3.4)
	L(Vector2(-31, -40), Vector2(-31, -30), MADERA, 3.4)
	poli([Vector2(-37, -32), Vector2(-25, -32), Vector2(-25, -20), Vector2(-37, -20)], Color("8d8a85"), 1.2)
	L(Vector2(20, -55), Vector2(31, -42), MADERA, 3.4)
	for k in 3:
		L(Vector2(31, -42), Vector2(29 + k * 3, -32), ACERO_OSC, 1.6)
	# cuerpo de tablones con esquineras de hierro
	poli([Vector2(-20, -62), Vector2(20, -62), Vector2(20, -22), Vector2(-20, -22)], Color("8a5a32"), 1.6)
	for y in [-52.0, -42.0, -32.0]:
		L(Vector2(-19, y), Vector2(19, y), MADERA_OSC, 0.9)
	for e in [Vector2(-20, -62), Vector2(15, -62), Vector2(-20, -27), Vector2(15, -27)]:
		poli([e, e + Vector2(5, 0), e + Vector2(5, 5), e + Vector2(0, 5)], ACERO_OSC, 0.6)
	engranaje(Vector2(-20, -42), 5, ORO, t)
	engranaje(Vector2(20, -46), 4, ORO, -t)
	# piedra de poder
	C(Vector2(0, -42), 9, Color("8f8c88"))
	aro(Vector2(0, -42), 9, ORO, 1.6)
	brillo(Vector2(0, -42), 16, col_piedra, 0.9)
	C(Vector2(0, -42), 5.5, col_piedra)
	C(Vector2(-1.8, -44), 1.6, Color(1, 1, 1, 0.7))
	var luces := [Color("d63a3a"), Color("d98a2b"), Color("3aa54a"), Color("3a6fd6")]
	for i in 4:
		C(Vector2(-7.5 + i * 5, -27), 1.8, luces[i])
	# cabina con Cian manejando y su banderín
	poli([Vector2(-14, -68), Vector2(14, -68), Vector2(14, -62), Vector2(-14, -62)], MADERA_OSC, 1.0)
	palito_en(Vector2(0, -68), 0.38, Color("12a6b8"), {"md": Vector2(10, -30), "sin_sombra": true})
	L(Vector2(-12, -68), Vector2(-12, -92), MADERA_OSC, 1.4)
	poli([Vector2(-12, -92), Vector2(-1 + sin(t * 4), -88), Vector2(-12, -84)], Color("12a6b8"), 0.8)


static func _celeste() -> void:
	var col := Color("5ab4f0")
	brillo(Vector2(0, -34), 44, col, 0.6)
	poli([Vector2(-11, -44), Vector2(-4, -44), Vector2(-4, -22), Vector2(-11, -22)], MADERA, 1.0)
	cuerpo(col, {"md": Vector2(12, -54)})
	poli([Vector2(-4, -38), Vector2(4, -38), Vector2(6, -16), Vector2(-6, -16)], Color("7a4e2a"), 1.0)
	L(Vector2(-2, -32), Vector2(2, -32), ORO, 1.2)
	for x in [-3.2, 3.8]:
		C(Vector2(x, -54), 3.2, ORO)
		C(Vector2(x, -54), 2.0, Color("fff3c2"))
	elipse_linea(Vector2(0, -67), Vector2(8, 2), ORO, 1.4)
	L(Vector2(12, -54), Vector2(15, -70), MADERA, 2.0)
	poli([Vector2(10, -70), Vector2(21, -73), Vector2(22, -67), Vector2(11, -65)], ACERO, 1.0)
	brillo(Vector2(21, -71), 8, Color("bfe9ff"), 0.9)
	engranaje(Vector2(-18, -66), 5.5, ORO, t)
	engranaje(Vector2(-25, -55), 3.6, ORO, -t * 1.4)


static func _naranja() -> void:
	var col := Color("ef8a1f")
	brillo(Vector2(0, -36), 52, col, 0.75)
	for i in 14:
		var a := TAU * i / 14.0 + t * 0.15
		var r0 := 34.0 + 3 * sin(t * 3 + i)
		L(Vector2(0, -36) + Vector2(cos(a), sin(a)) * r0, Vector2(0, -36) + Vector2(cos(a), sin(a)) * (r0 + 9),
			Color(1, 0.6, 0.15, 0.55), 1.4)
	var ondea := sin(t * 3) * 2
	poli([Vector2(-3, -42), Vector2(4, -42), Vector2(-3, -20), Vector2(-10 + ondea, -2), Vector2(-22 + ondea, -6), Vector2(-11, -30)],
		Color("e0441f"), 1.2, Color("8a1d10"))
	poli([Vector2(-2, -38), Vector2(-7, -22), Vector2(-16 + ondea, -8), Vector2(-9, -26)], Color("ffb22e"), 0)
	cuerpo(col, {"md": Vector2(13, -55)})
	poli([Vector2(-4, -40), Vector2(4, -40), Vector2(3.5, -30), Vector2(-3.5, -30)], ACERO, 1.0)
	C(Vector2(-5, -41), 3.2, ACERO)
	C(Vector2(5, -41), 3.2, ACERO)
	L(Vector2(-7.5, -8), Vector2(-8.5, -3), ACERO_OSC, 3)
	L(Vector2(7.5, -8), Vector2(8.5, -3), ACERO_OSC, 3)
	arco(Vector2(0, -52), 9.2, PI, TAU, ACERO_OSC, 3.2)
	poli([Vector2(-6, -54.5), Vector2(9, -54.5), Vector2(9, -50.5), Vector2(-6, -50.5)], NEGRO, 0)
	C(Vector2(2, -52.5), 1.3, Color("ff3b2a"))
	C(Vector2(6.5, -52.5), 1.3, Color("ff3b2a"))
	brillo(Vector2(26, -76), 22, Color("ff3b2a"), 0.9)
	espada(Vector2(13, -55), Vector2(32, -92), Color("e33a32"), 3.6)


static func _rojo() -> void:
	var col := Color("d92b2b")
	brillo(Vector2(0, -38), 46, col, 0.55)
	for i in 6:
		var k := fposmod(t * 0.4 + i / 6.0, 1.0)
		C(Vector2(-22 + i * 9, -10 - k * 60), 1.4, Color(1, 0.4, 0.2, 1 - k))
	cuerpo(col, {"md": Vector2(12, -54), "mi": Vector2(-10, -28)})
	poli([Vector2(-6, -42), Vector2(6, -42), Vector2(8, -20), Vector2(-8, -20)], Color("f6f4ef"), 1.2)
	L(Vector2(-6, -42), Vector2(-11, -32), Color("f6f4ef"), 4.5)
	L(Vector2(6, -42), Vector2(10, -48), Color("f6f4ef"), 4.5)
	L(Vector2(-2, -42), Vector2(0, -34), col, 1.6)
	L(Vector2(2, -42), Vector2(0, -34), col, 1.6)
	L(Vector2(-8, -22), Vector2(8, -22), Color("c41f1f"), 3)
	L(Vector2(3, -22), Vector2(6, -13), Color("c41f1f"), 1.6)
	L(Vector2(-11, -26), Vector2(-14, -5), Color("2a1a14"), 1.8)   # vaina
	# katana curva
	var pts := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		pts.append(P(Vector2(12 + k * 13, -56 - k * 34) + Vector2(sin(k * PI) * 3, 0)))
	ci.draw_polyline(pts, ACERO, 2.6 * s, true)
	ci.draw_polyline(pts, Color(1, 1, 1, 0.55), 0.8 * s, true)
	L(Vector2(9, -50), Vector2(12, -56), Color("b01a1a"), 2.6)
	elipse(Vector2(12, -56), Vector2(3, 1.4), ORO, 0.6)


static func _verde() -> void:
	var col := Color("37a646")
	brillo(Vector2(0, -36), 46, col, 0.6)
	for i in 5:
		var a := TAU * i / 5.0 + t * 0.6
		var c := Vector2(0, -36) + Vector2(cos(a) * 30, sin(a) * 22)
		poli([c + Vector2(-2.5, 0), c + Vector2(0, -2), c + Vector2(2.5, 0), c + Vector2(0, 2)], Color("3fbf55"), 0.6)
	carcaj()
	cuerpo(col, {"md": Vector2(9, -33), "mi": Vector2(2, -33)})
	poli([Vector2(-6, -41), Vector2(5, -41), Vector2(7, -20), Vector2(-7, -20)], Color("8a5a32"), 1.0)
	L(Vector2(-7, -24), Vector2(7, -24), ORO, 1.2)
	L(Vector2(-8, -7), Vector2(-8.5, -1), Color("5a3820"), 3.2)
	L(Vector2(8, -7), Vector2(8.5, -1), Color("5a3820"), 3.2)
	poli([Vector2(-10, -50), Vector2(-9, -59), Vector2(-2, -63), Vector2(6, -62), Vector2(10, -55),
		Vector2(10, -48), Vector2(5, -45), Vector2(-6, -44), Vector2(-20, -40)], Color("1f4a26"), 1.2)
	C(Vector2(1.5, -51), 6.5, col)
	C(Vector2(3.5, -52), 1.2, Color(1, 1, 1, 0.9))
	arco_y_flecha(Color("5cff7a"), true, true)


static func _amarillo() -> void:
	var col := Color("f2c21c")
	brillo(Vector2(0, -36), 46, col, 0.55)
	cuerpo(col, {"md": Vector2(23, -40), "mi": Vector2(-6, -30), "pi": Vector2(-12, 0), "pd": Vector2(10, 0)})
	L(Vector2(-8, -56), Vector2(8, -56), Color("d6302a"), 2.8)
	var ondea := sin(t * 5) * 2
	L(Vector2(-8, -56), Vector2(-17, -55 + ondea), Color("d6302a"), 1.8)
	L(Vector2(-8, -56), Vector2(-16, -51 - ondea), Color("d6302a"), 1.6)
	for m in [Vector2(23, -40), Vector2(-6, -30)]:
		C(m, 3.4, Color("f4f1ea"))
		L(m + Vector2(-2, -2), m + Vector2(2, 2), Color("bdb7a8"), 0.8)
	# onda de impacto del puñetazo
	brillo(Vector2(30, -40), 14, Color("fff4a0"), 1.0)
	for i in 10:
		var a := TAU * i / 10.0 + t
		var r0 := 5.0 + 1.5 * sin(t * 8 + i)
		L(Vector2(30, -40) + Vector2(cos(a), sin(a)) * r0, Vector2(30, -40) + Vector2(cos(a), sin(a)) * (r0 + 6),
			Color("ffd21f"), 1.4)


static func _oshi() -> void:
	var col := Color("23743f")
	brillo(Vector2(0, -36), 46, Color("6dff9a"), 0.55)
	for i in 6:
		var k := fposmod(t * 0.3 + i / 6.0, 1.0)
		C(Vector2(-25 + i * 10, -8 - k * 60), 1.6, Color(0.6, 1, 0.7, 1 - k))
	L(Vector2(-13, -2), Vector2(-14, -64), MADERA, 2.2)
	poli([Vector2(-14, -64), Vector2(-20, -70), Vector2(-15, -68)], Color("49c25c"), 0.8)
	poli([Vector2(-14, -64), Vector2(-8, -71), Vector2(-12, -66)], Color("49c25c"), 0.8)
	cuerpo(col, {"md": Vector2(15, -38), "mi": Vector2(-13, -30)})
	poli([Vector2(-8, -44), Vector2(8, -44), Vector2(5, -34), Vector2(0, -38), Vector2(-5, -33)], Color("3f8f3a"), 1.0)
	var flores := [Color("ff8fb8"), Color("fff27a"), Color("ffffff"), Color("ff8fb8"), Color("b9a4ff")]
	for i in 5:
		var a := PI + PI * (i + 0.5) / 5.0
		C(Vector2(0, -52) + Vector2(cos(a), sin(a)) * 8.5, 1.8, flores[i])
	brillo(Vector2(17, -40), 12, Color("a8ffb8"), 1.0)
	C(Vector2(17, -40), 3, Color("e0ffe6"))


static func _maestro() -> void:
	var col := Color("23743f")
	brillo(Vector2(0, -36), 44, col, 0.4)
	for i in 4:
		var a := TAU * i / 4.0 + t * 0.4
		var c := Vector2(0, -36) + Vector2(cos(a) * 30, sin(a) * 24)
		elipse(c, Vector2(2.2, 1.3), Color("f2a7c3"), 0.5)
	L(Vector2(14, 0), Vector2(14, -76), MADERA, 2.4)
	poli([Vector2(-6, -42), Vector2(6, -42), Vector2(11, -24), Vector2(14, -3), Vector2(-16, -3), Vector2(-10, -24)],
		Color("f4f2ee"), 1.2, Color("8f8a80"))
	L(Vector2(14, -3), Vector2(-16, -3), ORO, 1.4)
	cuerpo(col, {"md": Vector2(14, -34), "pi": Vector2(-5, 0), "pd": Vector2(5, 0)})
	L(Vector2(-8, -26), Vector2(9, -26), Color("c8352c"), 3)
	poli([Vector2(-6, -48), Vector2(6, -48), Vector2(3, -36), Vector2(0, -32), Vector2(-3, -36)], Color("f4f2ee"), 0.8)
	poli([Vector2(-18, -56), Vector2(18, -56), Vector2(0, -71)], Color("e3c063"), 1.2)
	for i in 3:
		L(Vector2(0, -71), Vector2(-11 + i * 11, -56), Color("b8963a"), 0.8)


# ---------------------------------------------------------------- villanos
static func _ouster() -> void:
	var col := Color("2f48c9")
	brillo(Vector2(0, -36), 48, Color("6a7cff"), 0.55)
	palito_en(Vector2(-8, 0), 1.75, Color(0.75, 0.78, 0.95, 0.35), {"sin_sombra": true, "sin_brillo": true})
	cuerpo(col)
	poli([Vector2(-6, -41), Vector2(6, -41), Vector2(7, -21), Vector2(3, -24), Vector2(0, -20), Vector2(-3, -24), Vector2(-7, -21)],
		Color("f1f1f4"), 1.0)
	for y in [-37.0, -32.0, -27.0]:
		L(Vector2(-6, y), Vector2(6, y), Color("23242c"), 1.6)
	for m in [Vector2(-11, -25), Vector2(11, -25)]:
		aro(m, 2.6, ACERO_OSC, 1.4)
		L(m + Vector2(0, 2.6), m + Vector2(1.5, 7), ACERO_OSC, 1.0)
	L(Vector2(-6, -55), Vector2(4, -53), NEGRO, 1.4)   # ceño fruncido
	palito_en(Vector2(24, 0), 0.32, col, {"sin_sombra": true})
	L(Vector2(32, -26), Vector2(32, -36), Color("8fa0ff"), 1.4)
	poli([Vector2(29, -35), Vector2(32, -40), Vector2(35, -35)], Color("8fa0ff"), 0)
	L(Vector2(32, -12), Vector2(32, -2), Color("8fa0ff"), 1.4)
	poli([Vector2(29, -3), Vector2(32, 2), Vector2(35, -3)], Color("8fa0ff"), 0)


static func _marron() -> void:
	var col := Color("7a4a26")
	brillo(Vector2(0, -36), 44, Color("c99a5c"), 0.45)
	for i in 4:
		L(Vector2(-40, -48 + i * 12), Vector2(-20 - i * 2, -48 + i * 12), Color(0.5, 0.4, 0.3, 0.45), 1.2)
	var pose := {"cab": Vector2(6, -51), "cue": Vector2(4, -43), "hom": Vector2(4, -40),
		"md": Vector2(18, -36), "mi": Vector2(-8, -32), "pi": Vector2(-14, -4), "pd": Vector2(12, 0)}
	var fantasma := pose.duplicate()
	fantasma["sin_sombra"] = true
	fantasma["sin_brillo"] = true
	palito_en(Vector2(-16, 0), 1.0, Color(0.48, 0.29, 0.15, 0.2), fantasma)
	palito_en(Vector2(-8, 0), 1.0, Color(0.48, 0.29, 0.15, 0.35), fantasma)
	cuerpo(col, pose)
	L(Vector2(4, -42), Vector2(-4, -26), Color("4a2c14"), 1.4)
	poli([Vector2(-8, -28), Vector2(0, -28), Vector2(0, -20), Vector2(-8, -20)], Color("6b4423"), 1.0)
	C(Vector2(3, -23), 1.8, ORO)
	L(Vector2(18, -36), Vector2(27, -40), ORO.darkened(0.1), 2.6)
	elipse(Vector2(6, -59), Vector2(13, 2.6), Color("6b5a3a"))
	poli([Vector2(0, -60), Vector2(1, -67), Vector2(11, -67), Vector2(12, -60)], Color("7d6a45"))
	poli([Vector2(1, -64), Vector2(-7, -70), Vector2(-2, -63)], Color("d6302a"), 0.6)
	poli([Vector2(-26, -66), Vector2(-16, -68), Vector2(-15, -58), Vector2(-25, -56)], Color("f0e4c2"), 0.8)
	for i in 3:
		C(Vector2(-22 + i * 6, 1), 2.5 - i * 0.5, Color(0.7, 0.6, 0.45, 0.5))


static func _muneca(con_invocadas: bool) -> void:
	var flota := sin(t * 2) * 2.0
	if con_invocadas:
		brillo(Vector2(0, -36), 50, Color("a04ad0"), 0.6)
		elipse_linea(Vector2(0, 1), Vector2(30, 5), Color("a04ad0"), 1.6)
		elipse_linea(Vector2(0, 1), Vector2(24, 3.5), Color(0.63, 0.29, 0.82, 0.6), 1.0)
		for i in 8:
			var a := TAU * i / 8.0 + t * 0.5
			C(Vector2(cos(a) * 30, 1 + sin(a) * 5), 1.4, Color("c07cf0"))
		for p in [Vector2(-30, -40), Vector2(30, -46), Vector2(-28, -6), Vector2(28, -10)]:
			var o0 := o
			var s0 := s
			o = P(p + Vector2(0, flota * 0.5))
			s = s * 0.38
			_muneca(false)
			o = o0
			s = s0
	var base := Vector2(0, -6 + flota)
	L(base + Vector2(-5, -10), base + Vector2(-6, 0), PIEL_TRAPO, 3.4)
	L(base + Vector2(5, -10), base + Vector2(6, 0), PIEL_TRAPO, 3.4)
	C(base + Vector2(-6, 1), 2.8, Color("4a2a30"))
	C(base + Vector2(6, 1), 2.8, Color("4a2a30"))
	L(base + Vector2(-9, -30), base + Vector2(-15, -16), PIEL_TRAPO, 3.2)
	L(base + Vector2(9, -30), base + Vector2(15, -16), PIEL_TRAPO, 3.2)
	poli([base + Vector2(-9, -34), base + Vector2(9, -34), base + Vector2(14, -10), base + Vector2(-14, -10)],
		Color("d0708a"), 1.2)
	poli([base + Vector2(3, -24), base + Vector2(8, -24), base + Vector2(8, -19), base + Vector2(3, -19)], Color("7da3d6"), 0.8)
	var cab := base + Vector2(0, -45)
	C(cab, 12, PIEL_TRAPO)
	aro(cab, 12, Color("b99a70"), 1.0)
	for i in 7:
		var a := PI + PI * (i + 0.5) / 7.0
		L(cab + Vector2(cos(a), sin(a)) * 10, cab + Vector2(cos(a) * 15, sin(a) * 13 + 6), Color("a83a2a"), 1.8)
	C(cab + Vector2(-4.5, -2), 3, NEGRO)
	for d in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		C(cab + Vector2(-4.5, -2) + d * 0.9, 0.45, PIEL_TRAPO)
	L(cab + Vector2(4.5, -2), cab + Vector2(5.5, 3), Color("6a5040"), 0.7)
	C(cab + Vector2(5.5, 4), 2.4, NEGRO)
	L(cab + Vector2(-5, 6), cab + Vector2(5, 6), Color("5a3a30"), 0.9)
	for i in 5:
		var x := -4.0 + i * 2
		L(cab + Vector2(x, 4.5), cab + Vector2(x, 7.5), Color("5a3a30"), 0.7)


static func _cristal() -> void:
	brillo(Vector2(0, -38), 52, Color("ff6ab8"), 0.65)
	for i in 8:
		var a := TAU * i / 8.0 + t * 0.4
		cristal(Vector2(0, -38) + Vector2(cos(a) * 34, sin(a) * 28), 4.5, a + PI / 2)
	var morado := Color("3a2160")
	poli([Vector2(-5, -42), Vector2(5, -42), Vector2(12, -2), Vector2(-14, -2)], Color("b02a7a"), 1.2, Color("5a1040"))
	poli([Vector2(-3, -42), Vector2(3, -42), Vector2(7, -3), Vector2(-8, -3)], Color("22143c"), 0.8)
	L(Vector2(-14, -2), Vector2(12, -2), ORO, 1.4)
	cuerpo(morado, {"md": Vector2(13, -32), "mi": Vector2(-12, -44)})
	poli([Vector2(-6, -59), Vector2(6, -59), Vector2(6, -61), Vector2(-6, -61)], ORO, 0.6)
	for x in [-4.0, 0.0, 4.0]:
		cristal(Vector2(x, -65 - (3 if x == 0 else 0)), 3.0 + (1 if x == 0 else 0), 0)
	cristal(Vector2(-3, -36), 2.6, 0)
	L(Vector2(15, 0), Vector2(13, -64), ORO, 2.0)
	brillo(Vector2(13, -72), 18, Color("ff6ab8"), 1.0)
	cristal(Vector2(13, -72), 7, 0, Color("ff7cc0"))
