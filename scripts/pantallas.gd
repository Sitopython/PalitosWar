# Ventanas que se abren encima del mapa:
# Árbol de mejoras, Héroes, Ruleta, Villanos y Ranking de poder.
extends Node2D

const Util = preload("res://scripts/util.gd")
const Figuras = preload("res://scripts/figuras.gd")
const Imperio = preload("res://scripts/imperio.gd")

# Por ahora solo están los aliados y su ruleta. El Árbol de mejoras, los Villanos y el Ranking
# siguen acá pero tienen candado en la barra (todavía no se pueden usar).
const PESTANAS := [["heroes", "Aliados"], ["ruleta", "Ruleta de aliados"]]
const CAJA := Rect2(36, 24, 1208, 672)
const ORDEN_HEROES := ["cian", "celeste", "marron", "naranja", "rojo", "verde", "amarillo", "oshi", "maestro"]
const Aldea = preload("res://scripts/aldea.gd")
# ventanas de tu aldea (no tienen pestañas): [id, título, explicación]
const VENTANAS_ALDEA := {
	"palitos": ["Tus palitos", "Tocá uno sin oficio para transformarlo. Las barras muestran qué tan bueno sería en cada cosa."],
	"entrenamiento": ["Sala de entrenamiento", "Cada nivel tarda 8 horas y suma +5 de prosperidad de guerrero (hasta 5 niveles)."],
}
const COLOR_OFICIO := {"guerrero": Color("c0392b"), "granjero": Color("3f8f3a"), "minero": Color("6d7482")}
const NOMBRE_OFICIO := {"guerrero": "Guerrero", "granjero": "Granjero", "minero": "Minero"}
var desplazar := 0
var transformar_id := -1   # el palito que estás por transformar (-1 = ninguno)

var juego: Node            # la pantalla del mapa (para avisos y mover la cámara)
var abierta := ""
var t := 0.0
var zonas := []            # [Rect2, acción, dato]  (se arma en cada dibujo)
var raton := Vector2.ZERO
var mensaje := ""
var t_mensaje := 0.0

# ruleta
var rng := RandomNumberGenerator.new()
var giro := 0.0
var giro_desde := 0.0
var giro_hasta := 0.0
var t_giro := -1.0
const DURACION_GIRO := 4.2
var premio := ""
var resultado := ""


func _ready() -> void:
	rng.randomize()
	z_index = 50


func estado() -> Dictionary:
	return Guardado.estado


func abrir(cual: String) -> void:
	abierta = cual
	mensaje = ""
	transformar_id = -1
	desplazar = 0
	queue_redraw()


func cerrar() -> void:
	if t_giro >= 0:   # no cerrar con la ruleta girando
		return
	abierta = ""
	queue_redraw()


func _process(dt: float) -> void:
	if abierta == "":
		return
	t += dt
	t_mensaje = maxf(0.0, t_mensaje - dt)
	if t_giro >= 0:
		t_giro += dt
		var k := minf(t_giro / DURACION_GIRO, 1.0)
		giro = lerpf(giro_desde, giro_hasta, 1.0 - pow(1.0 - k, 3.5))
		if k >= 1.0:
			t_giro = -1.0
			_fin_giro()
	queue_redraw()


func _avisar(txt: String) -> void:
	mensaje = txt
	t_mensaje = 3.0


