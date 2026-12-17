# Datos generales de Palitos War: pantalla, colores, fuentes, naciones,
# héroes, villanos y el árbol de mejoras de los palitos.
# Es un "autoload": se usa desde cualquier script escribiendo Datos.ALGO
extends Node

const ANCHO := 1280
const ALTO := 720
const MAPA_ANCHO := 1280         # el mapa ocupa toda la pantalla (la info aparece al seleccionar algo)
const PANEL_X := 880             # el panel de info, el derecho
const PANEL_ANCHO := 400
const MUNDO := Vector2(12000, 8000)  # tamaño del mundo en unidades
const SEMILLA_MUNDO := 1347
const ZOOM_MIN := 0.0733         # el mundo entero entra en pantalla
const ZOOM_MAX := 5.0            # bien de cerca, para ver a los palitos

# ---------------------------------------------------------------- colores
# Paleta ilustrada: pizarra oscura, dorado y pergamino.
var NEGRO := Color("12141c")
var BLANCO := Color("f4f1ea")
var GRIS := Color("8d93a3")
var ORO := Color("e0b052")
var ORO_OSCURO := Color("8a6526")
var PANEL := Color("1c2230")
var PANEL_CLARO := Color("283044")
var TEXTO := Color("ece6d6")
var TINTA := Color("2b2118")
var PERGAMINO := Color("f3ead7")
var PERGAMINO_OSCURO := Color("e2d3b3")
var ROJO := Color("c9483a")
var VERDE := Color("5aa856")

# ----------------------------------------------------------------- fuentes
# Fuentes que vienen adentro del juego (carpeta fuentes/), así se ven igual en Windows
# y en el navegador, donde no hay fuentes del sistema.
var fuente: Font
var fuente_negrita: Font
var fuente_titulo: Font


func _ready() -> void:
	var alegreya: Font = load("res://fuentes/Alegreya.ttf")
	var cinzel: Font = load("res://fuentes/Cinzel.ttf")
	fuente = _grosor(alegreya, 500)
	fuente_negrita = _grosor(alegreya, 800)
	fuente_titulo = _grosor(cinzel, 700)
	# El juego arranca en pantalla completa; para las fotos de prueba, en ventana.
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--recorrido") or a.begins_with("--foto"):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_size(Vector2i(ANCHO, ALTO))


# F11 o Alt+Enter: alternar pantalla completa / ventana, en cualquier pantalla.
func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed):
			var completa := DisplayServer.window_get_mode() >= DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if completa else DisplayServer.WINDOW_MODE_FULLSCREEN)
			get_viewport().set_input_as_handled()


func _grosor(base: Font, peso: int) -> Font:
	var f := FontVariation.new()
	f.base_font = base
	var ts := TextServerManager.get_primary_interface()
	f.variation_opentype = {ts.name_to_tag("wght"): peso}
	f.opentype_features = {ts.name_to_tag("lnum"): 1}   # números "altos" (300 y no ³⁰⁰ estilo antiguo)
	return f


# ---------------------------------------------------------------- naciones
# Las seis naciones nacidas de la caída del Gran Imperio Palitos.
# "capital" es el punto del mundo donde está su castillo.
var NACIONES := {
	"vittcity": {
		"nombre": "Vittcity",
		"color": Color("e8bd45"),
		"capital": Vector2(3000, 2500), "radio": 1300.0,
		"riqueza": 5, "ejercito": 1,
		"desc": "Dueña de las tierras más vastas del globo. Sus arcas rebosan de oro, pero sus espadas son pocas.",
	},
	"magigatasand": {
		"nombre": "Magigatasand",
		"color": Color("c94aa6"),
		"capital": Vector2(11250, 4600), "radio": 420.0,
		"riqueza": 2, "ejercito": 5,
		"desc": "Una isla perdida más allá del mar. Allí se forjan los soldados más temibles que el mundo haya visto.",
	},
	"hertrodos": {
		"nombre": "Hertrodos",
		"color": Color("4f7be0"),
		"capital": Vector2(2700, 5700), "radio": 1100.0,
		"riqueza": 3, "ejercito": 5,
		"desc": "La nación más poderosa. La guía el emperador Hertren, un genio que gana batallas antes de librarlas.",
	},
	"chochocity": {
		"nombre": "Chochocity",
		"color": Color("d4553c"),
		"capital": Vector2(8700, 2200), "radio": 850.0,
		"riqueza": 3, "ejercito": 3,
		"desc": "El rey Totín lo vigila todo. Tras las Grandes Murallas Cho nadie entra. Nadie sale.",
	},
	"desconocida1": {
		"nombre": "???",
		"color": Color("7d6a9c"),
		"capital": Vector2(6900, 6000), "radio": 950.0,
		"riqueza": 0, "ejercito": 0,
		"desc": "Nadie se atreve a hablar de esta nación.",
	},
	"desconocida2": {
		"nombre": "???",
		"color": Color("5f8585"),
		"capital": Vector2(8800, 6000), "radio": 950.0,
		"riqueza": 0, "ejercito": 0,
		"desc": "Los mapas antiguos no dicen nada de estas tierras.",
	},
}

