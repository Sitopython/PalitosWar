# Cinemática de inicio: un palito camina por un bosque nevado mientras
# se narra la caída del Gran Imperio Palitos.
extends Node2D

const Util = preload("res://scripts/util.gd")
const EscenaNieve = preload("res://scripts/escena_nieve.gd")
const Figuras = preload("res://scripts/figuras.gd")

const VELOCIDAD_TEXTO := 40.0   # letras por segundo
const BARRA_ARRIBA := 54
const BARRA_ABAJO := 540

var paginas := []   # [título o "", texto, color del título]
var escena: EscenaNieve
var capa: Node2D
var pagina := 0
var t_pagina := 0.0
var t := 0.0
var final := false   # mostrando el cartel del título
var marco: Node2D
var retrato: Node2D
var borde: Node2D
var hablando_ahora := false
const CENTRO_RETRATO := Vector2(128, BARRA_ABAJO + 76)
const RADIO_RETRATO := 74.0
var t_final := 0.0


func _ready() -> void:
	var N: Dictionary = Datos.NACIONES
	paginas = [
		["", "Soy Rojo, espadachín del viejo imperio. Sentate cerca del fuego, que esta historia la viví en carne propia.", Color.WHITE],
		["", "Dicen que antes del invierno eterno, el mundo tenía un solo nombre...", Color.WHITE],
		["EL GRAN IMPERIO PALITOS", "Bajo una misma bandera, sus pueblos vivían en armonía. La prosperidad parecía no tener fin.", Color("e8dcae")],
		["", "Pero la civilización avanzó demasiado rápido. Las ciudades desbordaron sus murallas, y el pan dejó de alcanzar para todos.", Color.WHITE],
		["", "La sobrepoblación sembró la discordia. Hermanos se volvieron rivales... y una noche de nieve, el imperio se quebró.", Color.WHITE],
		["", "De sus ruinas nacieron seis naciones.", Color.WHITE],
		["VITTCITY", "Dueña de las tierras más vastas del globo. Sus arcas rebosan de oro... pero sus espadas son pocas.", N["vittcity"]["color"]],
		["MAGIGATASAND", "Una isla perdida más allá del mar, donde se forjan los soldados más temibles que el mundo haya conocido.", N["magigatasand"]["color"]],
		["HERTRODOS", "En el suroeste se alza la nación más poderosa. Su emperador, Hertren, gana las batallas antes de que comiencen.", N["hertrodos"]["color"]],
		["CHOCHOCITY", "Tras las Grandes Murallas Cho, el rey Totín lo vigila todo. Nadie entra. Nadie sale.", N["chochocity"]["color"]],
		["", "De las otras dos naciones... nadie se atreve a hablar.", Color.WHITE],
		["", "Y en las sombras, viejos enemigos despiertan: un preso que escapó, una muñeca que no debería moverse... y un rey de cristal.", Color.WHITE],
		["", "Hoy, entre la nieve, un nuevo nombre está por escribirse en la historia.", Color.WHITE],
		["", "El tuyo.", Color.WHITE],
	]
	escena = EscenaNieve.new()
	escena.suelo = 470
	escena.semilla = 11
	escena.velocidad = 60
	escena.palito_x = 420
	add_child(escena)
	capa = Node2D.new()
	add_child(capa)
	capa.draw.connect(_dibujar_ui)
	# retrato de Rojo: el marco recorta al dibujo que tiene adentro
	marco = Node2D.new()
	marco.z_index = 1
	marco.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	add_child(marco)
	marco.draw.connect(_dibujar_marco)
	retrato = Node2D.new()
	marco.add_child(retrato)
	retrato.draw.connect(_dibujar_retrato)
	borde = Node2D.new()
	borde.z_index = 2
	add_child(borde)
	borde.draw.connect(_dibujar_borde)


func _letras() -> int:
	return int(t_pagina * VELOCIDAD_TEXTO)


func _terminar() -> void:
	get_tree().change_scene_to_file("res://escenas/nombre.tscn")


func _avanzar() -> void:
	if final:
		_terminar()
	elif _letras() < paginas[pagina][1].length():
		t_pagina = 999.0   # mostrar todo de golpe
	elif pagina + 1 < paginas.size():
		pagina += 1
		t_pagina = 0.0
	else:
		final = true


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			_terminar()
		elif e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_avanzar()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_avanzar()


