# Menú principal: Nuevo juego, Continuar y Salir.
extends Node2D

const Util = preload("res://scripts/util.gd")
const EscenaNieve = preload("res://scripts/escena_nieve.gd")

var escena: EscenaNieve
var capa: Node2D            # capa de interfaz, encima del bosque
var partida: Dictionary = {}
var opciones := ["Nuevo juego", "Continuar", "Salir"]
var sel := 0
var rects: Array[Rect2] = []
var t := 0.0


func _ready() -> void:
	escena = EscenaNieve.new()
	escena.suelo = 590
	escena.semilla = 3
	escena.luna = Vector2(1110, 110)
	escena.velocidad = 35
	add_child(escena)
	capa = Node2D.new()
	add_child(capa)
	capa.draw.connect(_dibujar_ui)
	partida = Guardado.cargar()
	sel = 1 if not partida.is_empty() else 0


func _habilitada(i: int) -> bool:
	return not (opciones[i] == "Continuar" and partida.is_empty())


func _mover(d: int) -> void:
	for i in opciones.size():
		sel = posmod(sel + d, opciones.size())
		if _habilitada(sel):
			return


func _elegir() -> void:
	match opciones[sel]:
		"Nuevo juego":
			get_tree().change_scene_to_file("res://escenas/cinematica.tscn")
		"Continuar":
			if not partida.is_empty():
				Guardado.estado = partida
				get_tree().change_scene_to_file("res://escenas/juego.tscn")
		"Salir":
			get_tree().quit()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_UP, KEY_W:
				_mover(-1)
			KEY_DOWN, KEY_S:
				_mover(1)
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				_elegir()
	elif e is InputEventMouseMotion or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		for i in rects.size():
			if rects[i].has_point(e.position) and _habilitada(i):
				sel = i
				if e is InputEventMouseButton:
					_elegir()


func _process(dt: float) -> void:
	t += dt
	capa.queue_redraw()


func _dibujar_ui() -> void:
	Util.brillo(capa, Vector2(640, 150), 330, Datos.ORO, 0.25)
	Util.titulo_centrado(capa, 70, "PALITOS WAR", 104, Datos.ORO, 640, 10)
	Util.centrado(capa, 196, "La Era de la División", 30, Datos.TEXTO, 640, false, 6)
	var caja := Rect2(Datos.ANCHO / 2.0 - 210, 270, 420, 250)
	Util.panel(capa, caja, Color(0.07, 0.09, 0.15, 0.82), Datos.ORO_OSCURO, 18, 2, 12)
	rects.clear()
	var y := 296.0
	for i in opciones.size():
		var r := Rect2(caja.position.x + 30, y, caja.size.x - 60, 58)
		Util.boton(capa, r, opciones[i], i == sel, _habilitada(i), 28)
		rects.append(r)
		y += 72
	if not partida.is_empty():
		Util.centrado(capa, 540, "Partida guardada: %s  ·  Día %d" % [partida["nombre_imperio"], partida["dia"]],
				18, Datos.BLANCO, 640, false, 5)
	Util.centrado(capa, Datos.ALTO - 40, "W/S o flechas para elegir  ·  ENTER para aceptar", 16, Datos.GRIS, 640, false, 4)