# ------------------------------------------------------- árbol de mejoras
# Cada palito empieza como "palito" y se mejora siguiendo las flechas.
# costo: [oro, piedra]   poder: fuerza en combate
var UNIDADES := {
	"palito":      {"nombre": "Palito", "nv": 1, "de": "", "costo": [0, 0], "poder": 1, "col": 0, "fila": 0},
	"granjero1":   {"nombre": "Granjero", "nv": 1, "de": "palito", "costo": [20, 0], "poder": 1, "col": 1, "fila": 0},
	"granjero2":   {"nombre": "Granjero", "nv": 2, "de": "granjero1", "costo": [40, 10], "poder": 1, "col": 2, "fila": 0},
	"minero1":     {"nombre": "Minero", "nv": 1, "de": "palito", "costo": [20, 0], "poder": 1, "col": 1, "fila": 1},
	"minero2":     {"nombre": "Minero", "nv": 2, "de": "minero1", "costo": [40, 10], "poder": 1, "col": 2, "fila": 1},
	"guerrero":    {"nombre": "Guerrero", "nv": 1, "de": "palito", "costo": [30, 0], "poder": 3, "col": 1, "fila": 2},
	"espadachin1": {"nombre": "Espadachín", "nv": 1, "de": "guerrero", "costo": [40, 5], "poder": 5, "col": 2, "fila": 2},
	"espadachin2": {"nombre": "Espadachín", "nv": 2, "de": "espadachin1", "costo": [60, 15], "poder": 8, "col": 3, "fila": 2},
	"caballero":   {"nombre": "Caballero", "nv": 1, "de": "espadachin2", "costo": [100, 30], "poder": 14, "col": 4, "fila": 2},
	"arquero1":    {"nombre": "Arquero", "nv": 1, "de": "guerrero", "costo": [40, 0], "poder": 5, "col": 2, "fila": 3},
	"arquero2":    {"nombre": "Arquero", "nv": 2, "de": "arquero1", "costo": [60, 10], "poder": 8, "col": 3, "fila": 3},
	"arquero3":    {"nombre": "Arquero", "nv": 3, "de": "arquero2", "costo": [100, 25], "poder": 13, "col": 4, "fila": 3},
	"magia1":      {"nombre": "Aprendiz de magia", "nv": 1, "de": "guerrero", "costo": [50, 0], "poder": 5, "col": 2, "fila": 4},
	"magia2":      {"nombre": "Aprendiz de mago", "nv": 2, "de": "magia1", "costo": [80, 10], "poder": 9, "col": 3, "fila": 4},
	"mago":        {"nombre": "Mago", "nv": 1, "de": "magia2", "costo": [140, 30], "poder": 16, "col": 4, "fila": 4},
}

