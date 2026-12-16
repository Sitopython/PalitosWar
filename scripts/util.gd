# Funciones de ayuda: texto, paneles redondeados, brillos y ruido.
extends RefCounted

static var _estilos := {}


# Dibuja texto. "pos" es la esquina de arriba a la izquierda.
# Si ancho_centrado > 0, el texto se centra dentro de ese ancho.
static func texto(ci: CanvasItem, pos: Vector2, txt: String, tam: int = 16,
		color: Color = Color.WHITE, ancho_centrado: float = -1.0, negrita: bool = false,
		contorno: int = 0, color_contorno: Color = Color(0, 0, 0, 0.75)) -> void:
	var f: Font = Datos.fuente_negrita if negrita else Datos.fuente
	var alin := HORIZONTAL_ALIGNMENT_LEFT
	if ancho_centrado > 0:
		alin = HORIZONTAL_ALIGNMENT_CENTER
	var base := pos + Vector2(0, f.get_ascent(tam))
	if contorno > 0:
		ci.draw_string_outline(f, base, txt, alin, ancho_centrado, tam, contorno, color_contorno)
	ci.draw_string(f, base, txt, alin, ancho_centrado, tam, color)


static func titulo(ci: CanvasItem, pos: Vector2, txt: String, tam: int, color: Color,
		ancho_centrado: float = -1.0, contorno: int = 0) -> void:
	var f: Font = Datos.fuente_titulo
	var alin := HORIZONTAL_ALIGNMENT_CENTER if ancho_centrado > 0 else HORIZONTAL_ALIGNMENT_LEFT
	var base := pos + Vector2(0, f.get_ascent(tam))
	if contorno > 0:
		ci.draw_string_outline(f, base, txt, alin, ancho_centrado, tam, contorno, Color(0, 0, 0, 0.7))
	ci.draw_string(f, base, txt, alin, ancho_centrado, tam, color)


static func centrado(ci: CanvasItem, y: float, txt: String, tam: int = 16,
		color: Color = Color.WHITE, cx: float = 640.0, negrita: bool = false, contorno: int = 0) -> void:
	var w := ancho(txt, tam, negrita) + 10.0
	texto(ci, Vector2(cx - w / 2.0, y), txt, tam, color, w, negrita, contorno)


static func titulo_centrado(ci: CanvasItem, y: float, txt: String, tam: int, color: Color,
		cx: float = 640.0, contorno: int = 0) -> void:
	var f: Font = Datos.fuente_titulo
	var w: float = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x + 10.0
	titulo(ci, Vector2(cx - w / 2.0, y), txt, tam, color, w, contorno)


static func ancho(txt: String, tam: int, negrita: bool = false) -> float:
	var f: Font = Datos.fuente_negrita if negrita else Datos.fuente
	return f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x


# Parte un texto en líneas que entren en ancho_max pixeles.
static func envolver(txt: String, ancho_max: float, tam: int) -> Array:
	var lineas := []
	var actual := ""
	for palabra in txt.split(" "):
		var prueba: String = palabra if actual == "" else actual + " " + palabra
		if ancho(prueba, tam) <= ancho_max:
			actual = prueba
		else:
			if actual != "":
				lineas.append(actual)
			actual = palabra
	if actual != "":
		lineas.append(actual)
	return lineas


# Párrafo envuelto. Devuelve la y donde terminó.
static func parrafo(ci: CanvasItem, pos: Vector2, txt: String, ancho_max: float, tam: int,
		color: Color, interlineado: float = 1.25) -> float:
	var y := pos.y
	for linea in envolver(txt, ancho_max, tam):
		texto(ci, Vector2(pos.x, y), linea, tam, color)
		y += tam * interlineado
	return y


# ------------------------------------------------------------------ paneles
static func estilo(fondo: Color, borde: Color, radio: int = 12, grosor: int = 2,
		sombra: int = 0) -> StyleBoxFlat:
	var clave := "%s|%s|%d|%d|%d" % [fondo.to_html(), borde.to_html(), radio, grosor, sombra]
	if not _estilos.has(clave):
		var sb := StyleBoxFlat.new()
		sb.bg_color = fondo
		sb.border_color = borde
		sb.set_border_width_all(grosor)
		sb.set_corner_radius_all(radio)
		sb.anti_aliasing = true
		sb.corner_detail = 10
		if sombra > 0:
			sb.shadow_color = Color(0, 0, 0, 0.35)
			sb.shadow_size = sombra
			sb.shadow_offset = Vector2(0, sombra / 2.0)
		_estilos[clave] = sb
	return _estilos[clave]