# ------------------------------------------------------------------ entrada
func entrada(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		raton = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		desplazar = maxi(0, desplazar + (1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1))
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		raton = e.position
		for z in zonas:
			if z[0].has_point(e.position):
				_accion(z[1], z[2])
				return
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				if transformar_id >= 0:
					transformar_id = -1
				else:
					cerrar()
			KEY_1, KEY_2:
				if t_giro < 0 and not VENTANAS_ALDEA.has(abierta):
					abrir(PESTANAS[e.keycode - KEY_1][0])
			KEY_SPACE, KEY_ENTER:
				if abierta == "ruleta":
					_girar()


func _accion(accion: String, dato) -> void:
	match accion:
		"pestana":
			if t_giro < 0:
				abrir(dato)
		"cerrar":
			cerrar()
		"mejorar":
			var motivo := Imperio.puede_mejorar(estado(), dato)
			if motivo == "":
				Imperio.mejorar(estado(), dato)
				_avisar("¡Un palito ahora es %s NV %d!" % [Datos.UNIDADES[dato]["nombre"], Datos.UNIDADES[dato]["nv"]])
			else:
				_avisar(motivo)
		"girar":
			_girar()
		"piedra":
			estado()["piedra_cian"] = dato
			_avisar("Cian ahora usa la piedra de %s" % Datos.PIEDRAS[dato]["nombre"])
		"ver_mapa":
			abierta = ""
			juego.ir_a(dato)
		"entrenar":
			var h := Aldea.buscar(estado(), dato)
			if h["entrenando"]:
				h["entrenando"] = false
				_avisar("%s dejó de entrenar" % h["nombre"])
			else:
				var motivo := Aldea.puede_entrenar(estado(), h)
				if motivo != "":
					_avisar(motivo)
				else:
					h["entrenando"] = true
					_avisar("%s fue a la Sala de entrenamiento" % h["nombre"])
		"elegir":
			var h := Aldea.buscar(estado(), dato)
			if str(h["oficio"]) == "palito":
				transformar_id = dato
			else:
				_avisar("%s ya es %s" % [h["nombre"], Datos.UNIDADES[str(h["oficio"])]["nombre"].to_lower()])
		"no_transformar":
			transformar_id = -1
		"nada":
			pass
		"jurar":
			var h := Aldea.buscar(estado(), dato[0])
			var motivo := Aldea.puede_jurar(estado(), h, dato[1])
			if motivo != "":
				_avisar(motivo)
			else:
				Aldea.jurar(estado(), h, dato[1])
				transformar_id = -1
				_avisar("¡%s se transformó en %s!" % [h["nombre"], NOMBRE_OFICIO[dato[1]].to_lower()])


# ------------------------------------------------------------------ dibujo
func _draw() -> void:
	zonas.clear()
	if abierta == "":
		return
	draw_rect(Rect2(0, 0, Datos.ANCHO, Datos.ALTO), Color(0.02, 0.03, 0.06, 0.72))
	Util.panel(self, CAJA, Datos.PERGAMINO, Datos.ORO_OSCURO, 18, 3, 16)
	if VENTANAS_ALDEA.has(abierta):
		_ventana_aldea()
		return
	# pestañas
	var x := CAJA.position.x + 22
	for p in PESTANAS:
		var w := Util.ancho(p[1], 17, true) + 34
		var r := Rect2(x, CAJA.position.y + 16, w, 38)
		var activa: bool = p[0] == abierta
		var encima := r.has_point(raton)
		Util.panel(self, r, Datos.TINTA if activa else (Datos.PERGAMINO_OSCURO if encima else Datos.PERGAMINO.darkened(0.06)),
				Datos.ORO_OSCURO, 10, 2)
		Util.texto(self, r.position + Vector2(0, 8), p[1], 17, Datos.ORO if activa else Datos.TINTA, w, true)
		zonas.append([r, "pestana", p[0]])
		x += w + 8
	var rc := Rect2(CAJA.end.x - 58, CAJA.position.y + 16, 38, 38)
	Util.boton(self, rc, "✕", rc.has_point(raton), true, 18)
	zonas.append([rc, "cerrar", null])
	draw_line(Vector2(CAJA.position.x + 20, CAJA.position.y + 64), Vector2(CAJA.end.x - 20, CAJA.position.y + 64),
			Color(Datos.TINTA, 0.25), 1.5, true)
	match abierta:
		"arbol": _arbol()
		"heroes": _heroes()
		"ruleta": _ruleta()
		"villanos": _villanos()
		"ranking": _ranking()
	_recursos()
	if t_mensaje > 0:
		var w := Util.ancho(mensaje, 18, true) + 40
		var r := Rect2(640 - w / 2, CAJA.end.y - 52, w, 36)
		Util.panel(self, r, Datos.TINTA, Datos.ORO, 10, 2)
		Util.texto(self, r.position + Vector2(0, 7), mensaje, 18, Datos.ORO, w, true)


func _recursos() -> void:
	var e := estado()
	var txt := "Oro %d   ·   Trigo %d   ·   Madera %d   ·   Piedra %d   ·   Poder %d" % [e["oro"], e["comida"], e["madera"], e["piedra"], Imperio.poder(e)]
	var w := Util.ancho(txt, 16, true)
	Util.texto(self, Vector2(CAJA.end.x - 80 - w, CAJA.position.y + 26), txt, 16, Datos.TINTA, -1, true)


func _titulo_seccion(txt: String, sub: String) -> void:
	Util.titulo(self, Vector2(CAJA.position.x + 30, CAJA.position.y + 74), txt, 30, Datos.TINTA)
	Util.texto(self, Vector2(CAJA.position.x + 32, CAJA.position.y + 114), sub, 15, Color(Datos.TINTA, 0.65))


# ----------------------------------------------------------- árbol de mejoras
func _caja_unidad(id: String) -> Rect2:
	var u: Dictionary = Datos.UNIDADES[id]
	return Rect2(CAJA.position.x + 26 + u["col"] * 236, CAJA.position.y + 146 + u["fila"] * 98, 214, 88)


func _arbol() -> void:
	var e := estado()
	_titulo_seccion("Árbol de mejoras de los palitos",
			"Hacé clic en una mejora para convertir a un palito. Los palitos nacen solos si tenés comida.")
	# flechas
	for id in Datos.UNIDADES:
		var de: String = Datos.UNIDADES[id]["de"]
		if de == "":
			continue
		var a := _caja_unidad(de)
		var b := _caja_unidad(id)
		var p0 := Vector2(a.end.x, a.get_center().y)
		var p1 := Vector2(b.position.x, b.get_center().y)
		var codo := p0.x + 10
		var col := Color(Datos.TINTA, 0.35)
		draw_polyline(PackedVector2Array([p0, Vector2(codo, p0.y), Vector2(codo, p1.y), p1 - Vector2(4, 0)]), col, 2.5, true)
		draw_colored_polygon(PackedVector2Array([p1, p1 + Vector2(-10, -6), p1 + Vector2(-10, 6)]), col)
	for id in Datos.UNIDADES:
		var u: Dictionary = Datos.UNIDADES[id]
		var r := _caja_unidad(id)
		var motivo := Imperio.puede_mejorar(e, id)
		var se_puede := motivo == ""
		var encima := r.has_point(raton)
		var fondo := Color("fbf6ea") if not encima else Color("fff8e0")
		Util.panel(self, r, fondo, Datos.ORO if (encima and se_puede) else Color(Datos.TINTA, 0.25), 12, 2)
		Figuras.dibujar(self, id, r.position + Vector2(40, 78), 0.95, t)
		Util.texto(self, r.position + Vector2(80, 8), u["nombre"], 16 if u["nombre"].length() < 14 else 13, Datos.TINTA, -1, true)
		Util.texto(self, r.position + Vector2(80, 28), "NV %d" % u["nv"], 13, Color(Datos.TINTA, 0.6))
		var cant := int(e["unidades"][id])
		Util.texto(self, r.position + Vector2(150, 24), "×%d" % cant, 24, Datos.TINTA if cant > 0 else Color(Datos.TINTA, 0.35), -1, true)
		if id != "palito":
			var c := Imperio.costo(e, id)
			var txt: String = ("%d oro" % c[0]) if c[0] > 0 else "gratis"
			if c[1] > 0:
				txt += " · %d piedra" % c[1]
			Util.texto(self, r.position + Vector2(80, 56), txt, 13, Color("2f7a35") if se_puede else Color("a0503c"), -1, true)
			zonas.append([r, "mejorar", id])
		else:
			var prog := float(e["progreso_nacimiento"])
			Util.texto(self, r.position + Vector2(80, 50), "Próximo nacimiento", 12, Color(Datos.TINTA, 0.6))
			Util.panel(self, Rect2(r.position.x + 80, r.position.y + 68, 120, 8), Color(Datos.TINTA, 0.15), Color(0, 0, 0, 0), 4, 0)
			Util.panel(self, Rect2(r.position.x + 80, r.position.y + 68, 120 * prog, 8), Datos.VERDE, Color(0, 0, 0, 0), 4, 0)
		if encima and id != "palito" and not se_puede:
			var w := Util.ancho(motivo, 14) + 20
			var rr := Rect2(r.position.x + r.size.x / 2 - w / 2, r.end.y - 4, w, 24)
			Util.panel(self, rr, Datos.TINTA, Datos.TINTA, 6, 0)
			Util.texto(self, rr.position + Vector2(0, 3), motivo, 14, Datos.BLANCO, w)
	# resumen de producción
	var p := Imperio.produccion(e)
	var x0 := CAJA.position.x + 26 + 2 * 236
	Util.panel(self, Rect2(x0 + 236, CAJA.position.y + 146, 450, 186), Color("fbf6ea"), Color(Datos.TINTA, 0.2), 12, 2)
	var y := CAJA.position.y + 158
	Util.texto(self, Vector2(x0 + 256, y), "Tu imperio por día", 18, Datos.TINTA, -1, true)
	var lineas := ["+%d de oro (los mineros cavan oro)" % p["oro"], "+%d de comida (los granjeros cosechan)" % p["comida"],
			"+%d de piedra (los mineros pican piedra)" % p["piedra"], "Palitos: %d   ·   Poder militar: %d" % [Imperio.total_palitos(e), Imperio.poder(e)]]
	for i in lineas.size():
		Util.texto(self, Vector2(x0 + 256, y + 34 + i * 26), lineas[i], 16, Datos.TINTA)
	if e["heroes"].size() > 0:
		Util.texto(self, Vector2(x0 + 256, y + 142), "Tus héroes también dan bonus (mirá la pestaña Héroes).", 13, Color(Datos.TINTA, 0.6))


# ------------------------------------------------------------------ héroes
func _heroes() -> void:
	var e := estado()
	_titulo_seccion("Aliados", "Salen en la ruleta. Los palitos normales son negros; cada aliado es entero de su color.")
	for i in ORDEN_HEROES.size():
		var id: String = ORDEN_HEROES[i]
		var h: Dictionary = Datos.HEROES[id]
		var r := Rect2(CAJA.position.x + 22 + (i % 5) * 234, CAJA.position.y + 146 + (i / 5) * 258, 226, 250)
		var tiene := Imperio.tiene(e, id)
		Util.panel(self, r, Color("fbf6ea"), h["color"] if tiene else Color(Datos.TINTA, 0.2), 14, 2)
		var pie := r.position + Vector2(r.size.x / 2, 118)
		Figuras.dibujar(self, id, pie, 1.2, t, {"piedra": e["piedra_cian"]})
		if not tiene:
			Util.panel(self, Rect2(r.position + Vector2(8, 8), Vector2(r.size.x - 16, 120)), Color(0.12, 0.1, 0.12, 0.78), Color(0, 0, 0, 0), 10, 0)
			Util.titulo_centrado(self, r.position.y + 34, "?", 46, Color(1, 1, 1, 0.75), r.get_center().x)
			Util.centrado(self, r.position.y + 96, "Conseguilo en la Ruleta", 14, Color(1, 1, 1, 0.8), r.get_center().x)
		Util.texto(self, r.position + Vector2(14, 128), h["nombre"], 22, h["color"].darkened(0.1), -1, true)
		var y := Util.parrafo(self, r.position + Vector2(14, 156), h["desc"], r.size.x - 28, 11, Datos.TINTA, 1.15)
		if id == "cian" and tiene:
			var x := r.position.x + 5
			for pid in Datos.PIEDRAS:
				var pr := Rect2(x, r.end.y - 30, 51, 22)
				var activa: bool = e["piedra_cian"] == pid
				Util.panel(self, pr, Datos.PIEDRAS[pid]["color"] if activa else Color("efe6d2"), Datos.PIEDRAS[pid]["color"], 6, 2)
				var corto: String = {"ataque": "Ataque", "mineria": "Minas", "agricultura": "Campo", "construccion": "Obras"}[pid]
				Util.texto(self, pr.position + Vector2(0, 3), corto, 12,
						Color.WHITE if activa else Datos.TINTA, pr.size.x, true)
				zonas.append([pr, "piedra", pid])
				x += 55
		else:
			Util.parrafo(self, Vector2(r.position.x + 14, maxf(y + 2, r.end.y - 40)), "Bonus: " + h["bonus"], r.size.x - 28, 12,
					Color("2f7a35") if tiene else Color(Datos.TINTA, 0.45), 1.15)


# ------------------------------------------------------------------ ruleta
func _girar() -> void:
	if t_giro >= 0:
		return
	var e := estado()
	if int(e["oro"]) < Datos.COSTO_RULETA:
		_avisar("Necesitás %d de oro para girar" % Datos.COSTO_RULETA)
		return
	e["oro"] = int(e["oro"]) - Datos.COSTO_RULETA
	e["tiradas"] = int(e["tiradas"]) + 1
	premio = Imperio.sortear(rng)
	resultado = ""
	# ángulo para que el premio quede debajo de la flecha (arriba)
	var tramos := _tramos()
	var a0: float = tramos[premio][0]
	var a1: float = tramos[premio][1]
	var medio := lerpf(a0, a1, rng.randf_range(0.25, 0.75))
	giro_desde = fposmod(giro, TAU)
	giro_hasta = -PI / 2 - medio
	while giro_hasta < giro_desde + TAU * 5:
		giro_hasta += TAU
	t_giro = 0.0


func _fin_giro() -> void:
	var e := estado()
	var nombre: String = Datos.HEROES[premio]["nombre"]
	if Imperio.tiene(e, premio):
		Aldea.sumar_oro(e, Datos.REEMBOLSO_REPETIDO)
		resultado = "Salió %s, pero ya lo tenías: te devuelven %d de oro." % [nombre, Datos.REEMBOLSO_REPETIDO]
	else:
		e["heroes"].append(premio)
		resultado = "¡%s se unió a tu imperio!" % nombre
	Guardado.guardar(e)


func _tramos() -> Dictionary:
	var d := {}
	var total := float(Imperio.peso_total())
	var a := 0.0
	for id in ORDEN_HEROES:
		var ancho: float = TAU * float(Datos.HEROES[id]["peso"]) / total
		d[id] = [a, a + ancho]
		a += ancho
	return d


func _ruleta() -> void:
	var e := estado()
	_titulo_seccion("Ruleta de héroes", "Cada tiro cuesta %d de oro. Los héroes más fuertes son los más difíciles de sacar." % Datos.COSTO_RULETA)
	var c := Vector2(CAJA.position.x + 330, CAJA.position.y + 400)
	var radio := 215.0
	Util.brillo(self, c, radio + 60, Datos.ORO, 0.35)
	draw_circle(c + Vector2(0, 8), radio + 14, Color(0, 0, 0, 0.25), true, -1, true)
	draw_circle(c, radio + 14, Color("6b4423"), true, -1, true)
	draw_circle(c, radio + 8, Datos.ORO, true, -1, true)
	var tramos := _tramos()
	for id in ORDEN_HEROES:
		var a0: float = tramos[id][0] + giro
		var a1: float = tramos[id][1] + giro
		var pts := PackedVector2Array([c])
		var n := maxi(2, int((a1 - a0) * 30))
		for k in n + 1:
			var a := lerpf(a0, a1, float(k) / n)
			pts.append(c + Vector2(cos(a), sin(a)) * radio)
		var col: Color = Datos.HEROES[id]["color"]
		if id == "maestro":   # dorado, para que no se confunda con Oshi (los dos son verde oscuro)
			col = Color("e2b347")
		draw_colored_polygon(pts, col)
		draw_line(c, c + Vector2(cos(a0), sin(a0)) * radio, Color(1, 1, 1, 0.8), 2.0, true)
		# nombre sobre la porción
		var medio := (a0 + a1) / 2
		if a1 - a0 > 0.25:
			draw_set_transform(c + Vector2(cos(medio), sin(medio)) * radio * 0.62, medio, Vector2.ONE)
			var nombre: String = Datos.HEROES[id]["nombre"]
			var w := Util.ancho(nombre, 17, true)
			Util.texto(self, Vector2(-w / 2, -12), nombre, 17, Color.WHITE, -1, true, 4, Color(0, 0, 0, 0.45))
			draw_set_transform(Vector2.ZERO)
		elif id == "maestro":
			var p := c + Vector2(cos(medio), sin(medio)) * radio * 0.86
			draw_circle(p, 6, Color.WHITE, true, -1, true)
	draw_arc(c, radio, 0, TAU, 96, Color(1, 1, 1, 0.9), 3.0, true)
	draw_circle(c, 36, Datos.TINTA, true, -1, true)
	draw_circle(c, 30, Datos.ORO, true, -1, true)
	Util.titulo_centrado(self, c.y - 16, "?", 28, Datos.TINTA, c.x)
	# flecha arriba
	var f := c + Vector2(0, -radio - 4)
	draw_colored_polygon(PackedVector2Array([f + Vector2(-18, -30), f + Vector2(18, -30), f + Vector2(0, 14)]), Datos.ROJO)
	draw_polyline(PackedVector2Array([f + Vector2(-18, -30), f + Vector2(18, -30), f + Vector2(0, 14), f + Vector2(-18, -30)]),
			Datos.TINTA, 2.5, true)

	# columna derecha: botón, probabilidades y resultado
	var x0 := CAJA.position.x + 640
	var rb := Rect2(x0, CAJA.position.y + 150, 300, 58)
	var puede := int(e["oro"]) >= Datos.COSTO_RULETA and t_giro < 0
	Util.boton(self, rb, "Girar  (%d oro)" % Datos.COSTO_RULETA if t_giro < 0 else "Girando...", rb.has_point(raton), puede, 22,
			Color("7a2f22"))
	zonas.append([rb, "girar", null])
	Util.texto(self, Vector2(x0 + 316, CAJA.position.y + 168), "o ESPACIO", 15, Color(Datos.TINTA, 0.55))
	var y := CAJA.position.y + 228
	Util.texto(self, Vector2(x0, y), "Probabilidad de cada héroe", 18, Datos.TINTA, -1, true)
	y += 30
	var total := float(Imperio.peso_total())
	for id in ORDEN_HEROES:
		var h: Dictionary = Datos.HEROES[id]
		draw_circle(Vector2(x0 + 9, y + 11), 8, h["color"], true, -1, true)
		Util.texto(self, Vector2(x0 + 26, y), h["nombre"], 17, Datos.TINTA)
		Util.texto(self, Vector2(x0 + 170, y), "%.1f%%" % (100.0 * h["peso"] / total), 17, Datos.TINTA, -1, true)
		if Imperio.tiene(e, id):
			Util.texto(self, Vector2(x0 + 250, y + 1), "✔ lo tenés", 15, Color("2f7a35"), -1, true)
		y += 24
	if resultado != "" and t_giro < 0:
		var r := Rect2(x0, y + 14, 520, 92)
		Util.panel(self, r, Color("fff4d6"), Datos.HEROES[premio]["color"], 12, 3)
		Figuras.dibujar(self, premio, r.position + Vector2(44, 84), 0.95, t, {"piedra": e["piedra_cian"]})
		Util.parrafo(self, r.position + Vector2(96, 16), resultado, r.size.x - 110, 18, Datos.TINTA)
	Util.texto(self, Vector2(x0, CAJA.end.y - 96), "Si sale un héroe que ya tenés, te devuelven %d de oro." % Datos.REEMBOLSO_REPETIDO,
			14, Color(Datos.TINTA, 0.6))


# ---------------------------------------------------------------- villanos
func _villanos() -> void:
	_titulo_seccion("Villanos", "Los enemigos de la historia. Cada uno tiene su guarida en el mapa.")
	var orden := ["ouster", "muneca", "cristal"]
	for i in orden.size():
		var id: String = orden[i]
		var v: Dictionary = Datos.VILLANOS[id]
		var r := Rect2(CAJA.position.x + 26 + (i % 2) * 584, CAJA.position.y + 146 + (i / 2) * 256, 570, 244)
		Util.panel(self, r, Color("f6ecee"), Color(v["color"], 0.6), 14, 2)
		Figuras.dibujar(self, id, r.position + Vector2(118, 200), 2.0, t)
		Util.texto(self, r.position + Vector2(232, 18), v["nombre"], 24 if id != "cristal" else 21, v["color"].darkened(0.1), -1, true)
		var y := Util.parrafo(self, r.position + Vector2(232, 54), v["desc"], 320, 15, Datos.TINTA)
		Util.texto(self, Vector2(r.position.x + 232, y + 6), "Dónde está: " + v["lugar"], 14, Color(Datos.TINTA, 0.65), -1, true)
		var rb := Rect2(r.position.x + 232, r.end.y - 50, 170, 36)
		Util.boton(self, rb, "Ver en el mapa", rb.has_point(raton), true, 15)
		zonas.append([rb, "ver_mapa", id])


# ----------------------------------------------------------------- ranking
func _ranking() -> void:
	_titulo_seccion("Ranking de poder", "Del más fuerte al más débil (héroes y villanos mezclados).")
	var medallas := [Color("e6b93a"), Color("c3c7d0"), Color("c9834a")]
	for i in Datos.RANKING.size():
		var fila: Array = Datos.RANKING[i]
		var id: String = fila[0]
		var villano: bool = fila[1]
		var col := i / 6
		var r := Rect2(CAJA.position.x + 26 + col * 584, CAJA.position.y + 146 + (i % 6) * 84, 570, 76)
		Util.panel(self, r, Color("f3e3e6") if villano else Color("fbf6ea"), Color(Datos.TINTA, 0.15), 12, 1)
		var mc := r.position + Vector2(34, 38)
		draw_circle(mc, 20, medallas[i] if i < 3 else Color("5c5650"), true, -1, true)
		draw_arc(mc, 20, 0, TAU, 32, Datos.TINTA, 1.5, true)
		Util.centrado(self, mc.y - 13, str(i + 1), 20, Datos.TINTA if i < 3 else Color.WHITE, mc.x, true)
		Figuras.dibujar(self, id, r.position + Vector2(104, 70), 0.85 if id != "cian" else 0.7, t, {"piedra": "ataque"})
		var color: Color = Datos.color_de(id)
		Util.texto(self, r.position + Vector2(160, 10), Datos.nombre_de(id), 21, color.darkened(0.1), -1, true)
		Util.texto(self, r.position + Vector2(160, 40), "Villano" if villano else "Héroe", 14,
				Color("8e35a8") if villano else Color(Datos.TINTA, 0.6))
		Util.barra(self, r.position + Vector2(250, 44), fila[2], 11, color, Vector2(22, 14), 4)
	Util.texto(self, Vector2(CAJA.position.x + 30 + 584, CAJA.position.y + 146 + 5 * 84 + 26), "Ouster todavía no tiene puesto.", 16,
			Color(Datos.TINTA, 0.6))


# ------------------------------------------------------------- tu aldea
func _ventana_aldea() -> void:
	var e := estado()
	var info: Array = VENTANAS_ALDEA[abierta]
	Util.titulo(self, Vector2(CAJA.position.x + 30, CAJA.position.y + 18), info[0], 32, Datos.TINTA)
	Util.texto(self, Vector2(CAJA.position.x + 32, CAJA.position.y + 62), info[1], 15, Color(Datos.TINTA, 0.65))
	var rc := Rect2(CAJA.end.x - 58, CAJA.position.y + 16, 38, 38)
	Util.boton(self, rc, "✕", rc.has_point(raton), true, 18)
	zonas.append([rc, "cerrar", null])
	_recursos()
	# quiénes aparecen
	var lista := []
	for h in e["habitantes"]:
		if abierta == "palitos" or str(h["oficio"]) == "palito":
			lista.append(h)
	var resumen := ""
	match abierta:
		"palitos":
			resumen = "%d palitos · lugar para %d" % [lista.size(), Aldea.capacidad(e)]
		"entrenamiento":
			resumen = "Entrenando %d de %d lugares" % [Aldea.entrenando(e), Aldea.cupo_entrenamiento(e)]
			if Aldea.contar(e, "entrenamiento") == 0:
				resumen = "Todavía no construiste ninguna Sala de entrenamiento"
	Util.texto(self, Vector2(CAJA.position.x + 32, CAJA.position.y + 88), resumen, 16, Datos.TINTA, -1, true)
	if lista.is_empty():
		Util.centrado(self, CAJA.position.y + 300, "No hay palitos sin oficio." if abierta != "palitos" else "No tenés palitos.",
				22, Color(Datos.TINTA, 0.5), CAJA.get_center().x, true)
		_mensaje_abajo()
		return
	var por_pagina := 14
	desplazar = clampi(desplazar, 0, maxi(0, (lista.size() - por_pagina + 1) / 2))
	var desde := desplazar * 2
	for k in range(desde, mini(lista.size(), desde + por_pagina)):
		var i := k - desde
		var r := Rect2(CAJA.position.x + 22 + (i % 2) * 586, CAJA.position.y + 120 + (i / 2) * 74, 576, 68)
		_fila_palito(lista[k], r)
	if lista.size() > por_pagina:
		Util.texto(self, Vector2(CAJA.position.x + 32, CAJA.end.y - 30), "Rueda del ratón: ver más (%d-%d de %d)" % [desde + 1,
				mini(lista.size(), desde + por_pagina), lista.size()], 14, Color(Datos.TINTA, 0.55))
	if transformar_id >= 0:
		_transformar()
	_mensaje_abajo()


# La ventanita "Transformar en...": guerrero, granjero o minero, con lo que cuesta cada uno.
func _transformar() -> void:
	var e := estado()
	var h := Aldea.buscar(e, transformar_id)
	if h.is_empty():
		transformar_id = -1
		return
	zonas.clear()   # mientras está abierta, lo de atrás no se toca
	draw_rect(CAJA, Color(0.05, 0.04, 0.03, 0.6))
	var c := Rect2(640 - 330, 150, 660, 390)
	Util.panel(self, c, Datos.PERGAMINO, Datos.ORO, 16, 3, 14)
	Util.titulo_centrado(self, c.position.y + 18, "Transformar a %s en..." % h["nombre"], 30, Datos.TINTA, c.get_center().x)
	var rc := Rect2(c.end.x - 50, c.position.y + 14, 36, 36)
	Util.boton(self, rc, "✕", rc.has_point(raton), true, 17)
	zonas.append([rc, "no_transformar", null])
	var que := {"guerrero": "Pelea en las guerras: oro, madera y trigo si ganás.", "granjero": "Da trigo, para vender o para que nazcan palitos.",
			"minero": "Saca oro y piedra de la Minita."}
	var mejor := Aldea.mejor_oficio(h)
	for j in Aldea.OFICIOS.size():
		var o: String = Aldea.OFICIOS[j]
		var r := Rect2(c.position.x + 24 + j * 208, c.position.y + 74, 196, 290)
		var motivo := Aldea.puede_jurar(e, h, o)
		var encima := r.has_point(raton)
		Util.panel(self, r, Color("fff8e0") if encima and motivo == "" else Color("fbf6ea"), COLOR_OFICIO[o] if encima or o == mejor else Color(Datos.TINTA, 0.25), 12, 3 if o == mejor else 2)
		Figuras.dibujar(self, Aldea.UNIDAD_DE_OFICIO[o], Vector2(r.get_center().x, r.position.y + 112), 1.15, t)
		Util.centrado(self, r.position.y + 122, NOMBRE_OFICIO[o], 20, COLOR_OFICIO[o], r.get_center().x, true)
		Util.centrado(self, r.position.y + 148, "Prosperidad: %d" % Aldea.prosperidad(h, o) + ("  ★" if o == mejor else ""), 14, Datos.TINTA, r.get_center().x, o == mejor)
		Util.parrafo(self, r.position + Vector2(14, 174), que[o], r.size.x - 28, 13, Color(Datos.TINTA, 0.7), 1.15)
		var rb := Rect2(r.position.x + 12, r.end.y - 50, r.size.x - 24, 38)
		var txt := Aldea.texto_costo(Aldea.COSTO_OFICIO[o])
		if motivo.begins_with("Para"):
			txt = "Falta " + ("un Campo" if o == "granjero" else "una Minita")
		elif motivo != "":
			txt = motivo + " (%s)" % txt
		Util.boton(self, rb, txt, encima, motivo == "", 14, COLOR_OFICIO[o].darkened(0.25))
		zonas.append([r, "jurar", [transformar_id, o]])
	zonas.append([c, "nada", null])
	zonas.append([Rect2(0, 0, Datos.ANCHO, Datos.ALTO), "no_transformar", null])   # clic afuera: cerrar


func _mensaje_abajo() -> void:
	if t_mensaje > 0:
		var w := Util.ancho(mensaje, 18, true) + 40
		var r := Rect2(640 - w / 2, CAJA.end.y - 52, w, 36)
		Util.panel(self, r, Datos.TINTA, Datos.ORO, 10, 2)
		Util.texto(self, r.position + Vector2(0, 7), mensaje, 18, Datos.ORO, w, true)


func _fila_palito(h: Dictionary, r: Rect2) -> void:
	var e := estado()
	var oficio := str(h["oficio"])
	var linea := Aldea.linea(oficio)
	var tocable := abierta == "palitos" and linea == ""
	var encima_fila := tocable and r.has_point(raton) and transformar_id < 0
	Util.panel(self, r, Color("fff3cf") if encima_fila else Color("fbf6ea"), Datos.ORO if encima_fila else Color(Datos.TINTA, 0.18), 10, 2)
	if abierta == "palitos":
		zonas.append([r, "elegir", int(h["id"])])
	Figuras.dibujar(self, oficio, r.position + Vector2(30, 62), 0.78, t)
	Util.texto(self, r.position + Vector2(58, 6), str(h["nombre"]), 18, Datos.TINTA, -1, true)
	var que := "Sin oficio" if linea == "" else "%s NV %d" % [Datos.UNIDADES[oficio]["nombre"], Datos.UNIDADES[oficio]["nv"]]
	Util.texto(self, r.position + Vector2(58, 30), que, 13, COLOR_OFICIO.get(linea, Color(Datos.TINTA, 0.6)), -1, true)
	if h["entrenando"]:
		Util.texto(self, r.position + Vector2(58, 46), "entrenando", 12, Color("b8322a"))
	# barras de prosperidad
	var mejor := Aldea.mejor_oficio(h)
	for j in Aldea.OFICIOS.size():
		var o: String = Aldea.OFICIOS[j]
		var v := Aldea.prosperidad(h, o)
		var y := r.position.y + 8 + j * 19
		var x := r.position.x + 170
		Util.texto(self, Vector2(x, y - 2), NOMBRE_OFICIO[o], 13, Datos.TINTA, -1, o == mejor)
		var b := Rect2(x + 66, y + 3, 120, 10)
		Util.panel(self, b, Color(Datos.TINTA, 0.12), Color(0, 0, 0, 0), 4, 0)
		Util.panel(self, Rect2(b.position, Vector2(b.size.x * v / 100.0, b.size.y)), COLOR_OFICIO[o], Color(0, 0, 0, 0), 4, 0)
		Util.texto(self, Vector2(b.end.x + 6, y - 2), str(v), 13, Datos.TINTA, -1, true)
	var xb := r.position.x + 400
	match abierta:
		"palitos":
			# niveles de entrenamiento y lo que le conviene
			Util.texto(self, Vector2(xb, r.position.y + 8), "Entrenamiento", 12, Color(Datos.TINTA, 0.6))
			_pips(Vector2(xb, r.position.y + 28), int(h["entreno"]))
			if linea == "":
				Util.texto(self, Vector2(xb, r.position.y + 44), "Le conviene: " + NOMBRE_OFICIO[mejor], 12, COLOR_OFICIO[mejor], -1, true)
		"entrenamiento":
			_pips(Vector2(xb, r.position.y + 10), int(h["entreno"]))
			if h["entrenando"]:
				var pb := Rect2(xb, r.position.y + 26, 70, 7)
				Util.panel(self, pb, Color(Datos.TINTA, 0.12), Color(0, 0, 0, 0), 3, 0)
				Util.panel(self, Rect2(pb.position, Vector2(pb.size.x * float(h["progreso"]), pb.size.y)), Color("c0392b"), Color(0, 0, 0, 0), 3, 0)
			var motivo := "" if h["entrenando"] else Aldea.puede_entrenar(e, h)
			var rb := Rect2(xb + 80, r.position.y + 14, 92, 38)
			Util.boton(self, rb, "Sacar" if h["entrenando"] else "Entrenar", rb.has_point(raton), motivo == "", 15)
			zonas.append([rb, "entrenar", int(h["id"])])
			if rb.has_point(raton) and motivo != "":
				_globo(motivo, rb)


func _pips(p: Vector2, n: int) -> void:
	for k in Aldea.NIVELES_ENTRENAMIENTO:
		draw_circle(p + Vector2(7 + k * 15, 0), 5.5, Color("c0392b") if k < n else Color(Datos.TINTA, 0.15), true, -1, true)


func _globo(txt: String, cerca: Rect2) -> void:
	var w := Util.ancho(txt, 14) + 20
	var rr := Rect2(cerca.get_center().x - w / 2, cerca.end.y + 2, w, 24)
	Util.panel(self, rr, Datos.TINTA, Datos.TINTA, 6, 0)
	Util.texto(self, rr.position + Vector2(0, 3), txt, 14, Datos.BLANCO, w)