# ------------------------------------------------------------------ héroes
# Salen en la ruleta. "peso": más chico = más difícil que salga.
var HEROES := {
	"cian": {"nombre": "Cian", "color": Color("12a6b8"), "peso": 24, "poder": 3,
		"desc": "Pilota un mecha medieval creado por Celeste. Cambia su poder según la piedra del centro.",
		"bonus": "Según su piedra: ataque, minería, agricultura o construcción."},
	"celeste": {"nombre": "Celeste", "color": Color("3a95de"), "peso": 30, "poder": 1,
		"desc": "El genio inventor del reino. Construyó la máquina de Cian y crea armas, herramientas y artefactos.",
		"bonus": "Las mejoras cuestan 20% menos."},
	"marron": {"nombre": "Marrón", "color": Color("7a4a26"), "peso": 26, "poder": 2,
		"desc": "Explorador rapidísimo: nadie lo alcanza. Conoce todos los caminos, pero no tiene mucha fuerza.",
		"bonus": "Con Shift pega un acelerón para esquivar (próximamente)."},
	"naranja": {"nombre": "Naranja", "color": Color("ec7a14"), "peso": 18, "poder": 4,
		"desc": "El caballero más poderoso de todos. La mente maestra detrás de cada ataque.",
		"bonus": "+20% de poder militar."},
	"rojo": {"nombre": "Rojo", "color": Color("d42a2a"), "peso": 13, "poder": 6,
		"desc": "El maestro de la katana. Viene de tierras lejanas del este, viste bata blanca y nunca falla un corte.",
		"bonus": "Los espadachines y caballeros pelean el doble."},
	"verde": {"nombre": "Verde", "color": Color("2f9a3e"), "peso": 6, "poder": 8,
		"desc": "La arquera legendaria. Empezó como una simple arquera y llegó a heroína. Sus flechas de hoja nunca fallan.",
		"bonus": "Los arqueros pelean el doble."},
	"amarillo": {"nombre": "Amarillo", "color": Color("e9b818"), "peso": 9, "poder": 7,
		"desc": "Puro músculo: fuerza bruta. Entrena a los demás palitos y pelea con las manos vendadas. Habilidad especial: Talayo.",
		"bonus": "Convertir palitos en guerreros es gratis."},
	"oshi": {"nombre": "Oshi", "color": Color("1f6b3c"), "peso": 3, "poder": 9,
		"desc": "Su don es sanar. Con la energía de la naturaleza cierra las heridas de cualquier palito.",
		"bonus": "Nacen palitos nuevos el doble de rápido."},
	"maestro": {"nombre": "El Maestro", "color": Color("1f6b3c"), "peso": 1, "poder": 11,
		"desc": "El maestro de Rojo. Le enseñó el camino de la katana. Sombrero de paja, bastón y túnica blanca.",
		"bonus": "+30% de poder militar."},
}

# Las cuatro piedras del mecha de Cian.
var PIEDRAS := {
	"ataque": {"nombre": "Ataque", "color": Color("d63a3a"), "efecto": "+15% de poder militar"},
	"mineria": {"nombre": "Minería", "color": Color("d98a2b"), "efecto": "+50% de oro y piedra de los mineros"},
	"agricultura": {"nombre": "Agricultura", "color": Color("3aa54a"), "efecto": "+50% de comida"},
	"construccion": {"nombre": "Construcción", "color": Color("3a6fd6"), "efecto": "Las mejoras no gastan piedra"},
}

# ---------------------------------------------------------------- villanos
# "guarida": dónde se esconde en el mapa.
var VILLANOS := {
	"ouster": {"nombre": "Ouster", "color": Color("2f48c9"),
		"desc": "Criminal que escapó de la cárcel. Puede volverse gigante o diminuto. Su poder está al nivel del Maestro y de Oshi.",
		"guarida": Vector2(2050, 6450), "lugar": "Prisión en ruinas de Hertrodos"},
	"muneca": {"nombre": "La Muñeca", "color": Color("8e35a8"),
		"desc": "Muñeca de trapo poseída. No es un palito. La más grande invoca a muchas muñecas más.",
		"guarida": Vector2(7850, 5350), "lugar": "Casa de las muñecas, entre la niebla"},
	"cristal": {"nombre": "Gran Maestro del Cristal", "color": Color("cc3d93"),
		"desc": "Crea cristales que le sirven de escudo y los controla con su cetro de cristal rosa. El villano más fuerte: solo el Maestro está a su altura.",
		"guarida": Vector2(5900, 4100), "lugar": "Fortaleza de Cristal, en una isla del Mar Central"},
}

# Ranking de poder, del más fuerte al más débil (héroes y villanos mezclados).
# [id, es_villano, barras de 11]
var RANKING := [
	["maestro", false, 11], ["cristal", true, 10], ["oshi", false, 9], ["verde", false, 8],
	["amarillo", false, 7], ["rojo", false, 6], ["muneca", true, 5], ["naranja", false, 4],
	["cian", false, 3], ["marron", false, 2], ["celeste", false, 1],
]

const COSTO_RULETA := 1500   # un héroe vale como 20 soldados
const REEMBOLSO_REPETIDO := 75


func nombre_de(id: String) -> String:
	if HEROES.has(id):
		return HEROES[id]["nombre"]
	if VILLANOS.has(id):
		return VILLANOS[id]["nombre"]
	return id


func color_de(id: String) -> Color:
	if HEROES.has(id):
		return HEROES[id]["color"]
	if VILLANOS.has(id):
		return VILLANOS[id]["color"]
	return NEGRO