static func panel(ci: CanvasItem, r: Rect2, fondo: Color = Color("1c2230"),
		borde: Color = Color("8a6526"), radio: int = 12, grosor: int = 2, sombra: int = 0) -> void:
	ci.draw_style_box(estilo(fondo, borde, radio, grosor, sombra), r)


# Botón redondeado. Devuelve el rectángulo para detectar clics.
static func boton(ci: CanvasItem, r: Rect2, etiqueta: String, encima: bool = false,
		activo: bool = true, tam: int = 16, color_base: Color = Color("283044")) -> Rect2:
	var fondo := color_base.lightened(0.15) if encima and activo else color_base
	if not activo:
		fondo = fondo.darkened(0.3)
	panel(ci, r, fondo, Datos.ORO if encima and activo else Datos.ORO_OSCURO, 8, 2)
	var color: Color = Datos.ORO if encima and activo else (Datos.TEXTO if activo else Datos.GRIS)
	var fn: Font = Datos.fuente_negrita
	var h: float = fn.get_height(tam)
	texto(ci, Vector2(r.position.x, r.position.y + (r.size.y - h) / 2.0), etiqueta, tam, color, r.size.x, true)
	return r


# Resplandor suave: círculos concéntricos transparentes.
static func brillo(ci: CanvasItem, c: Vector2, radio: float, color: Color, fuerza: float = 0.5) -> void:
	var pasos := 10
	for i in pasos:
		var k := 1.0 - float(i) / pasos
		ci.draw_circle(c, radio * k, Color(color.r, color.g, color.b, fuerza * 0.12 * (1.0 - k * 0.6)))


# Degradado vertical en un rectángulo.
static func degradado(ci: CanvasItem, r: Rect2, arriba: Color, abajo: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end,
			Vector2(r.position.x, r.end.y)]), PackedColorArray([arriba, arriba, abajo, abajo]))


# Barra de valores (cuadraditos redondeados).
static func barra(ci: CanvasItem, pos: Vector2, valor: int, total: int, color: Color,
		tam: Vector2 = Vector2(18, 10), sep: float = 4.0) -> void:
	for i in total:
		var r := Rect2(pos.x + i * (tam.x + sep), pos.y, tam.x, tam.y)
		panel(ci, r, color if i < valor else Color(1, 1, 1, 0.12), Color(0, 0, 0, 0.4), 3, 1)


# ---------------------------------------------------------------- ruido
# Números pseudoaleatorios a partir de coordenadas: el mismo mundo siempre.
static func hash01(ix: int, iy: int, s: int) -> float:
	var n := (ix * 374761393 + iy * 668265263 + s * 982451653) & 0xFFFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
	return float(n ^ (n >> 16)) / 4294967295.0


static func _valor(x: float, y: float, celda: float, s: int) -> float:
	var fx := x / celda
	var fy := y / celda
	var ix := int(floor(fx))
	var iy := int(floor(fy))
	var tx := fx - ix
	var ty := fy - iy
	tx = tx * tx * (3 - 2 * tx)
	ty = ty * ty * (3 - 2 * ty)
	var a := hash01(ix, iy, s)
	var b := hash01(ix + 1, iy, s)
	var c := hash01(ix, iy + 1, s)
	var d := hash01(ix + 1, iy + 1, s)
	return a + (b - a) * tx + (c - a) * ty + (a - b - c + d) * tx * ty


# Ruido suave entre 0 y 1. "escala" es el tamaño de las manchas.
static func ruido(x: float, y: float, s: int, escala: float = 1.0) -> float:
	x /= escala
	y /= escala
	return (_valor(x, y, 24, s) * 0.5 + _valor(x, y, 12, s + 11) * 0.28
			+ _valor(x, y, 6, s + 23) * 0.14 + _valor(x, y, 3, s + 37) * 0.08)


# Mancha redondeada e irregular (para bosques, lagos, praderas).
static func mancha(centro: Vector2, radio: Vector2, rng: RandomNumberGenerator,
		puntos: int = 40, irregular: float = 0.3) -> PackedVector2Array:
	var fases := []
	for k in 5:
		fases.append(rng.randf() * TAU)
	var pts := PackedVector2Array()
	for i in puntos:
		var a := TAU * i / puntos
		var r := 1.0
		for k in 5:
			r += irregular * sin(a * (k + 2) + fases[k]) / (k + 1.5)
		pts.append(centro + Vector2(cos(a) * radio.x, sin(a) * radio.y) * r)
	return pts