func _process(dt: float) -> void:
	t += dt
	t_pagina += dt
	if final:
		t_final += dt
		if t_final > 6.0:
			_terminar()
	capa.queue_redraw()
	# el retrato aparece con el fundido y se va cuando sale el título
	var alfa := clampf(t / 2.5, 0.0, 1.0)
	for n: Node2D in [marco, borde]:
		n.visible = not final
		n.modulate.a = alfa
		n.queue_redraw()
	retrato.queue_redraw()


# Rojo, el narrador: un medallón a la izquierda de la caja de texto, con Rojo
# de medio cuerpo (el círculo recorta lo que sobra). Mientras habla se mueve y su aura late.
func _retrato_rojo(hablando: bool) -> void:
	hablando_ahora = hablando


func _dibujar_marco() -> void:
	marco.draw_circle(CENTRO_RETRATO, RADIO_RETRATO, Color("2a1418"), true, -1, true)


func _dibujar_retrato() -> void:
	var c := CENTRO_RETRATO
	retrato.draw_circle(c + Vector2(0, 30), RADIO_RETRATO * 0.9, Color(0.6, 0.12, 0.1, 0.45), true, -1, true)
	var salto := absf(sin(t * 11.0)) * 3.0 if hablando_ahora else 0.0
	Figuras.dibujar(retrato, "rojo", c + Vector2(-8, 92 - salto), 2.0, t)


func _dibujar_borde() -> void:
	var c := CENTRO_RETRATO
	var r := RADIO_RETRATO
	Util.brillo(borde, c, r * 1.45, Color("d92b2b"), 0.25 + (0.15 * sin(t * 9.0) if hablando_ahora else 0.0))
	borde.draw_arc(c, r, 0, TAU, 64, Datos.ORO, 3.0, true)
	borde.draw_arc(c, r + 5, 0, TAU, 64, Datos.ORO_OSCURO, 1.5, true)
	# cartel con el nombre
	var cartel := Rect2(c.x - 46, c.y + r - 10, 92, 28)
	Util.panel(borde, cartel, Color("8e1d1d"), Datos.ORO, 8, 2)
	Util.titulo_centrado(borde, cartel.position.y + 2, "ROJO", 20, Datos.BLANCO, c.x)


func _dibujar_ui() -> void:
	var W := Datos.ANCHO
	var A := Datos.ALTO
	# barras de cine con borde suave
	Util.degradado(capa, Rect2(0, 0, W, BARRA_ARRIBA), Color(0, 0, 0, 1), Color(0, 0, 0, 0.85))
	Util.degradado(capa, Rect2(0, BARRA_ABAJO - 40, W, 40), Color(0, 0, 0, 0), Color(0.02, 0.02, 0.05, 0.9))
	capa.draw_rect(Rect2(0, BARRA_ABAJO, W, A - BARRA_ABAJO), Color(0.02, 0.02, 0.05, 0.94))
	capa.draw_line(Vector2(240, BARRA_ABAJO), Vector2(W - 240, BARRA_ABAJO), Color(Datos.ORO, 0.5), 1.5, true)
	# fundido de entrada
	if t < 2.5:
		capa.draw_rect(Rect2(0, 0, W, A), Color(0, 0, 0, 1.0 - t / 2.5))

	if final:
		capa.draw_rect(Rect2(0, 0, W, A), Color(0, 0, 0, minf(0.92, t_final * 0.63)))
		if t_final > 1.2:
			var alfa := minf(1.0, (t_final - 1.2) * 1.5)
			Util.titulo_centrado(capa, 240, "PALITOS WAR", 110, Color(Datos.ORO, alfa))
			Util.centrado(capa, 384, "La Era de la División", 30, Color(Datos.TEXTO, alfa))
		return

	var titulo: String = paginas[pagina][0]
	var cuerpo: String = paginas[pagina][1]
	var hablando := _letras() < cuerpo.length()
	_retrato_rojo(hablando)
	var cx := 250.0 + (W - 250 - 70) / 2.0   # el texto va a la derecha del retrato
	var y := BARRA_ABAJO + 20.0
	if titulo != "":
		Util.titulo_centrado(capa, y, titulo, 38, paginas[pagina][2], cx)
		y += 52
	else:
		y += 16
	var visible := cuerpo.substr(0, _letras())
	for linea in Util.envolver(visible, W - 360, 27):
		Util.centrado(capa, y, linea, 27, Datos.TEXTO, cx)
		y += 34
	if not hablando and int(t * 2) % 2 == 0:
		Util.texto(capa, Vector2(W - 110, A - 36), "ENTER ›", 18, Datos.ORO, -1, true)
	Util.texto(capa, Vector2(22, 16), "ESC: saltar", 16, Datos.GRIS)
