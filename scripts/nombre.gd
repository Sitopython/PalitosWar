# Pantalla para ponerle nombre a tu imperio antes de empezar.
extends Node2D

const Util = preload("res://scripts/util.gd")
const EscenaNieve = preload("res://scripts/escena_nieve.gd")

const MAX_LETRAS := 18

var escena: EscenaNieve
var capa: Node2D
var campo: LineEdit
var caja := Rect2(Datos.ANCHO / 2.0 - 380, 110, 760, 240)


func _ready() -> void:
	escena = EscenaNieve.new()
	escena.suelo = 590
	escena.semilla = 5
	escena.velocidad = 0       # el palito se queda quieto esperando
	escena.palito_x = 640
	add_child(escena)
	capa = Node2D.new()
	add_child(capa)
	capa.draw.connect(_dibujar_ui)

	# campo de texto para escribir el nombre
	campo = LineEdit.new()
	campo.max_length = MAX_LETRAS
	campo.placeholder_text = "Imperio Palito"
	campo.alignment = HORIZONTAL_ALIGNMENT_CENTER
	campo.position = Vector2(caja.position.x + 90, caja.position.y + 104)
	campo.size = Vector2(caja.size.x - 180, 64)
	campo.add_theme_font_override("font", Datos.fuente_negrita)
	campo.add_theme_font_size_override("font_size", 34)
	campo.add_theme_color_override("font_color", Datos.TEXTO)
	campo.add_theme_color_override("font_placeholder_color", Color(Datos.TEXTO, 0.35))
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("0e121c")
	estilo.border_color = Datos.ORO_OSCURO
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(12)
	estilo.content_margin_left = 16
	estilo.content_margin_right = 16
	var foco := estilo.duplicate() as StyleBoxFlat
	foco.border_color = Datos.ORO
	campo.add_theme_stylebox_override("normal", estilo)
	campo.add_theme_stylebox_override("focus", foco)
	campo.text_submitted.connect(_confirmar)
	add_child(campo)
	campo.grab_focus()


func _confirmar(_texto: String = "") -> void:
	var nombre := campo.text.strip_edges()
	if nombre == "":
		nombre = "Imperio Palito"
	Guardado.estado = Guardado.nuevo_estado(nombre)
	Guardado.guardar(Guardado.estado)
	get_tree().change_scene_to_file("res://escenas/juego.tscn")


func _process(_dt: float) -> void:
	capa.queue_redraw()


func _dibujar_ui() -> void:
	Util.panel(capa, caja, Color(0.07, 0.09, 0.15, 0.88), Datos.ORO_OSCURO, 20, 2, 14)
	Util.titulo_centrado(capa, caja.position.y + 30, "¿Cómo se llamará tu imperio?", 38, Datos.ORO)
	Util.centrado(capa, caja.end.y - 50, "Escribí el nombre y apretá ENTER", 18, Datos.GRIS)
