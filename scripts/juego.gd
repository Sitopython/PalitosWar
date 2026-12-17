# Pantalla principal: el mapa ilustrado del mundo a la izquierda y el panel de tu imperio a la derecha.
extends Node2D

const Util = preload("res://scripts/util.gd")
const Figuras = preload("res://scripts/figuras.gd")
const Imperio = preload("res://scripts/imperio.gd")
const Mundo = preload("res://scripts/mundo.gd")
const PalitoMapa = preload("res://scripts/palito_mapa.gd")
const Pantallas = preload("res://scripts/pantallas.gd")
const Aldea = preload("res://scripts/aldea.gd")
const Edificios = preload("res://scripts/edificios.gd")
const Sonido = preload("res://scripts/sonido.gd")
const Recursos = preload("res://scripts/barra_recursos.gd")

# barra de botones de abajo: [acción, nombre, tecla, con candado]
const BARRA := [["construir", "Construir", "B", false], ["aldea", "Mi aldea", "H", false], ["palitos", "Palitos", "P", false],
		["comercio", "Comercio", "C", false], ["heroes", "Aliados", "2", true], ["arbol", "Mejoras", "1", true],
		["villanos", "Villanos", "4", true], ["ranking", "Ranking", "5", true], ["ajustes", "Ajustes", "O", false],
		["ayuda", "Ayuda", "F1", false]]
const BOTON := 66.0
const COLOR_MIO := Color("e2b347")     # la bufanda de tus palitos
const COLOR_TERRITORIO := Color("5ec8f2")
# Los temas que explica Celeste (se van tachando).
const TEMAS := ["Moverte por el mapa", "Tu Ayuntamiento", "Guardar tu oro", "Tu primer campo", "Hacer un granjero", "Cómo ganar oro",
		"Casas", "Guerreros", "Lo que falta", "Ajustes"]
# Lo que te explica Celeste: [texto, qué resaltar, qué tenés que hacer para seguir, tema]
# Resaltar: un botón de la barra, "carta:<edificio>" (en el menú Construir), "oficio:<oficio>"
# (en la caja de tu palito) o "".
# Para seguir: "" (clic o ESPACIO), "menu" (abrir Construir), "elegir:<edificio>" (su carta),
# "poner:<edificio>" (ponerlo en el mapa), "elegir_palito" y "oficio:<oficio>".
const TUTORIAL := [
	["¡Hola! Soy Celeste, el inventor del reino. Encontré este lugar tranquilo, lejos de los reinos, para que fundes tu aldea.", "", "", 0],
	["Mientras te explico, el juego queda en pausa. Movete con W A S D o las flechas, y acercate o alejate con la rueda del ratón (o Q y E).", "", "", 0],
	["Lo primero es tu Ayuntamiento: va a ser el centro de tu aldea, y ahí viven tus dos primeros palitos. Tocá el martillo de Construir.", "construir", "menu", 1],
	["Elegí el Ayuntamiento.", "carta:ayuntamiento", "elegir:ayuntamiento", 1],
	["Ahora hacé clic adentro del círculo dorado para levantarlo.", "", "poner:ayuntamiento", 1],
	["¡Ya tenés Ayuntamiento! Ahora necesitás dónde guardar tu oro. Tocá otra vez Construir.", "construir", "menu", 2],
	["Elegí el Contenedor de oro. ¡El primero es gratis!", "carta:contenedor", "elegir:contenedor", 2],
	["Ponelo cerca del Ayuntamiento. Aguanta hasta 1000 de oro: cuando se llena, no entra más. Mejorado aguanta 2000.", "", "poner:contenedor", 2],
	["Ahora, la comida. Tocá Construir.", "construir", "menu", 3],
	["Elegí el Campo.", "carta:campo", "elegir:campo", 3],
	["Hacé clic cerca del Ayuntamiento, adentro del círculo dorado, para sembrarlo.", "", "poner:campo", 3],
	["¡Muy bien! Ahora hacé clic en uno de tus palitos (los que tienen la bufanda dorada).", "", "elegir_palito", 4],
	["Estos son sus oficios. Tocá Granjero: va a trabajar en tu campo.", "oficio:granjero", "oficio:granjero", 4],
	["Ojo: el oro no aparece solo por esperar. Se gana de tres maneras: vendiendo trigo, con una Mina y ganando guerras.", "", "", 5],
	["El campo da solo trigo, nunca oro. Con trigo nacen palitos nuevos, y el que sobra lo vendés en Comercio: sale un carrito y el pueblo te paga en oro. Los más lejanos pagan más.", "comercio", "", 5],
	["La Minita, en Construir, sí saca oro. Transformá un palito en minero y va a sacar mucho más, y también piedra.", "construir", "", 5],
	["Cada Casa le da lugar a un palito, y cuando nace uno se muda a la que tenga lugar. Mejorada es de piedra y aguanta a 4.", "construir", "", 6],
	["Con el Ayuntamiento en nivel 1 podés tener 3 casas. Mejorarlo es carísimo, pero lo podés pagar de a poco: tocalo y andá poniendo oro.", "construir", "", 6],
	["En Palitos ves a todos los tuyos. Tocá uno que no tenga oficio y elegí en qué transformarlo: guerrero, granjero o minero.", "palitos", "", 7],
	["Con guerreros atacás pueblos chicos: tocá una aldea en el mapa y después Atacar. Gana más fácil el lado que suma más poder.", "", "", 7],
	["Si ganás, te llevás la mitad de su oro, y además madera y trigo. Si perdés, ellos se llevan la mitad del tuyo.", "", "", 7],
	["Y cuidado: muy de vez en cuando, algún pueblo te va a atacar a vos. Tené guerreros entrenados.", "", "", 7],
	["Lo que tiene candado todavía no está listo: Aliados, Mejoras, Villanos y Ranking.", "heroes", "", 8],
	["En Ajustes elegís el volumen del sonido, la calidad de los gráficos y si querés ver tu territorio en celeste de lejos.", "ajustes", "", 9],
	["¡Eso es todo! F5 guarda la partida. Si te olvidás de algo, tocá Ayuda y te lo vuelvo a explicar. ¡Suerte!", "ayuda", "", 9],
]
const PASO_PALITO := 11      # elegir un palito para hacerlo granjero
const VOLUMENES := ["Apagado", "Bajo", "Medio", "Alto"]
const CALIDADES := [["Baja", "Solo colores en el terreno, sin texturas. Para compus lentas."],
		["Estándar", "Como se ve normalmente."],
		["Ultra", "Casas y árboles con más detalle, y palitos mejor animados."]]

const VELOCIDAD_CAMARA := 620.0   # pixeles de pantalla por segundo
const SEGUNDOS_POR_HORA := 3.0   # cada hora del reloj tu imperio cobra lo que produce
const AUTOGUARDADO := 120.0       # segundos
const ESTACIONES := ["Invierno", "Primavera", "Verano", "Otoño"]
const OPCIONES_PAUSA := ["Seguir jugando", "Guardar partida", "Guardar y volver al menú", "Guardar y salir"]
const CAJA_INFO := Rect2(Datos.ANCHO - 404, 96, 390, 210)   # aparece solo cuando elegís algo (crece si hace falta)
const ZOOM_PALITOS := 1.6         # recién bien de cerca se ven los palitos caminando
const ESCALA_PALITO := 0.45
const ZOOM_PUEBLOS := 0.95        # desde acá se leen los nombres de los pueblos chicos

var estado: Dictionary
var mundo: Mundo
var cam := Vector2.ZERO           # centro de la cámara, en unidades del mundo
var zoom := Datos.ZOOM_MIN
var zoom_obj := Datos.ZOOM_MIN
var politica := false
var reloj_hora := 0.0
var reloj_auto := 0.0
var seleccion := {}               # lo que elegiste con un clic: {tipo, id}
var noche := 0.0                  # 0 = pleno día, 1 = noche cerrada
var aviso := ""
var t_aviso := 0.0
var pausa := false
var pausa_sel := 0
var palitos: Array[PalitoMapa] = []
var cargando := true
var t := 0.0
var raton := Vector2.ZERO
var zonas_botones := []
var rects_pausa: Array[Rect2] = []
var rng := RandomNumberGenerator.new()
var turno_palitos := 0           # para mover de a tandas a los palitos lejanos

# tu aldea
var aldea := Vector2.ZERO
var mis_palitos := {}             # id del habitante -> PalitoMapa
var menu_construir := false
var colocando := ""               # el edificio que estás por poner ("" = ninguno)
var motivo_colocar := ""
var tutorial := -1                # página de Celeste (-1 = no está hablando)
var rect_tutorial := Rect2()
var rect_saltar := Rect2()
var zonas_construir := []         # [Rect2, tipo]
var precalentando := false
var casas_antes := 0              # para saber cuándo pusiste la casa del tutorial
var ajustes_abierto := false
var zonas_ajustes := []           # [Rect2, acción, dato]
var rect_cerrar_info := Rect2()
var caja_info := CAJA_INFO
var zonas_info := []              # botones de la caja de información: [Rect2, acción, dato]
var comercio_abierto := false
var zonas_comercio := []          # [Rect2, acción, dato]
var clientes := []                # los pueblos a los que les vendés comida
var sonido: Sonido
var t_pelea := 0.0                # para animar la batalla
var zonas_recursos := []          # [Rect2, qué es] de la barra de arriba

# nodos
var vista: Control                # recorta el mapa a su rectángulo
var capa_mundo: Node2D            # se mueve y escala con la cámara
var tex_mini: ImageTexture
var tex_mini_pol: ImageTexture
var capa_dinamica: Node2D
var capa_noche: Node2D            # tiñe el mapa según la hora (multiplica)
var capa_luces: Node2D            # ventanas encendidas de noche (suma luz)
var capa_ui: Node2D
var pantallas: Pantallas


func _ready() -> void:
	estado = Guardado.estado
	if estado.is_empty():   # por si se abre esta escena directo desde el editor
		estado = Guardado.nuevo_estado("Imperio Palito")
		Guardado.estado = estado
	capa_ui = Node2D.new()
	capa_ui.z_index = 10
	add_child(capa_ui)
	capa_ui.draw.connect(_dibujar_ui)
	pantallas = Pantallas.new()
	pantallas.juego = self
	add_child(pantallas)
	capa_ui.queue_redraw()
	# mostrar "Forjando el mundo..." antes de generar (tarda unos segundos)
	await get_tree().process_frame
	await get_tree().process_frame
	mundo = Mundo.new(int(estado["semilla"]))
	# tu aldea: en una partida nueva, un lugar al azar lejos de pueblos, montañas, reinos y agua
	var nueva: bool = estado["aldea"].is_empty()
	if nueva:
		var azar := RandomNumberGenerator.new()
		azar.randomize()
		var lugar := mundo.lugar_para_aldea(azar)
		estado["aldea"] = [lugar.x, lugar.y]
		estado["camara"] = [lugar.x, lugar.y + 40]
		estado["zoom"] = 2.0
	for ed in estado["edificios"]:   # el centro de la aldea es el Ayuntamiento
		if ed["tipo"] == "ayuntamiento":
			estado["aldea"] = [ed["x"], ed["y"]]
	aldea = Aldea.pos_aldea(estado)
	mundo.despejar(aldea, 200.0)
	for ed in estado["edificios"]:
		mundo.despejar(Aldea.pos_de(ed), Aldea.EDIFICIOS[ed["tipo"]]["radio"] * 1.3 + 24.0)
	mundo.armar()
	_armar_mapa()
	var azar2 := RandomNumberGenerator.new()
	azar2.randomize()
	Aldea.migrar(estado, azar2)
	if estado.get("rehacer_prosperidad", false):
		Aldea.rehacer_prosperidad(estado, azar2)
		estado.erase("rehacer_prosperidad")
	Aldea.asignar_casas(estado)
	_aplicar_calidad()
	sonido = Sonido.new()
	add_child(sonido)
	sonido.volumen = Sonido.VOLUMENES[int(Guardado.ajustes["volumen"])]
	cam =Vector2(estado["camara"][0], estado["camara"][1])
	zoom = float(estado["zoom"])
	zoom_obj = zoom
	politica = bool(estado["vista_politica"])
	mundo.set_politica(politica)
	rng.seed = int(estado["semilla"])
	# palitos: unos cuantos en cada capital y algunos en cada pueblo
	for id: String in Datos.NACIONES:
		var cap: Vector2 = Datos.NACIONES[id]["capital"]
		var radio: float = mundo.muralla_radio * 0.9 if id == "chochocity" else 320.0
		for i in 12:
			palitos.append(PalitoMapa.new(id, cap + Vector2(0, 60), radio, mundo, rng))
	for i_pu in mundo.pueblos.size():
		var pu: Dictionary = mundo.pueblos[i_pu]
		for i in int(pu["tam"]) + 1:
			palitos.append(PalitoMapa.new(pu["nacion"], pu["pos"] + Vector2(0, 30), 180.0 + pu["tam"] * 40.0, mundo, rng))
		# sus guerreros hacen guardia cerca de las casas
		var n_guardia := mini(4, (Imperio.guerreros_de(estado, i_pu, pu) + 2) / 3)
		for i in n_guardia:
			var g := PalitoMapa.new(pu["nacion"], pu["pos"] + Vector2(0, 10), 70.0, mundo, rng)
			g.ropa["oficio"] = "soldado"
			g.ropa["tela"] = Datos.NACIONES[pu["nacion"]]["color"].darkened(0.1) if pu["nacion"] != "" else Color("6b6258")
			g.ropa["pueblo"] = i_pu
			palitos.append(g)
	tex_mini = ImageTexture.create_from_image(mundo.mini_normal)
	tex_mini_pol = ImageTexture.create_from_image(mundo.mini_politico)
	_sincronizar_mis_palitos()
	await _precalentar()
	_limitar_camara()
	cargando = false
	if not bool(estado["tutorial_visto"]):
		_empezar_tutorial()
	_recorrido_de_capturas()


func _aplicar_calidad() -> void:
	var q := int(Guardado.ajustes["calidad"])
	mundo.set_calidad(q)
	Figuras.ultra = q == 2


# Antes de mostrar el mapa, lo dibuja una vez de lejos, a media distancia y de cerca (tapado por
# la pantalla de carga). Así la placa de video prepara todo de entrada y la cámara no se traba
# la primera vez que aparecen los árboles o los palitos.
func _precalentar() -> void:
	precalentando = true
	var cam0 := cam
	var zoom0 := zoom_obj
	for z in [Datos.ZOOM_MIN, 0.32, 0.8, 2.4]:
		cam = aldea
		zoom = z
		zoom_obj = z
		_actualizar_vista()
		for i in 2:
			await get_tree().process_frame
	cam = cam0
	zoom = zoom0
	zoom_obj = zoom0
	precalentando = false


func _armar_mapa() -> void:
	vista = Control.new()
	vista.position = Vector2.ZERO
	vista.size = Vector2(Datos.MAPA_ANCHO, Datos.ALTO)
	vista.clip_contents = true
	vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vista)
	move_child(vista, 0)
	capa_mundo = Node2D.new()
	vista.add_child(capa_mundo)
	capa_mundo.add_child(mundo)
	capa_dinamica = Node2D.new()
	capa_mundo.add_child(capa_dinamica)
	capa_dinamica.draw.connect(_dibujar_dinamica)
	# día y noche: un velo que multiplica los colores y, encima, las luces que suman
	capa_noche = Node2D.new()
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	capa_noche.material = mul
	vista.add_child(capa_noche)
	capa_noche.draw.connect(_dibujar_noche)
	capa_luces = Node2D.new()
	var suma := CanvasItemMaterial.new()
	suma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	capa_luces.material = suma
	vista.add_child(capa_luces)
	capa_luces.draw.connect(_dibujar_luces)


# ------------------------------------------------------------ utilidades
# Rectángulo del mundo que se ve en pantalla.
func _vista() -> Rect2:
	var tam := Vector2(Datos.MAPA_ANCHO, Datos.ALTO) / zoom
	return Rect2(cam - tam / 2, tam)


func _limitar_camara() -> void:
	var tam := _vista().size
	var m: Vector2 = Datos.MUNDO
	cam.x = m.x / 2 if tam.x >= m.x else clampf(cam.x, tam.x / 2, m.x - tam.x / 2)
	cam.y = m.y / 2 if tam.y >= m.y else clampf(cam.y, tam.y / 2, m.y - tam.y / 2)


func _avisar(txt: String) -> void:
	aviso = txt
	t_aviso = 2.8


func _estado_actual() -> Dictionary:
	estado["camara"] = [cam.x, cam.y]
	estado["zoom"] = zoom_obj
	estado["vista_politica"] = politica
	return estado


func guardar(texto_aviso: String = "Partida guardada") -> void:
	Guardado.guardar(_estado_actual())
	_avisar(texto_aviso)


func _cambiar_zoom(pasos: float) -> void:
	zoom_obj = clampf(zoom_obj * pow(1.25, pasos), Datos.ZOOM_MIN, Datos.ZOOM_MAX)


# Llevar la cámara a la guarida de un villano (desde la pantalla de Villanos).
func ir_a(villano: String) -> void:
	cam = Datos.VILLANOS[villano]["guarida"]
	zoom_obj = 1.1
	seleccion = {"tipo": "villano", "id": villano}
	_limitar_camara()
	_avisar(Datos.VILLANOS[villano]["lugar"])


func _mundo_en_pantalla(p: Vector2) -> Vector2:
	return (p - _vista().position) * zoom


# guardar también al cerrar la ventana
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not cargando:
		Guardado.guardar(_estado_actual())


# --------------------------------------------------------------- entrada
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouse:
		raton = e.position
	if cargando:
		return
	if pantallas.abierta != "":
		pantallas.entrada(e)
		return
	if pausa:
		_entrada_pausa(e)
		return
	if ajustes_abierto:
		_entrada_ajustes(e)
		return
	if comercio_abierto:
		_entrada_comercio(e)
		return
	if tutorial >= 0:
		_entrada_tutorial(e)
		return
	if colocando != "" and _entrada_colocar(e):
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT \
			and not seleccion.is_empty() and rect_cerrar_info.has_point(e.position):
		seleccion = {}
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not seleccion.is_empty():
		for z in zonas_info:
			if z[0].has_point(e.position):
				_accion_info(z[1], z[2])
				return
	if menu_construir and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for z in zonas_construir:
			if z[0].has_point(e.position):
				_elegir_edificio(z[1])
				return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				if menu_construir:
					menu_construir = false
				else:
					pausa = true
					pausa_sel = 0
			KEY_B:
				_boton("construir")
			KEY_H:
				_boton("aldea")
			KEY_P:
				_boton("palitos")
			KEY_F1:
				_boton("ayuda")
			KEY_O:
				_boton("ajustes")
			KEY_C:
				_boton("comercio")
			KEY_E, KEY_PLUS, KEY_KP_ADD, KEY_EQUAL:
				_cambiar_zoom(1)
			KEY_Q, KEY_MINUS, KEY_KP_SUBTRACT:
				_cambiar_zoom(-1)
			KEY_TAB:
				politica = not politica
				mundo.set_politica(politica)
			KEY_F5:
				guardar()
			KEY_1, KEY_4, KEY_5:
				_boton(["arbol", "", "", "villanos", "ranking"][e.keycode - KEY_1])
			KEY_2:
				_boton("heroes")
			KEY_3:
				_boton("heroes")   # la Ruleta también espera a que estén los héroes
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cambiar_zoom(1.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cambiar_zoom(-1.0)
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			seleccion = {}
			menu_construir = false
		elif e.button_index == MOUSE_BUTTON_LEFT:
			for z in zonas_botones:
				if z[0].has_point(e.position):
					_boton(z[1])
					return
			if menu_construir:
				menu_construir = false
				return
			if not seleccion.is_empty() and caja_info.has_point(e.position):
				return
			_seleccionar(e.position)


# Un botón de la barra de abajo.
func _boton(cual: String) -> void:
	for b in BARRA:
		if b[0] == cual and b[3]:
			_avisar("%s todavía no está disponible: próximamente" % b[1])
			return
	match cual:
		"construir":
			menu_construir = not menu_construir
			colocando = ""
		"aldea":
			ir_a_aldea()
		"ayuda":
			menu_construir = false
			_empezar_tutorial()
		"ajustes":
			menu_construir = false
			ajustes_abierto = true
		"comercio":
			menu_construir = false
			comercio_abierto = true
		_:
			menu_construir = false
			pantallas.abrir(cual)


# Que cada uno de tus palitos tenga su figura en el mapa, con la ropa de su oficio,
# y que los que entrenan vayan a la Sala de entrenamiento.
func _sincronizar_mis_palitos() -> void:
	var sala := Vector2.INF
	for ed in estado["edificios"]:
		if ed["tipo"] == "entrenamiento":
			sala = Aldea.pos_de(ed)
	# los que murieron en una batalla
	var vivos := {}
	for h in estado["habitantes"]:
		vivos[int(h["id"])] = true
	for id in mis_palitos.keys():
		if not vivos.has(id):
			palitos.erase(mis_palitos[id])
			mis_palitos.erase(id)
			if seleccion.get("tipo", "") == "palito" and int(seleccion["id"]) == id:
				seleccion = {}
	var en_batalla := Vector2.INF
	if not estado["batalla"].is_empty():
		en_batalla = mundo.pueblos[int(estado["batalla"]["pueblo"])]["pos"]
	for h in estado["habitantes"]:
		var id := int(h["id"])
		if not mis_palitos.has(id):
			var nuevo := PalitoMapa.new("", aldea + Vector2(rng.randf_range(-40, 40), rng.randf_range(10, 40)), 240.0, mundo, rng)
			mis_palitos[id] = nuevo
			palitos.append(nuevo)
		var pm: PalitoMapa = mis_palitos[id]
		var linea := Aldea.linea(str(h["oficio"]))
		var oficio: String = {"guerrero": "soldado", "granjero": "campesino", "minero": "minero"}.get(linea, "")
		if pm.ropa.get("de", "-") != str(h["oficio"]):
			pm.ropa["oficio"] = oficio
			pm.ropa["de"] = str(h["oficio"])
			pm.ropa["tela"] = Color("b8322a") if oficio == "soldado" else pm.ropa["tela"]
		pm.ropa["bufanda"] = COLOR_MIO
		# los guerreros que están peleando se dibujan en la pelea, no paseando
		pm.ropa["oculto"] = linea == "guerrero" and (en_batalla != Vector2.INF or not estado["ataque"].is_empty())
		if h["entrenando"] and sala != Vector2.INF:
			pm.mudar(sala + Vector2(0, -4), 40.0)
		else:
			pm.mudar(aldea + Vector2(0, 20), 240.0)


func _palito_elegido() -> PalitoMapa:
	match seleccion.get("tipo", ""):
		"palito":
			return mis_palitos.get(int(seleccion["id"]), null)
		"npc":
			var i := int(seleccion["id"])
			return palitos[i] if i < palitos.size() else null
	return null


# Los palitos de los pueblos también tienen nombre (siempre el mismo para cada uno).
func _nombre_npc(i: int) -> String:
	return Aldea.NOMBRES[(i * 7919 + int(estado["semilla"])) % Aldea.NOMBRES.size()]


func ir_a_aldea() -> void:
	cam = aldea + Vector2(0, 30)
	zoom_obj = maxf(zoom_obj, 2.0)
	seleccion = _sel_ayuntamiento()
	_limitar_camara()


# La selección del Ayuntamiento (o nada, si todavía no lo construiste).
func _sel_ayuntamiento() -> Dictionary:
	for i in estado["edificios"].size():
		if estado["edificios"][i]["tipo"] == "ayuntamiento":
			return {"tipo": "edificio", "id": i}
	return {}


func _elegir_edificio(tipo: String) -> void:
	var motivo := Aldea.puede_elegir(estado, tipo)
	if motivo != "":
		_avisar("%s: %s" % [Aldea.EDIFICIOS[tipo]["nombre"], motivo.to_lower()])
		return
	menu_construir = false
	colocando = tipo
	if cam.distance_to(aldea) > Aldea.RADIO_ALDEA or zoom_obj < 0.8:
		cam = aldea + Vector2(0, 30)
		zoom_obj = maxf(zoom_obj, 1.1)
	_avisar("Hacé clic adentro del círculo dorado para construir · clic derecho: cancelar")


func _raton_en_mundo() -> Vector2:
	return _vista().position + raton / zoom


# Mientras elegís dónde poner un edificio. Devuelve true si usó el evento.
func _entrada_colocar(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		colocando = ""
		return true
	if not (e is InputEventMouseButton and e.pressed):
		return false
	if e.button_index == MOUSE_BUTTON_RIGHT:
		colocando = ""
		return true
	if e.button_index != MOUSE_BUTTON_LEFT or e.position.x >= Datos.MAPA_ANCHO:
		return false
	var p := _raton_en_mundo()
	var motivo := Aldea.puede_construir(estado, colocando, p, mundo)
	if motivo != "":
		_avisar(motivo)
		return true
	Aldea.construir(estado, colocando, p)
	mundo.quitar_arboles(p, Aldea.EDIFICIOS[colocando]["radio"] * 1.3 + 24.0)
	sonido.martillar()
	if colocando == "ayuntamiento":
		aldea = Aldea.pos_aldea(estado)
		clientes = []
	_avisar("¡Construiste %s!" % Aldea.EDIFICIOS[colocando]["nombre"].to_lower())
	if not Input.is_key_pressed(KEY_SHIFT):   # con Shift seguís construyendo el mismo
		colocando = ""
	return true


func _empezar_tutorial() -> void:
	tutorial = 0
	menu_construir = false
	colocando = ""
	seleccion = {}


# Mientras habla Celeste el juego está en pausa y solo funciona lo que te está mostrando.
func _entrada_tutorial(e: InputEvent) -> void:
	var paso: Array = TUTORIAL[tutorial]
	var espera: String = paso[2]
	# acercarse y alejarse siempre se puede
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_cambiar_zoom(1.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			_saltar_tutorial()
			return
		if e.keycode in [KEY_E, KEY_PLUS, KEY_KP_ADD, KEY_EQUAL]:
			_cambiar_zoom(1)
		elif e.keycode in [KEY_Q, KEY_MINUS, KEY_KP_SUBTRACT]:
			_cambiar_zoom(-1)
		elif espera == "" and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_siguiente_paso()
		elif espera == "menu" and e.keycode == KEY_B:
			menu_construir = true
			_siguiente_paso()
		return
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		if espera.begins_with("poner:") and e is InputEventMouseButton:
			_entrada_colocar(e)   # clic derecho: cancelar
		return
	if rect_saltar.has_point(e.position):
		_saltar_tutorial()
		return
	if espera.begins_with("elegir:"):
		var tipo := espera.substr(7)
		for z in zonas_construir:
			if z[1] == tipo and z[0].has_point(e.position):
				casas_antes = Aldea.contar(estado, tipo)
				_elegir_edificio(tipo)
				if colocando == tipo:
					_siguiente_paso()
		return
	if espera.begins_with("poner:"):
		var tipo := espera.substr(6)
		if rect_tutorial.has_point(e.position):
			return
		_entrada_colocar(e)
		if Aldea.contar(estado, tipo) > casas_antes:
			colocando = ""
			_siguiente_paso()
		return
	if espera.begins_with("oficio:"):
		for z in zonas_info:
			if z[0].has_point(e.position) and z[1] == "jurar" and z[2] == espera.substr(7):
				_accion_info(z[1], z[2])
				var h := Aldea.buscar(estado, int(seleccion.get("id", -1)))
				if not h.is_empty() and str(h["oficio"]) != "palito":
					_siguiente_paso()
		return
	match espera:
		"":
			_siguiente_paso()
		"menu":
			if _boton_en(e.position) == "construir":
				menu_construir = true
				_siguiente_paso()
		"elegir_palito":
			if rect_tutorial.has_point(e.position):
				return
			_seleccionar(e.position)
			if seleccion.get("tipo", "") != "palito":
				seleccion = {}
			elif str(Aldea.buscar(estado, int(seleccion["id"]))["oficio"]) != "palito":
				seleccion = {}
				_avisar("Ese palito ya tiene oficio: elegí otro")
			else:
				_siguiente_paso()


func _boton_en(p: Vector2) -> String:
	for z in zonas_botones:
		if z[0].has_point(p):
			return z[1]
	return ""


func _siguiente_paso() -> void:
	tutorial += 1
	# si ya tenés el edificio que te iba a hacer construir, se saltea esa parte
	while tutorial + 1 < TUTORIAL.size() and TUTORIAL[tutorial][2] == "menu" and TUTORIAL[tutorial + 1][2].begins_with("elegir:") \
			and Aldea.contar(estado, TUTORIAL[tutorial + 1][2].substr(7)) > 0:
		tutorial += 3
	if tutorial >= TUTORIAL.size():
		_fin_tutorial()
		return
	if tutorial == PASO_PALITO:
		# te acerca a un palito sin oficio; si no queda ninguno, salta lo del granjero
		var libre: PalitoMapa = null
		for h in estado["habitantes"]:
			if str(h["oficio"]) == "palito" and mis_palitos.has(int(h["id"])):
				libre = mis_palitos[int(h["id"])]
				break
		if libre == null:
			tutorial = PASO_PALITO + 2
		else:
			cam = libre.pos + Vector2(0, -30)
			zoom_obj = 2.6
			seleccion = {}


# Si te salteás el tutorial, lo básico aparece solo (cuesta lo mismo que si lo ponías vos).
func _saltar_tutorial() -> void:
	var primera_vez := not bool(estado["tutorial_visto"])
	_fin_tutorial()
	colocando = ""
	seleccion = {}
	if not primera_vez:
		return
	var puestos := PackedStringArray()
	for tipo in ["ayuntamiento", "contenedor", "campo"]:
		if Aldea.contar(estado, tipo) == 0 and _poner_solo(tipo):
			puestos.append({"ayuntamiento": "el Ayuntamiento", "contenedor": "el Contenedor", "campo": "un Campo"}[tipo])
	if not puestos.is_empty():
		sonido.martillar()
		var ultimo := puestos[puestos.size() - 1]
		puestos.remove_at(puestos.size() - 1)
		_avisar("Ya te puse " + (", ".join(puestos) + " y " if not puestos.is_empty() else "") + ultimo)
		t_aviso = 6.0
		ir_a_aldea()
		seleccion = {}


# Busca el lugar libre más cercano al centro de la aldea y construye ahí.
func _poner_solo(tipo: String) -> bool:
	for i in 1500:
		var d := i * 0.28
		var p := aldea + Vector2.from_angle(i * 2.4) * Vector2(d, d * 0.8)
		if Aldea.puede_ubicar(estado, tipo, p, mundo) != "":
			continue
		Aldea.construir(estado, tipo, p)
		mundo.quitar_arboles(p, Aldea.EDIFICIOS[tipo]["radio"] * 1.3 + 24.0)
		if tipo == "ayuntamiento":
			aldea = Aldea.pos_aldea(estado)
			clientes = []
		return true
	return false


func _fin_tutorial() -> void:
	tutorial = -1
	menu_construir = false
	estado["tutorial_visto"] = true


# --------------------------------------------------------------- ajustes
func _entrada_ajustes(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE, KEY_O]:
		ajustes_abierto = false
		return
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	for z in zonas_ajustes:
		if not z[0].has_point(e.position):
			continue
		match z[1]:
			"cerrar":
				ajustes_abierto = false
			"territorio":
				Guardado.ajustes["territorio"] = not bool(Guardado.ajustes["territorio"])
				Guardado.guardar_ajustes()
			"volumen":
				Guardado.ajustes["volumen"] = int(z[2])
				Guardado.guardar_ajustes()
				sonido.volumen = Sonido.VOLUMENES[int(z[2])]
			"calidad":
				if int(Guardado.ajustes["calidad"]) != int(z[2]):
					Guardado.ajustes["calidad"] = int(z[2])
					Guardado.guardar_ajustes()
					_aplicar_calidad()
					_avisar("Calidad: " + CALIDADES[z[2]][0])
		return


# Un botón de la caja de información.
func _accion_info(accion: String, dato) -> void:
	match accion:
		"jurar":
			var h := Aldea.buscar(estado, int(seleccion.get("id", -1)))
			if h.is_empty():
				return
			var motivo := Aldea.puede_jurar(estado, h, dato)
			if motivo != "":
				_avisar(motivo)
				return
			Aldea.jurar(estado, h, dato)
			_sincronizar_mis_palitos()
			_avisar("¡%s ahora es %s!" % [h["nombre"], dato])
		"mejorar":
			var ed: Dictionary = estado["edificios"][int(dato)]
			var motivo := Aldea.puede_mejorar(estado, ed)
			if motivo != "":
				_avisar(motivo)
				return
			var subio := Aldea.mejorar(estado, ed)
			sonido.martillar()
			if subio:
				_avisar("¡%s subió a nivel %d!" % [Aldea.EDIFICIOS[ed["tipo"]]["nombre"], int(ed["nivel"])])
			else:
				_avisar("Pusiste oro en la mejora: faltan %d" % Aldea.falta_oro(ed))
		"atacar":
			var pu: Dictionary = mundo.pueblos[int(dato)]
			var motivo := Imperio.puede_atacar(estado, int(dato), pu)
			if motivo != "":
				_avisar(motivo)
				return
			Imperio.atacar(estado, int(dato))
			_sincronizar_mis_palitos()
			_avisar("¡Tus guerreros marchan hacia %s!" % pu["nombre"])
		"vender":
			comercio_abierto = true
		"aviso":
			_avisar(str(dato))


# --------------------------------------------------------------- comercio
# Los pueblos a los que les podés vender: los más cercanos a los que se llega por tierra.
func _clientes() -> Array:
	if not clientes.is_empty():
		return clientes
	var lista := []
	for i in mundo.pueblos.size():
		var pu: Dictionary = mundo.pueblos[i]
		if pu["nacion"].begins_with("desconocida"):
			continue
		lista.append([aldea.distance_to(pu["pos"]), i])
	lista.sort_custom(func(a, b): return a[0] < b[0])
	var elegidos := []
	for par in lista:
		var pu: Dictionary = mundo.pueblos[par[1]]
		var por_tierra := true
		for k in range(1, 24):
			if not mundo.en_tierra(aldea.lerp(pu["pos"], k / 24.0)):
				por_tierra = false
				break
		if por_tierra:
			elegidos.append(par[1])
		if elegidos.size() >= 6:
			break
	clientes = elegidos
	return elegidos


func _entrada_comercio(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE, KEY_C]:
		comercio_abierto = false
		return
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	for z in zonas_comercio:
		if not z[0].has_point(e.position):
			continue
		match z[1]:
			"cerrar":
				comercio_abierto = false
			"vender":
				var i_pu: int = z[2][0]
				var cant: int = z[2][1] if z[2][1] > 0 else int(estado["comida"])
				var motivo := Imperio.puede_vender(estado, cant)
				if motivo != "":
					_avisar(motivo)
					return
				var pu: Dictionary = mundo.pueblos[i_pu]
				Imperio.vender(estado, i_pu, pu, aldea, cant)
				_avisar("Salió un carrito con %d de comida hacia %s" % [cant, pu["nombre"]])
			"ver":
				comercio_abierto = false
				cam = mundo.pueblos[z[2]]["pos"]
				zoom_obj = maxf(zoom_obj, 1.2)
				seleccion = {"tipo": "pueblo", "id": z[2]}
		return


# Clic en el mapa: elegir un villano, un pueblo, una capital o una nación.
func _seleccionar(m: Vector2) -> void:
	var p := _vista().position + m / zoom
	var tolerancia := 16.0 / zoom   # unos 16 pixeles de pantalla
	# un palito (de cerca): primero los tuyos
	if zoom >= ZOOM_PALITOS:
		var mejor := -1
		var mejor_d := 16.0
		for i in palitos.size():
			var d := p.distance_to(palitos[i].pos + Vector2(0, -12))
			if d < mejor_d - (4.0 if palitos[i].nacion == "" else 0.0):
				mejor_d = d
				mejor = i
		if mejor >= 0:
			var pm: PalitoMapa = palitos[mejor]
			for id in mis_palitos:
				if mis_palitos[id] == pm:
					seleccion = {"tipo": "palito", "id": id}
					return
			seleccion = {"tipo": "npc", "id": mejor}
			return
	# lo que construiste
	var edificios: Array = estado["edificios"]
	for i in edificios.size():
		var ed: Dictionary = edificios[i]
		var r: float = Aldea.EDIFICIOS[ed["tipo"]]["radio"]
		if p.distance_to(Aldea.pos_de(ed) + Vector2(0, -r * 0.5)) < maxf(r, tolerancia):
			seleccion = {"tipo": "edificio", "id": i}
			if ed["tipo"] == "entrenamiento":
				pantallas.abrir("entrenamiento")
			return
	if zoom < 0.5 and p.distance_to(aldea) < maxf(Aldea.RADIO_ALDEA, 40.0 / zoom) and not _sel_ayuntamiento().is_empty():
		seleccion = _sel_ayuntamiento()
		return
	for id in Datos.VILLANOS:
		if p.distance_to(Datos.VILLANOS[id]["guarida"] + Vector2(0, -25)) < maxf(55.0, tolerancia):
			seleccion = {"tipo": "villano", "id": id}
			return
	for id in Datos.NACIONES:
		if p.distance_to(Datos.NACIONES[id]["capital"] + Vector2(0, -35)) < maxf(60.0, tolerancia):
			seleccion = {"tipo": "nacion", "id": id}
			return
	if zoom >= Mundo.ZOOM_OBJETOS:
		var i := mundo.pueblo_en(p + Vector2(0, -6), maxf(30.0, tolerancia))
		if i >= 0:
			seleccion = {"tipo": "pueblo", "id": i}
			return
	var nacion := mundo.nacion_en(p)
	if nacion != "":
		seleccion = {"tipo": "nacion", "id": nacion}
	elif mundo.en_tierra(p):
		seleccion = {"tipo": "lugar", "id": mundo.terreno_en(p)}
	else:
		seleccion = {}


func _entrada_pausa(e: InputEvent) -> void:
	var elegir := false
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				pausa = false
			KEY_UP, KEY_W:
				pausa_sel = posmod(pausa_sel - 1, OPCIONES_PAUSA.size())
			KEY_DOWN, KEY_S:
				pausa_sel = posmod(pausa_sel + 1, OPCIONES_PAUSA.size())
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
				elegir = true
	elif e is InputEventMouse:
		for i in rects_pausa.size():
			if rects_pausa[i].has_point(e.position):
				pausa_sel = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					elegir = true
	if not elegir:
		return
	match pausa_sel:
		0:
			pausa = false
		1:
			guardar()
			pausa = false
		2:
			guardar()
			get_tree().change_scene_to_file("res://escenas/menu.tscn")
		3:
			guardar()
			get_tree().quit()


# ------------------------------------------------------------ actualizar
func _process(dt: float) -> void:
	t += dt
	capa_ui.queue_redraw()
	if cargando:
		return
	t_aviso = maxf(0.0, t_aviso - dt)
	var activo := not pausa and pantallas.abierta == "" and not ajustes_abierto
	if tutorial >= 0 and TUTORIAL[tutorial][2].begins_with("poner:") and colocando == "":
		tutorial -= 2   # cancelaste: de nuevo al martillo
	if tutorial >= 0 and TUTORIAL[tutorial][2].begins_with("oficio:") and seleccion.get("tipo", "") != "palito":
		tutorial = PASO_PALITO   # cerraste la caja del palito: elegí otra vez
	if activo:
		var dir := Vector2.ZERO
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			dir.x += 1
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			dir.x -= 1
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			dir.y += 1
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			dir.y -= 1
		if dir != Vector2.ZERO:
			var rapido := 2.2 if Input.is_key_pressed(KEY_SHIFT) else 1.0
			cam += dir.normalized() * VELOCIDAD_CAMARA * rapido / zoom * dt
	if not pausa and tutorial < 0 and not ajustes_abierto:   # mientras habla Celeste, todo quieto
		_sincronizar_mis_palitos()
		_mover_palitos(dt)
		estado["tiempo_jugado"] = float(estado["tiempo_jugado"]) + dt
		# el reloj avanza suave; cada hora entera se cobra la producción
		var hora := float(estado["hora"]) + dt / SEGUNDOS_POR_HORA
		reloj_hora += dt
		if reloj_hora >= SEGUNDOS_POR_HORA:
			reloj_hora -= SEGUNDOS_POR_HORA
			var msg := Imperio.pasar_dia(estado, rng)
			_sincronizar_mis_palitos()
			if msg != "":
				_avisar(msg)
		var cobro := Imperio.cobrar_envios(estado, mundo.pueblos)
		if cobro != "":
			_avisar(cobro)
		if not estado["batalla"].is_empty() and Imperio.ahora(estado) >= float(estado["batalla"]["fin"]):
			_terminar_batalla()
		if not estado["ataque"].is_empty() and Imperio.ahora(estado) >= float(estado["ataque"]["fin"]):
			var pa: Dictionary = mundo.pueblos[int(estado["ataque"]["pueblo"])]
			var ra := Imperio.resolver_ataque(estado, pa, rng)
			_sincronizar_mis_palitos()
			var caidos_a := "" if ra["muertos"].is_empty() else " · cayeron: " + ", ".join(PackedStringArray(ra["muertos"]))
			if ra["gano"]:
				_avisar("¡Echaste a los de %s! %s%s" % [pa["nombre"], Imperio.texto_premio(ra["premio"]), caidos_a])
			else:
				_avisar("%s te ganó: se llevaron %d de oro y la mitad de tu comida%s" % [pa["nombre"], ra["perdido"], caidos_a])
			t_aviso = 7.0
		if hora >= 24.0:
			hora -= 24.0
			estado["dia"] = int(estado["dia"]) + 1
			# muy de vez en cuando, un pueblo vecino te ataca
			var quien := Imperio.quien_ataca(estado, _clientes(), mundo.pueblos, rng)
			if quien >= 0 and not _sel_ayuntamiento().is_empty():
				Imperio.empezar_ataque(estado, quien)
				_sincronizar_mis_palitos()
				_avisar("¡%s te ataca! Tus guerreros defienden la aldea" % mundo.pueblos[quien]["nombre"])
				t_aviso = 6.0
		estado["hora"] = hora
		reloj_auto += dt
		if reloj_auto >= AUTOGUARDADO:
			reloj_auto = 0.0
			guardar("Autoguardado")

	# zoom suave y cámara: el mundo se desplaza y escala
	zoom = lerpf(zoom, zoom_obj, 1.0 - exp(-10.0 * dt))
	Edificios.llenado = clampf(float(estado["oro"]) / Aldea.capacidad_oro(estado), 0.0, 1.0)
	_actualizar_vista()
	_actualizar_sonido()


# Los palitos que se ven caminan en cada cuadro; los que están lejos de la cámara, uno de cada
# cuatro por cuadro (con el paso cuatro veces más largo). No se nota y ahorra mucho en el navegador.
func _mover_palitos(dt: float) -> void:
	var r := _vista().grow(250)
	turno_palitos = (turno_palitos + 1) % 4
	for i in palitos.size():
		var p := palitos[i]
		if r.has_point(p.pos):
			p.actualizar(dt)
		elif i % 4 == turno_palitos:
			p.actualizar(dt * 4.0)


func _terminar_batalla() -> void:
	var pu: Dictionary = mundo.pueblos[int(estado["batalla"]["pueblo"])]
	var r := Imperio.resolver_batalla(estado, pu, rng)
	_sincronizar_mis_palitos()
	var caidos := ""
	if not r["muertos"].is_empty():
		caidos = " · cayeron: " + ", ".join(PackedStringArray(r["muertos"]))
	if r["gano"]:
		_avisar("¡Conquistaste %s! %s%s" % [pu["nombre"], Imperio.texto_premio(r["premio"]), caidos])
	else:
		_avisar("Perdiste en %s: se llevaron %d de oro%s" % [pu["nombre"], r["perdido"], caidos])
	t_aviso = 6.0


# Lo que se escucha depende de la hora, de cuánta agua hay cerca de la cámara y de si hay una pelea.
func _actualizar_sonido() -> void:
	if sonido == null:
		return
	sonido.dia = 1.0 - noche
	var agua := 0.0
	if zoom >= 0.6:
		var v := _vista()
		for k in 9:
			var p := v.position + v.size * Vector2(0.2 + 0.3 * (k % 3), 0.2 + 0.3 * (k / 3))
			if not mundo.en_tierra(p) or mundo.terreno_en(p) == "Playa":
				agua += 1.0 / 9.0
		agua = minf(1.0, agua * 1.6)
		# un río cerca del centro también suena
		var c := cam
		for r in mundo.rios:
			var pts: PackedVector2Array = r
			for i in range(0, pts.size(), 4):
				if pts[i].distance_squared_to(c) < 200.0 * 200.0:
					agua = maxf(agua, 0.6)
					break
	sonido.agua = agua * clampf((zoom - 0.6) * 2.0, 0.0, 1.0)
	var pelea := 0.0
	if not pausa:
		if not estado["batalla"].is_empty():
			var p: Vector2 = mundo.pueblos[int(estado["batalla"]["pueblo"])]["pos"]
			pelea = 1.0 if _vista().grow(100).has_point(p) else 0.25
		if not estado["ataque"].is_empty():
			pelea = maxf(pelea, 1.0 if _vista().grow(100).has_point(aldea) else 0.5)
	sonido.hora = float(estado["hora"])
	sonido.bosque = 1.0 if zoom >= 0.8 and mundo.en_bosque(cam) else 0.3
	sonido.pelea = pelea


func _actualizar_vista() -> void:
	_limitar_camara()
	capa_mundo.scale = Vector2(zoom, zoom)
	capa_mundo.position = Vector2(Datos.MAPA_ANCHO, Datos.ALTO) / 2 - cam * zoom
	mundo.aplicar_zoom(zoom, zoom >= ZOOM_PALITOS)
	mundo.set_seleccion(seleccion["id"] if seleccion.get("tipo", "") == "nacion" else "")
	capa_dinamica.queue_redraw()
	capa_luces.scale = capa_mundo.scale
	capa_luces.position = capa_mundo.position
	noche = _oscuridad(float(estado["hora"]))
	capa_noche.queue_redraw()
	capa_luces.queue_redraw()


# ---------------------------------------------------------------- dibujo
func _dibujar_dinamica() -> void:
	var ci := capa_dinamica
	# los personajes solo se ven bien de cerca
	if zoom >= ZOOM_PALITOS:
		_dibujar_de_cerca(ci)
	elif zoom >= Mundo.ZOOM_OBJETOS:
		for c in _cosas_de_la_aldea():
			_dibujar_cosa(ci, c)
	if colocando != "":
		_dibujar_colocando(ci)
	_dibujar_carritos(ci)
	_dibujar_batalla(ci)
	_dibujar_seleccion(ci)
	# en el tutorial, tus palitos sin oficio laten para que los encuentres
	if tutorial >= 0 and TUTORIAL[tutorial][2] == "elegir_palito":
		var latido := 0.5 + 0.5 * sin(t * 6.0)
		for h in estado["habitantes"]:
			if str(h["oficio"]) == "palito" and mis_palitos.has(int(h["id"])):
				var pm: PalitoMapa = mis_palitos[int(h["id"])]
				ci.draw_set_transform(pm.pos, 0, Vector2(1, 0.45))
				ci.draw_arc(Vector2.ZERO, 13 + latido * 4, 0, TAU, 28, Color(1, 0.85, 0.3, 0.9), 2.5 / zoom, true)
				ci.draw_set_transform(Vector2.ZERO)
				ci.draw_colored_polygon(PackedVector2Array([pm.pos + Vector2(-6, -44 - latido * 5), pm.pos + Vector2(6, -44 - latido * 5),
						pm.pos + Vector2(0, -34 - latido * 5)]), Color(1, 0.85, 0.3))


# Los carritos con comida que van hacia los pueblos.
func _dibujar_carritos(ci: CanvasItem) -> void:
	if zoom < 0.25:
		return
	var ahora := Imperio.ahora(estado)
	var e := clampf(1.0 / zoom, 1.0, 3.0)
	for env in estado["envios"]:
		var destino: Vector2 = mundo.pueblos[int(env["pueblo"])]["pos"]
		var k := clampf((ahora - float(env["salida"])) / maxf(0.1, float(env["llegada"]) - float(env["salida"])), 0.0, 1.0)
		var p := aldea.lerp(destino, k)
		if not _vista().grow(60).has_point(p):
			continue
		var mira := signf(destino.x - aldea.x) if destino.x != aldea.x else 1.0
		var tumbo := sin(t * 8.0) * 0.6
		ci.draw_set_transform(p, 0, Vector2(e * mira, e))
		ci.draw_set_transform(p + Vector2(3, 2) * e, 0, Vector2(e * 1.2, e * 0.4))
		ci.draw_circle(Vector2.ZERO, 9, Color(0, 0, 0, 0.18), true, -1, true)
		ci.draw_set_transform(p, 0, Vector2(e * mira, e))
		ci.draw_line(Vector2(6, -5), Vector2(14, -2), Color("6b4423"), 1.5, true)   # vara
		ci.draw_rect(Rect2(-9, -9 + tumbo, 16, 6), Color("9b6a3c"))
		ci.draw_rect(Rect2(-9, -9 + tumbo, 16, 6), Color("4a2f18"), false, 1.0)
		for s in [-6.0, -1.0, 3.5]:   # bolsas de trigo
			ci.draw_circle(Vector2(s, -11 + tumbo), 3.2, Color("e7c66a"), true, -1, true)
		for x in [-5.0, 4.0]:
			ci.draw_circle(Vector2(x, -2), 3.0, Color("3b2a1e"), true, -1, true)
			ci.draw_circle(Vector2(x, -2), 1.2, Color("b08a5a"), true, -1, true)
		# el burrito que tira
		ci.draw_rect(Rect2(13, -9, 9, 5), Color("8d8278"))
		ci.draw_circle(Vector2(23, -10), 2.6, Color("8d8278"), true, -1, true)
		ci.draw_line(Vector2(22, -12), Vector2(21, -16), Color("6e645a"), 1.2, true)
		for x in [14.0, 20.0]:
			ci.draw_line(Vector2(x, -4), Vector2(x + sin(t * 10 + x) * 1.5, 0), Color("6e645a"), 1.3, true)
		ci.draw_set_transform(Vector2.ZERO)


# La batalla: polvo, espadas que brillan y palitos peleando en el pueblo que atacaste.
func _dibujar_batalla(ci: CanvasItem) -> void:
	if zoom < 0.3:
		return
	if not estado["ataque"].is_empty():   # te atacan: la pelea es en tu aldea
		var i_a := int(estado["ataque"]["pueblo"])
		var pa: Dictionary = mundo.pueblos[i_a]
		_dibujar_pelea(ci, aldea + Vector2(0, 70), Aldea.guerreros(estado).size(), maxi(2, Imperio.guerreros_de(estado, i_a, pa)),
				_tela_de(pa), i_a + 7)
	if estado["batalla"].is_empty():
		return
	var i_pu := int(estado["batalla"]["pueblo"])
	var pu: Dictionary = mundo.pueblos[i_pu]
	_dibujar_pelea(ci, pu["pos"] + Vector2(0, 30), Aldea.guerreros(estado).size(), Imperio.guerreros_de(estado, i_pu, pu),
			_tela_de(pu), i_pu)


func _tela_de(pu: Dictionary) -> Color:
	return Datos.NACIONES[pu["nacion"]]["color"].darkened(0.1) if pu["nacion"] != "" else Color("6b6258")


# Una pelea: cada guerrero tuyo contra uno de ellos, en duelos separados. Los que sobran esperan atrás.
func _dibujar_pelea(ci: CanvasItem, centro: Vector2, n_mios: int, n_ellos: int, tela_ellos: Color, semilla: int) -> void:
	var c := centro
	if not _vista().grow(200).has_point(c):
		return
	var r := RandomNumberGenerator.new()
	r.seed = semilla
	var duelos := mini(mini(n_mios, n_ellos), 9)
	var mio := {"oficio": "soldado", "tela": Color("b8322a"), "tela2": Color("b8322a"), "mira": 1.0, "bufanda": COLOR_MIO}
	var otro := {"oficio": "soldado", "tela": tela_ellos, "tela2": tela_ellos, "mira": -1.0}
	var cerca := zoom >= 1.0
	for k in duelos:
		# los duelos, en una grilla con espacio entre cada uno
		var fila := k / 3
		var q := c + Vector2((k % 3 - 1) * 46.0 + (fila % 2) * 18.0, fila * 30.0 - 20.0) + Vector2(r.randf_range(-5, 5), r.randf_range(-4, 4))
		var ritmo := t * (5.0 + r.randf() * 2.0) + k * 1.9
		var golpe := sin(ritmo)
		ci.draw_set_transform(q + Vector2(0, 1), 0, Vector2(1, 0.35))
		ci.draw_circle(Vector2.ZERO, 16, Color(0.78, 0.7, 0.55, 0.25), true, -1, true)   # polvo bajo los pies
		ci.draw_set_transform(Vector2.ZERO)
		if cerca:
			var avance := maxf(0.0, golpe) * 3.0
			var retro := maxf(0.0, -golpe) * 3.0
			Figuras.palito_mapa(ci, q + Vector2(-12 + avance - retro * 0.5, 0), ESCALA_PALITO, COLOR_MIO, ritmo, absf(golpe) > 0.3, mio)
			Figuras.palito_mapa(ci, q + Vector2(12 - retro + avance * 0.5, 0), ESCALA_PALITO, tela_ellos, ritmo + 1.0, absf(golpe) > 0.3, otro)
		if absf(golpe) > 0.85:   # chispas cuando chocan las espadas
			var ch := q + Vector2(0, -14)
			for a in 5:
				var d := Vector2.from_angle(TAU * a / 5.0 + k) * (3.0 + absf(golpe) * 4.0)
				ci.draw_line(ch, ch + d, Color(1, 0.95, 0.6, 0.9), 1.2 / maxf(zoom, 0.5), true)
	if cerca:   # los que sobran, esperando su turno
		var filas := (duelos + 2) / 3
		for k in mini(n_mios - duelos, 6):
			Figuras.palito_mapa(ci, c + Vector2(-80 - (k % 3) * 12, -10 + (k / 3) * 18 + filas * 6), ESCALA_PALITO, COLOR_MIO, t, false, mio)
		for k in mini(n_ellos - duelos, 6):
			var o2 := otro.duplicate()
			Figuras.palito_mapa(ci, c + Vector2(80 + (k % 3) * 12, -10 + (k / 3) * 18 + filas * 6), ESCALA_PALITO, tela_ellos, t, false, o2)
	if zoom < 1.0:   # de lejos: dos espadas cruzadas encima del pueblo
		var s := clampf(1.0 / zoom, 1.0, 3.0)
		var top := c + Vector2(0, -40) * s
		ci.draw_line(top + Vector2(-10, -10) * s, top + Vector2(10, 10) * s, Color("e8ecf2"), 3.0 * s, true)
		ci.draw_line(top + Vector2(10, -10) * s, top + Vector2(-10, 10) * s, Color("e8ecf2"), 3.0 * s, true)
		ci.draw_line(top + Vector2(-6, 2) * s, top + Vector2(-2, 6) * s, Color("8a5a2a"), 3.0 * s, true)
		ci.draw_line(top + Vector2(6, 2) * s, top + Vector2(2, 6) * s, Color("8a5a2a"), 3.0 * s, true)


# Lo que construiste, ordenado de arriba hacia abajo: [y, tipo, posición, nivel].
# Sin Ayuntamiento, una estaca con bandera marca dónde va a estar tu aldea.
func _cosas_de_la_aldea() -> Array:
	var lista := []
	if Aldea.contar(estado, "ayuntamiento") == 0:
		lista.append([aldea.y, "estaca", aldea, 1])
	for ed in estado["edificios"]:
		var p := Aldea.pos_de(ed)
		lista.append([p.y - (40.0 if ed["tipo"] == "campo" else 0.0), ed["tipo"], p, int(ed["nivel"])])   # los campos, abajo de todo
	lista.sort_custom(func(a, b): return a[0] < b[0])
	return lista


func _dibujar_cosa(ci: CanvasItem, c: Array) -> void:
	if c[1] != "estaca":
		Edificios.dibujar(ci, c[1], c[2], c[3], t)
		return
	# la estaca con una banderita que flamea
	var p: Vector2 = c[2]
	ci.draw_line(p, p + Vector2(0, -26), Color("6b4423"), 2.0, true)
	var ola := sin(t * 4.0) * 1.5
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -26), p + Vector2(13, -22 + ola), p + Vector2(0, -17)]), COLOR_MIO)
	ci.draw_set_transform(p + Vector2(0, 1), 0, Vector2(1, 0.4))
	ci.draw_circle(Vector2.ZERO, 5, Color(0, 0, 0, 0.2), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)


# El edificio que estás por poner, verde si se puede y rojo si no.
func _dibujar_colocando(ci: CanvasItem) -> void:
	var g := 2.0 / zoom
	var pts := PackedVector2Array()
	for i in 97:
		pts.append(aldea + Vector2.from_angle(TAU * i / 96.0) * Aldea.RADIO_ALDEA)
	ci.draw_polyline(pts, Color(1, 0.9, 0.5, 0.55), g, true)
	var p := _raton_en_mundo()
	motivo_colocar = Aldea.puede_construir(estado, colocando, p, mundo)
	var ok := motivo_colocar == ""
	var r: float = Aldea.EDIFICIOS[colocando]["radio"]
	ci.draw_set_transform(p, 0, Vector2(1, 0.55))
	ci.draw_circle(Vector2.ZERO, r + 6, Color(0.3, 0.9, 0.35, 0.3) if ok else Color(0.95, 0.25, 0.2, 0.3), true, -1, true)
	ci.draw_arc(Vector2.ZERO, r + 6, 0, TAU, 40, Color(0.3, 0.9, 0.35, 0.9) if ok else Color(0.95, 0.25, 0.2, 0.9), g, true)
	ci.draw_set_transform(Vector2.ZERO)
	Edificios.dibujar(ci, colocando, p, 1, t)


# De cerca se dibuja todo junto y ordenado de arriba hacia abajo: así un palito
# que camina detrás de un árbol queda tapado por el árbol, y uno de adelante lo tapa.
func _dibujar_de_cerca(ci: CanvasItem) -> void:
	var v := _vista().grow(80)
	for malla in mundo.detalles_en(v):
		ci.draw_mesh(malla, null)
	var cosas := []   # [y, tipo, dato]: 0 objeto del mundo, 1 palito, 3 muñeca, 4 tu aldea
	for ob in mundo.objetos_en(v.grow(60)):
		cosas.append([ob[0], 0, ob])
	if v.grow(120).has_point(aldea):
		for c in _cosas_de_la_aldea():
			cosas.append([c[0], 4, c])
	var peleando := [-1, -1]   # los guardias de los pueblos que están peleando
	if not estado["batalla"].is_empty():
		peleando[0] = int(estado["batalla"]["pueblo"])
	if not estado["ataque"].is_empty():
		peleando[1] = int(estado["ataque"]["pueblo"])
	for p in palitos:
		if v.has_point(p.pos) and not p.ropa.get("oculto", false) and not (int(p.ropa.get("pueblo", -2)) in peleando):
			cosas.append([p.pos.y, 1, p])
	var muneca: Vector2 = Datos.VILLANOS["muneca"]["guarida"] + Vector2(40, 6)
	if v.has_point(muneca):
		cosas.append([muneca.y, 3, muneca])
	cosas.sort_custom(func(a, b): return a[0] < b[0])
	for c in cosas:
		match c[1]:
			0:
				mundo.dibujar_objeto(ci, c[2])
			1:
				var p: PalitoMapa = c[2]
				var col: Color = Datos.NACIONES[p.nacion]["color"] if p.nacion != "" else p.ropa.get("bufanda", Color("8d8a80"))
				Figuras.palito_mapa(ci, p.pos, ESCALA_PALITO, col, p.fase, p.caminando(), p.ropa)
			3:
				Figuras.dibujar(ci, "muneca", c[2], 0.42, t)
			4:
				_dibujar_cosa(ci, c[2])


# Contorno que late alrededor de lo que elegiste con un clic.
func _dibujar_seleccion(ci: CanvasItem) -> void:
	if seleccion.is_empty():
		return
	var latido := 0.55 + 0.45 * sin(t * 4.0)
	var grosor := 3.0 / zoom
	match seleccion["tipo"]:
		"palito", "npc":
			var pm := _palito_elegido()
			if pm != null:
				ci.draw_set_transform(pm.pos, 0, Vector2(1, 0.45))
				ci.draw_arc(Vector2.ZERO, 11, 0, TAU, 28, Color(1, 0.95, 0.75, latido), grosor * 0.8, true)
				ci.draw_set_transform(Vector2.ZERO)
				ci.draw_colored_polygon(PackedVector2Array([pm.pos + Vector2(-4, -34), pm.pos + Vector2(4, -34), pm.pos + Vector2(0, -28)]),
						Color(1, 0.9, 0.5, latido))
		"pueblo":
			# el contorno de las naciones lo pinta el shader del suelo
			var pu: Dictionary = mundo.pueblos[seleccion["id"]]
			var c: Vector2 = pu["pos"] + Vector2(0, -8)
			ci.draw_arc(c, maxf(34.0 + pu["tam"] * 9.0, 14.0 / zoom), 0, TAU, 40, Color(1, 0.95, 0.75, latido), grosor, true)
		"villano":
			var id: String = seleccion["id"]
			var c: Vector2 = Datos.VILLANOS[id]["guarida"] + Vector2(0, -22)
			ci.draw_arc(c, 60, 0, TAU, 48, Color(Datos.VILLANOS[id]["color"].lightened(0.5), latido), grosor, true)
		"edificio":
			var ed: Dictionary = estado["edificios"][seleccion["id"]]
			var p := Aldea.pos_de(ed)
			var r: float = Aldea.EDIFICIOS[ed["tipo"]]["radio"] + 8.0
			ci.draw_set_transform(p + Vector2(0, -2), 0, Vector2(1, 0.55))
			ci.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(1, 0.95, 0.75, latido), grosor * 1.6, true)
			ci.draw_set_transform(Vector2.ZERO)


# 0 de día, 1 de noche cerrada, según la hora (amanece a las 6, anochece a las 20).
func _oscuridad(hora: float) -> float:
	var sol := cos((hora - 13.0) / 24.0 * TAU)
	return clampf((0.05 - sol) / 0.45, 0.0, 1.0)


func _tinte(hora: float) -> Color:
	var sol := cos((hora - 13.0) / 24.0 * TAU)
	var ocaso := clampf(1.0 - absf(sol + 0.05) / 0.3, 0.0, 1.0)
	return Color.WHITE.lerp(Color(1.0, 0.72, 0.52), ocaso * 0.7).lerp(Color(0.2, 0.25, 0.5), _oscuridad(hora))


func _dibujar_noche() -> void:
	capa_noche.draw_rect(Rect2(0, 0, Datos.MAPA_ANCHO, Datos.ALTO), _tinte(float(estado["hora"])))


func _dibujar_luces() -> void:
	if noche <= 0.02:
		return
	var ci := capa_luces
	var v := _vista().grow(150)
	var calida := Color(1.0, 0.72, 0.32)
	for id in Datos.NACIONES:
		var c: Vector2 = Datos.NACIONES[id]["capital"] + Vector2(0, -30)
		if v.has_point(c):
			Util.brillo(ci, c, 150, calida, 1.3 * noche)
			for k in 6:
				var ventana := c + Vector2(-28 + k * 11, -6 + (k % 2) * 14)
				ci.draw_circle(ventana, 2.2, Color(calida, 0.8 * noche * (0.8 + 0.2 * sin(t * 3 + k))), true, -1, true)
	var de_cerca := zoom >= 0.6
	for i in mundo.pueblos.size():
		var pu: Dictionary = mundo.pueblos[i]
		var c: Vector2 = pu["pos"] + Vector2(0, -6)
		if v.has_point(c):
			var parpadeo := 0.85 + 0.15 * sin(t * 2.3 + i * 1.7)
			Util.brillo(ci, c, 30 + pu["tam"] * 14, calida, (0.5 if de_cerca else 1.1) * noche * parpadeo)
			if not de_cerca:
				ci.draw_circle(c, 1.8 + pu["tam"] * 0.5, Color(calida, 0.9 * noche), true, -1, true)
				continue
			# de cerca, la luz sale de cada ventana
			for k in mundo.casas_de(pu).size():
				var casa: Array = mundo.casas_de(pu)[k]
				var e: float = casa[1]
				var w: Vector2 = casa[0] + (Vector2(0, -15) if casa[2] else Vector2(5, -6.5)) * e
				_luz_ventana(ci, w, 3.0 * e, noche * (0.85 + 0.15 * sin(t * 2.0 + i + k)))
	# tu aldea: las ventanas de tus casas y los faroles
	if v.grow(Aldea.RADIO_ALDEA).has_point(aldea):
		for ed in estado["edificios"]:
			var tipo: String = ed["tipo"]
			var tam := (4.0 if tipo in ["entrenamiento", "minita"] else 7.0) * Edificios.escala(tipo)
			for w in Edificios.luces(tipo, Aldea.pos_de(ed), int(ed["nivel"])):
				_luz_ventana(ci, w, tam, noche)


# Una ventana encendida: el vidrio brilla y la luz cae sobre el suelo, delante de la casa.
func _luz_ventana(ci: CanvasItem, w: Vector2, tam: float, fuerza: float) -> void:
	var calida := Color(1.0, 0.72, 0.32)
	Util.brillo(ci, w, tam * 3.2, calida, 0.9 * fuerza)
	ci.draw_rect(Rect2(w - Vector2(tam, tam) / 2, Vector2(tam, tam)), Color(1.0, 0.8, 0.45, 0.95 * fuerza))
	var cono := PackedVector2Array([w + Vector2(-tam * 0.5, tam * 0.5), w + Vector2(tam * 0.5, tam * 0.5),
			w + Vector2(tam * 1.9, tam * 4.2), w + Vector2(-tam * 1.5, tam * 4.2)])
	var a := Color(calida, 0.32 * fuerza)
	var b := Color(calida, 0.0)
	ci.draw_polygon(cono, PackedColorArray([a, a, b, b]))


func _dibujar_ui() -> void:
	var ci := capa_ui
	if cargando:
		Util.degradado(ci, Rect2(0, 0, Datos.ANCHO, Datos.ALTO), Color("0b1020"), Color("1d2a48"))
		Util.titulo_centrado(ci, Datos.ALTO / 2.0 - 60, "PALITOS WAR", 64, Datos.ORO)
		Util.centrado(ci, Datos.ALTO / 2.0 + 30, "Forjando el mundo...", 26, Datos.TEXTO)
		return
	_dibujar_territorio(ci)
	_dibujar_nombres(ci)
	# marco del mapa
	ci.draw_rect(Rect2(0, 0, Datos.MAPA_ANCHO, Datos.ALTO), Color("1a1410"), false, 8.0)
	ci.draw_rect(Rect2(5, 5, Datos.MAPA_ANCHO - 10, Datos.ALTO - 10), Color(Datos.ORO, 0.7), false, 1.5)
	_brujula(ci, Vector2(60, Datos.ALTO - 64))
	_dibujar_hud(ci)
	_dibujar_barra(ci)
	if menu_construir:
		_dibujar_menu_construir(ci)
	if colocando != "" and raton.x < Datos.MAPA_ANCHO:
		var txt: String = Aldea.EDIFICIOS[colocando]["nombre"] + ("" if motivo_colocar == "" else ": " + motivo_colocar)
		var w := Util.ancho(txt, 15, true) + 20
		var r := Rect2(raton + Vector2(-w / 2, 26), Vector2(w, 28))
		Util.marco(ci, r, 8, 4, Util.MADERA if motivo_colocar == "" else Color("4a1d16"))
		Util.texto(ci, r.position + Vector2(0, 4), txt, 15, Datos.TEXTO, w, true)
	if not seleccion.is_empty() and (tutorial < 0 or TUTORIAL[tutorial][2].begins_with("oficio:")):
		_dibujar_caja_info(ci)
	else:
		rect_cerrar_info = Rect2()
		zonas_info.clear()
	if tutorial >= 0 and pantallas.abierta == "":
		_dibujar_tutorial(ci)
	if ajustes_abierto:
		_dibujar_ajustes(ci)
	if comercio_abierto:
		_dibujar_comercio(ci)
	if t_aviso > 0:
		var w := Util.ancho(aviso, 20, true) + 44
		var r := Rect2(Datos.MAPA_ANCHO / 2.0 - w / 2, 96, w, 42)
		Util.marco(ci, r, 12, 8, Util.MADERA, 0.8)
		Util.texto(ci, r.position + Vector2(0, 9), aviso, 20, Datos.ORO, w, true)
	if pausa:
		_dibujar_pausa(ci)


func _brujula(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_circle(c, 34, Color(0.95, 0.9, 0.78, 0.85), true, -1, true)
	ci.draw_arc(c, 34, 0, TAU, 40, Datos.ORO_OSCURO, 2.0, true)
	for i in 4:
		var a := -PI / 2 + i * PI / 2
		var punta := c + Vector2(cos(a), sin(a)) * 28
		var lado := Vector2(cos(a + PI / 2), sin(a + PI / 2)) * 6
		ci.draw_colored_polygon(PackedVector2Array([punta, c + lado, c - lado]), Datos.ROJO if i == 0 else Datos.TINTA)
	Util.centrado(ci, c.y - 58, "N", 16, Datos.BLANCO, c.x, true, 4)


func _dibujar_nombres(ci: CanvasItem) -> void:
	# primero los pueblos (las villas grandes se leen desde más lejos)
	if zoom >= 0.35:
		var tam_p := int(clampf(10 + 4 * zoom, 12, 19))
		for pu in mundo.pueblos:
			if (pu["tam"] < 3 and zoom < ZOOM_PUEBLOS) or (pu["tam"] < 2 and zoom < 1.3):
				continue
			var s := _mundo_en_pantalla(pu["pos"] + Vector2(0, 12))
			if s.x > -80 and s.x < Datos.MAPA_ANCHO + 80 and s.y > -30 and s.y < Datos.ALTO + 30:
				var oculto: bool = pu["nacion"].begins_with("desconocida")
				var nombre: String = "???" if oculto else pu["nombre"]
				var col := Color(0.82, 0.76, 0.92) if oculto else Color(1, 0.97, 0.88)
				Util.centrado(ci, s.y, nombre, tam_p + (2 if pu["tam"] == 3 else 0), col, s.x, pu["tam"] == 3, 4)
	var tam := int(clampf(16 + 26 * zoom, 16, 46))
	for id in Datos.NACIONES:
		var d: Dictionary = Datos.NACIONES[id]
		if zoom < Mundo.ZOOM_OBJETOS:
			# de lejos los castillos no se ven: una marca chiquita donde está la capital
			var m := _mundo_en_pantalla(d["capital"])
			ci.draw_circle(m, 6, Color(0.1, 0.08, 0.06, 0.8), true, -1, true)
			ci.draw_circle(m, 4.5, d["color"].lightened(0.15), true, -1, true)
			ci.draw_rect(Rect2(m + Vector2(-2, -12), Vector2(1.5, 8)), Color(0.1, 0.08, 0.06))
			ci.draw_colored_polygon(PackedVector2Array([m + Vector2(-0.5, -12), m + Vector2(7, -10), m + Vector2(-0.5, -8)]), d["color"])
		var s := _mundo_en_pantalla(d["capital"] + Vector2(0, 30 if zoom >= Mundo.ZOOM_OBJETOS else 6.0 / zoom))
		if s.x > -150 and s.x < Datos.MAPA_ANCHO + 150 and s.y > -50 and s.y < Datos.ALTO + 50:
			var nombre: String = d["nombre"]
			var ft: Font = Datos.fuente_titulo
			var w: float = ft.get_string_size(nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x + 10
			Util.titulo(ci, Vector2(s.x - w / 2, s.y), nombre, tam, d["color"].lightened(0.25), w, 7)
	# tu aldea
	var sa := _mundo_en_pantalla(aldea)
	if zoom < Mundo.ZOOM_OBJETOS:
		ci.draw_circle(sa, 7, Color(0.1, 0.08, 0.06, 0.85), true, -1, true)
		ci.draw_circle(sa, 5, COLOR_MIO, true, -1, true)
		ci.draw_circle(sa, 2, Color("ff8a3a"), true, -1, true)
	if zoom < 1.0:   # de cerca ya se ve la aldea
		var nombre_aldea: String = "Aldea de " + str(estado["nombre_imperio"])
		Util.centrado(ci, sa.y + (12 if zoom < Mundo.ZOOM_OBJETOS else 30.0 * zoom), nombre_aldea, 15, COLOR_MIO.lightened(0.3), sa.x, true, 5)
	if zoom >= 0.35:
		for id in Datos.VILLANOS:
			var pos: Vector2 = Datos.VILLANOS[id]["guarida"]
			var s := _mundo_en_pantalla(pos + Vector2(0, 20))
			if s.x > -100 and s.x < Datos.MAPA_ANCHO + 100 and s.y > -50 and s.y < Datos.ALTO + 50:
				Util.centrado(ci, s.y, Datos.VILLANOS[id]["nombre"], 15, Datos.VILLANOS[id]["color"].lightened(0.55), s.x, true, 5)


# Arriba: a la izquierda tu imperio y la fecha; al lado, las barras de recursos (con dibujos).
func _dibujar_hud(ci: CanvasItem) -> void:
	var r := Rect2(14, 12, 226, 70)
	Util.marco(ci, r, 12, 8, Util.MADERA, 0.6)
	var tam_nombre := 20
	while tam_nombre > 12 and Datos.fuente_titulo.get_string_size(estado["nombre_imperio"], HORIZONTAL_ALIGNMENT_LEFT, -1, tam_nombre).x > 160:
		tam_nombre -= 1
	Util.titulo(ci, r.position + Vector2(14, 7 + (20 - tam_nombre) / 2), estado["nombre_imperio"], tam_nombre, Datos.ORO, -1, 3)
	ci.draw_line(r.position + Vector2(14, 37), r.position + Vector2(170, 37), Color(Util.ORO_FILETE, 0.35), 1.0)
	var dia := int(estado["dia"])
	var anio := (dia - 1) / 120 + 1
	var estacion: String = ESTACIONES[((dia - 1) / 30) % 4]
	var hora := float(estado["hora"])
	Util.texto(ci, r.position + Vector2(14, 43), "Día %d de %s, Año %d · %02d:%02d" % [(dia - 1) % 30 + 1, estacion, anio,
			int(hora), int(fmod(hora, 1.0) * 60) / 10 * 10], 13, Color(Datos.TEXTO, 0.85))
	_sol_o_luna(ci, r.position + Vector2(196, 22), hora)
	var pob: int = estado["habitantes"].size()
	var cap := Aldea.capacidad(estado)
	var oro := int(estado["oro"])
	var tope := Aldea.capacidad_oro(estado)
	var tiene_contenedor := Aldea.contar(estado, "contenedor") > 0
	var naranja := Color("e0703a")
	var yb := 20.0
	zonas_recursos.clear()
	var ayuda_oro := "Oro: %d de %d" % [oro, tope]
	if oro >= tope:
		ayuda_oro += " · lleno: gastalo"
		if tope < 2000:
			ayuda_oro += ", o " + ("mejorá el Contenedor" if tiene_contenedor else "construí el Contenedor")
	zonas_recursos.append([Recursos.barra(ci, Vector2(262, yb), 200, "oro", str(oro), float(oro) / tope,
			Color("f0b42e") if oro < tope else naranja, t, "máx. %d" % tope), ayuda_oro])
	zonas_recursos.append([Recursos.barra(ci, Vector2(484, yb), 116, "comida", str(estado["comida"]), 0.0, Color("7fc25a"), t),
			"Trigo (comida): sale de los campos · con él nacen palitos, y el que sobra se vende por oro"])
	zonas_recursos.append([Recursos.barra(ci, Vector2(622, yb), 116, "madera", str(estado["madera"]), 0.0, Color("a8743f"), t),
			"Madera: se gana en las guerras · para casas y salas de entrenamiento"])
	zonas_recursos.append([Recursos.barra(ci, Vector2(760, yb), 116, "piedra", str(estado["piedra"]), 0.0, Color("9aa3b0"), t),
			"Piedra: la sacan los mineros · para construir y mejorar"])
	zonas_recursos.append([Recursos.barra(ci, Vector2(898, yb), 106, "poder", str(Imperio.poder(estado)), 0.0, Color("ef6a50"), t),
			"Poder: la suma de todos tus guerreros"])
	# la barra de los palitos se llena hasta que nace el próximo
	zonas_recursos.append([Recursos.barra(ci, Vector2(1026, yb), 124, "palitos", "%d/%d" % [pob, cap], float(estado["progreso_nacimiento"]),
			Datos.VERDE if pob < cap else naranja, t), "Tus palitos y cuántos entran · la barra muestra cuánto falta para que nazca otro"])
	if tutorial < 0:
		if not tiene_contenedor and not _sel_ayuntamiento().is_empty():
			Util.etiqueta(ci, Vector2(262, 54), "¡Construí el Contenedor: es gratis!", 13, Color("ffd060"))
		elif oro >= tope:
			Util.etiqueta(ci, Vector2(262, 54), "Contenedor lleno: no entra más oro", 13, Color("f0a060"))
		if pob >= cap:
			Util.etiqueta(ci, Vector2(1026, 54), "Sin lugar: construí más casas", 13, Color("f0a060"))
	for z in zonas_recursos:
		if z[0].grow(5).has_point(raton) and pantallas.abierta == "" and not pausa:
			Recursos.cartel(ci, z[0], z[1])


# La información de lo que elegiste: aparece a la derecha solo si elegiste algo.
func _dibujar_caja_info(ci: CanvasItem) -> void:
	var caja := CAJA_INFO
	match seleccion.get("tipo", ""):
		"palito": caja.size.y = 300
		"pueblo": caja.size.y = 290
		"edificio": caja.size.y = 276
		"nacion": caja.size.y = 250
	caja_info = caja
	zonas_info.clear()
	Util.marco(ci, caja, 12, 10, Color("231810"))
	_dibujar_info(ci, caja)
	rect_cerrar_info = Rect2(caja.end.x - 30, caja.position.y - 12, 26, 26)
	ci.draw_circle(rect_cerrar_info.get_center(), 12, Color("3a3024") if not rect_cerrar_info.has_point(raton) else Color("6b5226"), true, -1, true)
	ci.draw_arc(rect_cerrar_info.get_center(), 12, 0, TAU, 24, Datos.ORO, 1.5, true)
	var c := rect_cerrar_info.get_center()
	ci.draw_line(c + Vector2(-4, -4), c + Vector2(4, 4), Datos.TEXTO, 2.0, true)
	ci.draw_line(c + Vector2(4, -4), c + Vector2(-4, 4), Datos.TEXTO, 2.0, true)


# Un botón de la caja de información. Si no se puede usar se ve gris, pero al tocarlo
# te dice por qué.
func _boton_info(ci: CanvasItem, r: Rect2, texto: String, accion: String, dato, activo: bool,
		color: Color = Datos.ORO, candado: bool = false) -> void:
	var encima := r.has_point(raton)
	var fondo := color.darkened(0.55) if activo else Color("2c2a28")
	if encima and activo:
		fondo = color.darkened(0.35)
	Util.panel(ci, r, fondo, Util.MADERA_BORDE, 8, 2, 2)
	Util.brillo_arriba(ci, r.grow(-2), 6, 0.1 if activo else 0.03)
	Util.filete(ci, r.grow(-3), Color(color, 0.9) if activo else Color(1, 1, 1, 0.1), 6, 1)
	var x := r.position.x
	var w := r.size.x
	if candado:
		Edificios.candado(ci, r.position + Vector2(16, r.size.y / 2 + 2), 0.9)
		x += 22
		w -= 22
	Util.texto(ci, Vector2(x, r.position.y + minf(8.0, r.size.y / 2 - 9)), texto, 14, Datos.TEXTO if activo else Datos.GRIS, w, true)
	# en el tutorial, el botón que hay que tocar late
	if tutorial >= 0 and TUTORIAL[tutorial][1] == "oficio:" + str(dato):
		ci.draw_rect(r.grow(3 + (0.5 + 0.5 * sin(t * 6.0)) * 3), Color(1, 0.9, 0.5, 0.95), false, 3.0)
	zonas_info.append([r, accion, dato])


# La ventana de Comercio: mandá comida a otros pueblos y te pagan en oro cuando llega el carrito.
func _dibujar_comercio(ci: CanvasItem) -> void:
	zonas_comercio.clear()
	ci.draw_rect(Rect2(0, 0, Datos.ANCHO, Datos.ALTO), Color(0, 0, 0, 0.55))
	var caja := Rect2(Datos.ANCHO / 2.0 - 380, 90, 760, 500)
	Util.marco_pergamino(ci, caja, 18, 14)
	Util.titulo(ci, caja.position + Vector2(28, 16), "Comercio", 32, Datos.TINTA)
	Util.texto(ci, caja.position + Vector2(200, 30), "Tenés %d de comida · carritos en camino: %d/%d" % [int(estado["comida"]),
			estado["envios"].size(), Imperio.MAX_CARRITOS], 16, Color(Datos.TINTA, 0.7))
	var rc := Rect2(caja.end.x - 56, caja.position.y + 16, 38, 38)
	Util.boton(ci, rc, "✕", rc.has_point(raton), true, 18)
	zonas_comercio.append([rc, "cerrar", null])
	Util.parrafo(ci, caja.position + Vector2(28, 64), "Mandá un carrito con comida y te pagan en oro cuando llega. Los pueblos más grandes, los de un reino y los más lejanos pagan más, pero el carrito tarda más.",
			caja.size.x - 56, 14, Color(Datos.TINTA, 0.7), 1.2)
	var lista := _clientes()
	if lista.is_empty():
		Util.texto(ci, caja.position + Vector2(28, 130), "No hay pueblos cerca a los que se llegue por tierra.", 16, Datos.TINTA)
	for k in lista.size():
		var i_pu: int = lista[k]
		var pu: Dictionary = mundo.pueblos[i_pu]
		var r := Rect2(caja.position.x + 24, caja.position.y + 116 + k * 60, caja.size.x - 48, 54)
		Util.panel(ci, r, Color("fbf6ea"), Color(Datos.TINTA, 0.2), 10, 1.5)
		var clase: String = ["", "Aldea", "Pueblo", "Villa"][pu["tam"]]
		var de: String = Datos.NACIONES[pu["nacion"]]["nombre"] if pu["nacion"] != "" else "libre"
		Util.texto(ci, r.position + Vector2(14, 6), pu["nombre"], 18, Datos.TINTA, -1, true)
		Util.texto(ci, r.position + Vector2(14, 30), "%s %s · el carrito tarda %d horas" % [clase, de, int(ceil(Imperio.horas_de_viaje(pu, aldea)))],
				13, Color(Datos.TINTA, 0.6))
		Util.texto(ci, r.position + Vector2(300, 14), "%.2f oro c/u" % Imperio.precio_comida(pu, aldea), 17, Color("8a6a10"), -1, true)
		var rv := Rect2(r.position.x + 392, r.position.y + 11, 46, 32)
		Util.boton(ci, rv, "Ver", rv.has_point(raton), false, 14)
		zonas_comercio.append([rv, "ver", i_pu])
		var x := r.position.x + 446
		for cant in [10, 50, 0]:
			var rb := Rect2(x, r.position.y + 11, 76 if cant > 0 else 92, 32)
			var txt := "Vender %d" % cant if cant > 0 else "Vender todo"
			Util.boton(ci, rb, txt, rb.has_point(raton), true, 13)
			zonas_comercio.append([rb, "vender", [i_pu, cant]])
			x += rb.size.x + 6


# De lejos, tu territorio pintado en celeste (se puede apagar en Ajustes).
func _dibujar_territorio(ci: CanvasItem) -> void:
	if not bool(Guardado.ajustes["territorio"]) or zoom >= 0.55:
		return
	var fuerza := 1.0 - smoothstep(0.32, 0.55, zoom)
	var c := _mundo_en_pantalla(aldea)
	var r := maxf(Aldea.RADIO_ALDEA * zoom, 52.0)
	var latido := 0.85 + 0.15 * sin(t * 2.5)
	ci.draw_circle(c, r, Color(COLOR_TERRITORIO, 0.32 * fuerza), true, -1, true)
	ci.draw_arc(c, r, 0, TAU, 64, Color(COLOR_TERRITORIO.lightened(0.3), 0.95 * fuerza * latido), 3.0, true)
	ci.draw_arc(c, r + 5, 0, TAU, 64, Color(COLOR_TERRITORIO, 0.35 * fuerza), 2.0, true)
	if fuerza > 0.6:
		Util.centrado(ci, c.y - r - 26, "Tu territorio", 16, Color(COLOR_TERRITORIO.lightened(0.5), fuerza), c.x, true, 5)


# La ventana de Ajustes.
func _dibujar_ajustes(ci: CanvasItem) -> void:
	zonas_ajustes.clear()
	ci.draw_rect(Rect2(0, 0, Datos.ANCHO, Datos.ALTO), Color(0, 0, 0, 0.55))
	var caja := Rect2(Datos.ANCHO / 2.0 - 330, 70, 660, 540)
	Util.marco_pergamino(ci, caja, 18, 14)
	Util.titulo(ci, caja.position + Vector2(28, 16), "Ajustes", 32, Datos.TINTA)
	var rc := Rect2(caja.end.x - 56, caja.position.y + 16, 38, 38)
	Util.boton(ci, rc, "✕", rc.has_point(raton), true, 18)
	zonas_ajustes.append([rc, "cerrar", null])
	# ver el territorio de lejos
	var y := caja.position.y + 80
	Util.texto(ci, Vector2(caja.position.x + 30, y), "Ver tu territorio de lejos", 20, Datos.TINTA, -1, true)
	Util.parrafo(ci, Vector2(caja.position.x + 30, y + 28), "Cuando te alejás mucho, tu aldea se marca grande en celeste. De cerca no se ve.",
			420, 14, Color(Datos.TINTA, 0.65), 1.2)
	var activo := bool(Guardado.ajustes["territorio"])
	var rt := Rect2(caja.end.x - 150, y + 4, 120, 40)
	Util.panel(ci, rt, Color("4caf50") if activo else Color("b9b0a0"), Datos.ORO_OSCURO, 20, 2)
	var bola := rt.position + Vector2(rt.size.x - 20 if activo else 20, 20)
	ci.draw_circle(bola, 15, Color.WHITE, true, -1, true)
	Util.texto(ci, rt.position + Vector2(14 if not activo else 0, 10), "Sí" if activo else "No", 16, Color.WHITE, rt.size.x - 40 if activo else -1, true)
	zonas_ajustes.append([rt, "territorio", null])
	# volumen del sonido
	y += 96
	ci.draw_line(Vector2(caja.position.x + 24, y - 16), Vector2(caja.end.x - 24, y - 16), Color(Datos.TINTA, 0.2), 1.5)
	Util.texto(ci, Vector2(caja.position.x + 30, y), "Sonido", 20, Datos.TINTA, -1, true)
	Util.texto(ci, Vector2(caja.position.x + 30, y + 28), "Pájaros, grillos, agua y batallas", 14, Color(Datos.TINTA, 0.65))
	var vol := int(Guardado.ajustes["volumen"])
	for i in VOLUMENES.size():
		var rv := Rect2(caja.end.x - 30 - (4 - i) * 92, y + 4, 86, 38)
		var elegido := i == vol
		Util.panel(ci, rv, Color("fff3cf") if elegido else (Color("fffaf0") if rv.has_point(raton) else Color("f6efe0")),
				Datos.ORO if elegido else Color(Datos.TINTA, 0.25), 10, 3.0 if elegido else 1.5)
		Util.texto(ci, rv.position + Vector2(0, 9), VOLUMENES[i], 15, Datos.TINTA, rv.size.x, elegido)
		zonas_ajustes.append([rv, "volumen", i])
	# calidad de los gráficos
	y += 96
	ci.draw_line(Vector2(caja.position.x + 24, y - 16), Vector2(caja.end.x - 24, y - 16), Color(Datos.TINTA, 0.2), 1.5)
	Util.texto(ci, Vector2(caja.position.x + 30, y), "Calidad de los gráficos", 20, Datos.TINTA, -1, true)
	var q := int(Guardado.ajustes["calidad"])
	for i in CALIDADES.size():
		var r := Rect2(caja.position.x + 30 + i * 204, y + 40, 192, 150)
		var elegido := i == q
		var encima := r.has_point(raton)
		Util.panel(ci, r, Color("fff3cf") if elegido else (Color("fffaf0") if encima else Color("f6efe0")),
				Datos.ORO if elegido else Color(Datos.TINTA, 0.25), 12, 3.0 if elegido else 1.5)
		Util.centrado(ci, r.position.y + 12, CALIDADES[i][0], 22, Datos.TINTA, r.get_center().x, true)
		for k in 3:   # rayitas que muestran el nivel
			var col := Datos.ORO_OSCURO if k <= i else Color(Datos.TINTA, 0.15)
			ci.draw_rect(Rect2(r.get_center().x - 28 + k * 20, r.position.y + 46 + (2 - k) * 6, 14, 14 + k * 6), col)
		Util.parrafo(ci, r.position + Vector2(12, 86), CALIDADES[i][1], r.size.x - 24, 13, Color(Datos.TINTA, 0.75), 1.15)
		if elegido:
			Util.centrado(ci, r.end.y - 4, "✓ elegida", 13, Color("2f7a35"), r.get_center().x, true)
		zonas_ajustes.append([r, "calidad", i])


# La barra de botones de abajo, en el medio del mapa.
func _dibujar_barra(ci: CanvasItem) -> void:
	zonas_botones.clear()
	var paso := BOTON + 8.0
	var ancho := BARRA.size() * paso + 12.0
	var fondo := Rect2(Datos.MAPA_ANCHO / 2.0 - ancho / 2.0, Datos.ALTO - BOTON - 26, ancho, BOTON + 16)
	Util.marco(ci, fondo, 14, 10, Util.MADERA, 0.6)
	var resaltar := ""
	if tutorial >= 0:
		resaltar = TUTORIAL[tutorial][1]
	for i in BARRA.size():
		var b: Array = BARRA[i]
		var cerrado: bool = b[3]
		var r := Rect2(fondo.position + Vector2(10 + i * paso, 8), Vector2(BOTON, BOTON))
		var encima := r.has_point(raton) and tutorial < 0
		var activo: bool = (b[0] == "construir" and (menu_construir or colocando != "")) or b[0] == resaltar \
				or (b[0] == "ajustes" and ajustes_abierto)
		var col := Color("3b2a1c") if not encima else Color("553d28")
		if activo:
			col = Color("8a6326")
		if cerrado:
			col = Color("221812")
		Util.panel(ci, r, col, Util.MADERA_BORDE, 9, 2, 2)
		Util.brillo_arriba(ci, r.grow(-2), 7, 0.03 if cerrado else (0.16 if activo else 0.09))
		Util.filete(ci, r.grow(-3), Color(Util.ORO_FILETE, 0.95 if (encima or activo) else (0.3 if not cerrado else 0.1)), 7, 1)
		Edificios.icono(ci, b[0], r.position + Vector2(BOTON / 2, 26), Datos.TEXTO)
		if b[0] == "ayuda":
			Util.centrado(ci, r.position.y + 13, "?", 18, Color.WHITE, r.position.x + BOTON / 2, true)
		if cerrado:   # todavía no: gris con un candadito
			ci.draw_rect(r.grow(-2), Color(0.1, 0.09, 0.08, 0.6))
			Edificios.candado(ci, r.position + Vector2(BOTON / 2, 24), 1.15)
		Util.texto_ajustado(ci, Vector2(r.position.x, r.position.y + 44), b[1], 13, Color("fff2c8") if activo else (Datos.GRIS if cerrado else Datos.TEXTO),
				BOTON, true, 3, Color(0, 0, 0, 0.55))
		if b[0] == resaltar:
			var latido := 0.5 + 0.5 * sin(t * 6.0)
			ci.draw_rect(r.grow(4 + latido * 3), Color(1, 0.9, 0.5, 0.9), false, 3.0)
		zonas_botones.append([r, b[0]])


# El menú del martillo: qué podés construir.
func _dibujar_menu_construir(ci: CanvasItem) -> void:
	zonas_construir.clear()
	var n := Aldea.ORDEN.size()
	var ancho := n * 128.0 + 20
	var caja := Rect2(Datos.MAPA_ANCHO / 2.0 - ancho / 2.0, Datos.ALTO - BOTON - 26 - 222, ancho, 210)
	Util.marco_pergamino(ci, caja, 14, 8)
	Util.titulo(ci, caja.position + Vector2(18, 9), "Construir", 21, Datos.TINTA)
	var w_tit: float = Datos.fuente_titulo.get_string_size("Construir", HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	Util.texto(ci, caja.position + Vector2(18 + w_tit + 16, 13), "Elegí un edificio y hacé clic cerca del Ayuntamiento", 15, Color(Datos.TINTA, 0.62))
	var resaltar := ""
	if tutorial >= 0 and TUTORIAL[tutorial][1].begins_with("carta:"):
		resaltar = TUTORIAL[tutorial][1].substr(6)
	var notas := {"casa": "casas: %d/%d" % [Aldea.contar(estado, "casa"), Aldea.casas_maximas(estado)], "campo": "da trigo",
			"minita": "da oro y piedra", "contenedor": "guarda 1000 de oro", "entrenamiento": "entrena a 2", "ayuntamiento": "más casas"}
	for i in n:
		var tipo: String = Aldea.ORDEN[i]
		var d: Dictionary = Aldea.EDIFICIOS[tipo]
		var r := Rect2(caja.position + Vector2(10 + i * 128, 40), Vector2(122, 160))
		var c: Array = d["costo"]
		var motivo := Aldea.puede_elegir(estado, tipo)
		var encima := r.has_point(raton)
		Util.panel(ci, r, Color("fffaea") if encima else Color("f9f0d8"), Color("b8862e") if encima and motivo == "" else Color(Util.PERG_BORDE, 0.35),
				10, 2, 4 if encima else 2)
		Util.panel(ci, Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, 86)), Color("e6d3a6", 0.45), Color(0, 0, 0, 0), 7, 0)
		# dibujito del edificio
		Edificios.dibujar(ci, tipo, r.position + Vector2(61, 96 if tipo == "ayuntamiento" else 88), 1, t, 1.0)
		Util.texto_ajustado(ci, Vector2(r.position.x, r.position.y + 96), d["nombre"], 16, Datos.TINTA, r.size.x, true)
		var txt := Aldea.texto_costo(c)
		if motivo.begins_with("Ya tenés"):
			txt = "ya lo tenés"
		elif motivo.begins_with("Máximo"):
			txt = "no entran más"
		elif motivo.begins_with("Primero"):
			txt = "primero el Ayuntamiento"
		# el precio en una plaquita: verde si se puede, rojiza si no
		var chip := Rect2(r.position + Vector2(8, 118), Vector2(r.size.x - 16, 20))
		Util.panel(ci, chip, Color("2f7a35") if motivo == "" else Color("a0503c", 0.16), Color(0, 0, 0, 0.25) if motivo == "" else Color(0, 0, 0, 0), 10, 1)
		Util.texto_ajustado(ci, chip.position + Vector2(0, 1), txt, 13, Color("f4ffe8") if motivo == "" else Color("8a3a28"), chip.size.x, true)
		Util.texto_ajustado(ci, Vector2(r.position.x, r.position.y + 141), notas[tipo], 12, Color(Datos.TINTA, 0.62), r.size.x)
		if tipo == resaltar:
			var latido := 0.5 + 0.5 * sin(t * 6.0)
			ci.draw_rect(r.grow(3 + latido * 3), Color(0.95, 0.6, 0.1, 0.95), false, 3.0)
		zonas_construir.append([r, tipo])
	# la descripción del que tenés abajo del ratón
	for z in zonas_construir:
		if z[0].has_point(raton):
			var desc: String = Aldea.EDIFICIOS[z[1]]["desc"]
			var rr := Rect2(caja.position.x, caja.position.y - 52, caja.size.x, 46)
			Util.marco(ci, rr, 10, 6)
			Util.parrafo(ci, rr.position + Vector2(12, 6), desc, rr.size.x - 24, 14, Datos.TEXTO, 1.15)


# Celeste explica cómo se juega.
# El juego queda en pausa y la pantalla a media luz: solo se ve bien lo que te está mostrando.
func _dibujar_tutorial(ci: CanvasItem) -> void:
	var paso: Array = TUTORIAL[tutorial]
	var resaltar: String = paso[1]
	var espera: String = paso[2]
	# el agujero en la oscuridad: el botón o la carta que te muestra
	var hueco := Rect2()
	if resaltar.begins_with("carta:"):
		for z in zonas_construir:
			if z[1] == resaltar.substr(6):
				hueco = z[0].grow(8)
	elif resaltar.begins_with("oficio:"):
		hueco = caja_info.grow(6)   # se ve la caja de tu palito entera
	elif resaltar != "":
		for z in zonas_botones:
			if z[1] == resaltar:
				hueco = z[0].grow(10)
	if not (espera.begins_with("poner:") or espera == "elegir_palito"):   # ahí tenés que ver el mapa
		var negro := Color(0, 0, 0, 0.6)
		var A := Vector2(Datos.ANCHO, Datos.ALTO)
		if hueco.size == Vector2.ZERO:
			ci.draw_rect(Rect2(Vector2.ZERO, A), negro)
		else:
			ci.draw_rect(Rect2(0, 0, A.x, hueco.position.y), negro)
			ci.draw_rect(Rect2(0, hueco.end.y, A.x, A.y - hueco.end.y), negro)
			ci.draw_rect(Rect2(0, hueco.position.y, hueco.position.x, hueco.size.y), negro)
			ci.draw_rect(Rect2(hueco.end.x, hueco.position.y, A.x - hueco.end.x, hueco.size.y), negro)
			ci.draw_rect(hueco, Color(1, 0.9, 0.5, 0.6 + 0.4 * sin(t * 6.0)), false, 3.0)
	# la caja de Celeste: arriba si abajo está pasando algo
	var r := Rect2(110, 390, Datos.ANCHO - 220, 214)
	if espera.begins_with("elegir") or espera.begins_with("poner:"):
		r.position.y = 96
	elif espera.begins_with("oficio:"):
		r.position.y = 450
	rect_tutorial = r
	Util.panel(ci, r, Color(0.07, 0.09, 0.15, 0.96), Color("3a95de"), 16, 3, 10)
	# retrato
	var c := r.position + Vector2(86, 96)
	Util.brillo(ci, c, 90, Color("3a95de"), 0.35)
	ci.draw_circle(c, 64, Color("d7e9f7"), true, -1, true)
	ci.draw_arc(c, 64, 0, TAU, 48, Datos.ORO, 3.0, true)
	var salto := absf(sin(t * 5.0)) * 2.0
	Figuras.dibujar(ci, "celeste", c + Vector2(0, 52 - salto), 1.45, t)
	Util.panel(ci, Rect2(c + Vector2(-46, 54), Vector2(92, 26)), Color("3a95de"), Datos.ORO, 8, 2)
	Util.centrado(ci, c.y + 57, "CELESTE", 16, Color.WHITE, c.x, true)
	# texto
	var x := r.position.x + 176
	var ancho_txt := r.size.x - 176 - 270
	Util.parrafo(ci, Vector2(x, r.position.y + 22), paso[0], ancho_txt, 19, Datos.TEXTO, 1.3)
	if espera == "":
		Util.texto(ci, Vector2(x, r.end.y - 34), "%d / %d   ·   clic o ESPACIO para seguir" % [tutorial + 1, TUTORIAL.size()], 14, Datos.GRIS)
	else:
		var latido := 0.7 + 0.3 * sin(t * 5.0)
		Util.texto(ci, Vector2(x, r.end.y - 34), "%d / %d   ·   ¡Hacelo vos para seguir!" % [tutorial + 1, TUTORIAL.size()], 15, Color(Datos.ORO, latido), -1, true)
	# lo que te va a explicar, tachando lo que ya vieron
	var xl := r.end.x - 256
	ci.draw_line(Vector2(xl - 14, r.position.y + 16), Vector2(xl - 14, r.end.y - 16), Color(1, 1, 1, 0.12), 1.5)
	Util.texto(ci, Vector2(xl, r.position.y + 14), "Te voy a explicar:", 15, Datos.ORO, -1, true)
	var tema: int = paso[3]
	for i in TEMAS.size():
		var y := r.position.y + 35 + i * 17
		var col := Datos.GRIS
		var marca := "○"
		if i < tema:
			col = Color("8fd06a")
			marca = "✓"
		elif i == tema:
			col = Datos.TEXTO
			marca = "▶"
		Util.texto(ci, Vector2(xl, y), marca, 13, col, -1, i == tema)
		Util.texto(ci, Vector2(xl + 20, y), TEMAS[i], 14, col, -1, i == tema)
	rect_saltar = Rect2(x + ancho_txt - 102, r.end.y - 42, 102, 30)
	Util.boton(ci, rect_saltar, "Saltar", rect_saltar.has_point(raton), true, 15)


func _sol_o_luna(ci: CanvasItem, c: Vector2, hora: float) -> void:
	if _oscuridad(hora) < 0.5:
		Util.brillo(ci, c, 22, Color("ffd27a"), 0.8)
		for i in 8:
			var a := TAU * i / 8.0 + t * 0.3
			ci.draw_line(c + Vector2.from_angle(a) * 12, c + Vector2.from_angle(a) * 17, Color("ffcf5e"), 2.0, true)
		ci.draw_circle(c, 9, Color("ffd760"), true, -1, true)
	else:
		Util.brillo(ci, c, 22, Color("b9c8ff"), 0.6)
		ci.draw_circle(c, 10, Color("eef1ff"), true, -1, true)
		ci.draw_circle(c + Vector2(5, -3), 9, Color("1b1712"), true, -1, true)


# La caja de información: muestra lo último que elegiste con un clic en el mapa.
func _dibujar_info(ci: CanvasItem, caja: Rect2) -> void:
	var y := caja.position.y + 12
	var xi := caja.position.x + 16
	var ancho_txt := caja.size.x - 32
	var tipo: String = seleccion.get("tipo", "")
	match tipo:
		"":
			Util.titulo(ci, Vector2(xi, y - 2), "Explorá el mundo", 24, Datos.ORO)
			Util.parrafo(ci, Vector2(xi, y + 36), "Hacé clic en una nación, en un pueblo o en la guarida de un villano para ver su información. Clic derecho para cerrar.",
					ancho_txt, 15, Datos.GRIS, 1.25)
		"edificio":
			var i_ed := int(seleccion["id"])
			var ed: Dictionary = estado["edificios"][i_ed]
			var d: Dictionary = Aldea.EDIFICIOS[ed["tipo"]]
			var titulo: String = Aldea.nombre_casa(estado, i_ed) if ed["tipo"] == "casa" else d["nombre"]
			Util.titulo(ci, Vector2(xi, y - 2), titulo, 24 if titulo.length() < 20 else 20, COLOR_MIO)
			var nv := "Nivel %d" % int(ed["nivel"])
			Util.texto(ci, Vector2(caja.end.x - 16 - Util.ancho(nv, 14), y + 8), nv, 14, Datos.GRIS)
			var yy := Util.parrafo(ci, Vector2(xi, y + 36), d["desc"], ancho_txt, 14, Datos.TEXTO, 1.2)
			var extra := ""
			match ed["tipo"]:
				"casa":
					var nombres := PackedStringArray()
					for h in Aldea.vecinos(estado, i_ed):
						nombres.append(str(h["nombre"]))
					extra = "Viven acá (%d/%d): %s" % [nombres.size(), d["capacidad"][int(ed["nivel"])],
							", ".join(nombres) if not nombres.is_empty() else "nadie todavía"]
				"entrenamiento":
					extra = "Entrenando: %d/%d · clic en la sala para elegir" % [Aldea.entrenando(estado), Aldea.cupo_entrenamiento(estado)]
				"campo":
					var granjeros := 0
					for h in estado["habitantes"]:
						if Aldea.linea(str(h["oficio"])) == "granjero":
							granjeros += 1
					extra = "Solo da 1 de trigo por hora; con granjeros, mucho más. Tus granjeros: %d" % granjeros
				"minita":
					extra = "Sola da 1 de oro por hora. Transformá palitos en mineros para sacar mucho más, y también piedra."
				"ayuntamiento":
					extra = "Casas: hasta %d  ·  Prosperidad al nacer: hasta %d" % [Aldea.casas_maximas(estado), Aldea.TOPE_AYUNTAMIENTO[int(ed["nivel"])]]
					if int(ed["nivel"]) == 1:
						extra += "\nNivel 2: hasta 6 casas y prosperidad 45"
				"contenedor":
					extra = "Guardado: %d de %d de oro" % [int(estado["oro"]), Aldea.capacidad_oro(estado)]
			if Aldea.de_a_poco(estado, ed):
				extra += "\nComo no te entra tanto oro junto, la mejora se paga de a poco: cada vez que tocás el botón, ponés el oro que tengas."
			for renglon in extra.split("\n"):
				yy = Util.parrafo(ci, Vector2(xi, yy + 4), renglon, ancho_txt, 13, Datos.GRIS, 1.15)
			if Aldea.EDIFICIOS[ed["tipo"]].has("mejora"):
				var c := Aldea.costo_mejora(ed)
				var rb := Rect2(xi, caja.end.y - 50, ancho_txt, 36)
				if c.is_empty():
					_boton_info(ci, rb, "Nivel %d: próximamente" % (int(ed["nivel"]) + 1), "aviso", "Más niveles: próximamente", false)
				else:
					var precio := "Mejorar a nivel %d · %d oro" % [int(ed["nivel"]) + 1, c[0]]
					if Aldea.de_a_poco(estado, ed):
						precio = "Mejorar: poner oro · %d de %d" % [Aldea.aportado(ed), c[0]]
					if int(c[1]) > 0:
						precio += " · %d piedra" % c[1]
					_boton_info(ci, rb, precio, "mejorar", i_ed, Aldea.puede_mejorar(estado, ed) == "")
		"palito":
			var h := Aldea.buscar(estado, int(seleccion["id"]))
			if h.is_empty():
				return
			var oficio := str(h["oficio"])
			var linea := Aldea.linea(oficio)
			Util.titulo(ci, Vector2(xi, y - 2), str(h["nombre"]), 26, COLOR_MIO)
			var que := "Sin oficio" if linea == "" else "%s NV %d" % [Datos.UNIDADES[oficio]["nombre"], Datos.UNIDADES[oficio]["nv"]]
			Util.texto(ci, Vector2(caja.end.x - 16 - Util.ancho(que, 15, true), y + 8), que, 15, Datos.TEXTO, -1, true)
			Util.texto(ci, Vector2(xi, y + 36), "Tu palito · nació el día %d" % int(h["dia"]) + ("  ·  entrenando" if h["entrenando"] else ""), 14, Datos.GRIS)
			var colores := {"guerrero": Color("d6503e"), "granjero": Color("6fbf5a"), "minero": Color("aab3c2")}
			var mejor := Aldea.mejor_oficio(h)
			for j in Aldea.OFICIOS.size():
				var o: String = Aldea.OFICIOS[j]
				var v := Aldea.prosperidad(h, o)
				var yy := y + 66 + j * 26
				Util.texto(ci, Vector2(xi, yy - 3), o.capitalize(), 15, Datos.TEXTO, -1, o == mejor)
				var b := Rect2(xi + 92, yy, ancho_txt - 140, 12)
				Util.panel(ci, b, Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 5, 0)
				Util.panel(ci, Rect2(b.position, Vector2(b.size.x * v / 100.0, b.size.y)), colores[o], Color(0, 0, 0, 0), 5, 0)
				Util.texto(ci, Vector2(b.end.x + 10, yy - 4), str(v), 15, Datos.TEXTO, -1, true)
			var c_casa := int(h.get("casa", -1))
			var vive := "Vive en: " + (Aldea.nombre_casa(estado, c_casa) if c_casa >= 0 else "el Ayuntamiento")
			Util.texto(ci, Vector2(xi, y + 146), vive + "  ·  entrenó %d de %d" % [int(h["entreno"]), Aldea.NIVELES_ENTRENAMIENTO], 13, Datos.GRIS)
			# los tres oficios
			if linea == "":
				Util.texto(ci, Vector2(xi, y + 172), "Transformar en:", 14, Datos.ORO, -1, true)
				var nombres := {"guerrero": "Guerrero", "granjero": "Granjero", "minero": "Minero"}
				for j in Aldea.OFICIOS.size():
					var o: String = Aldea.OFICIOS[j]
					var w := (ancho_txt - 16) / 3.0
					var rb := Rect2(xi + j * (w + 8), y + 196, w, 56)
					var c: Array = Aldea.COSTO_OFICIO[o]
					var motivo := Aldea.puede_jurar(estado, h, o)
					_boton_info(ci, rb, nombres[o], "jurar", o, motivo == "", colores[o])
					var precio := Aldea.texto_costo(c)
					if motivo.begins_with("Para"):
						precio = "falta " + ("Campo" if o == "granjero" else "Minita")
					Util.centrado(ci, rb.position.y + 34, precio, 11, Datos.GRIS if motivo != "" else Color("cfe8b8"), rb.get_center().x)
			else:
				var hace: String = {"guerrero": "Pelea en las batallas. Atacá una aldea chica desde el mapa.",
						"granjero": "Trabaja el campo y da trigo. Vendé el que sobra en Comercio para ganar oro.",
						"minero": "Saca oro y piedra de la Minita."}[linea]
				Util.parrafo(ci, Vector2(xi, y + 176), hace, ancho_txt, 14, Datos.TEXTO, 1.2)
		"npc":
			var i := int(seleccion["id"])
			if i >= palitos.size():
				return
			var pm: PalitoMapa = palitos[i]
			Util.titulo(ci, Vector2(xi, y - 2), _nombre_npc(i), 26, Datos.TEXTO)
			var de := "Un palito de un pueblo libre"
			if pm.nacion != "":
				de = "Un palito de " + Datos.NACIONES[pm.nacion]["nombre"]
			Util.texto(ci, Vector2(xi, y + 36), de, 15, Datos.GRIS)
			var oficios := {"campesino": "Campesino", "minero": "Minero", "soldado": "Soldado", "lenador": "Leñador",
					"mercader": "Mercader", "dama": "Dama", "monje": "Monje", "nino": "Chico"}
			Util.texto(ci, Vector2(xi, y + 62), "Oficio: " + oficios.get(str(pm.ropa.get("oficio", "")), "Paseante"), 16, Datos.TEXTO, -1, true)
			Util.parrafo(ci, Vector2(xi, y + 92), "No es de tu aldea: no sabés su prosperidad.", ancho_txt, 14, Datos.GRIS, 1.2)
		"villano":
			var v: Dictionary = Datos.VILLANOS[seleccion["id"]]
			Util.texto(ci, Vector2(xi, y), v["nombre"], 24 if v["nombre"].length() < 16 else 19, v["color"].lightened(0.35), -1, true)
			Util.texto(ci, Vector2(xi, y + 32), "Villano · " + v["lugar"], 14, Datos.GRIS)
			Util.parrafo(ci, Vector2(xi, y + 56), v["desc"], ancho_txt, 14, Datos.TEXTO, 1.2)
		"nacion":
			var id: String = seleccion["id"]
			var d: Dictionary = Datos.NACIONES[id]
			Util.titulo(ci, Vector2(xi, y - 2), d["nombre"], 26, d["color"].lightened(0.2))
			var cuantos := 0
			for pu in mundo.pueblos:
				if pu["nacion"] == id:
					cuantos += 1
			var extra := "%d pueblos" % cuantos if not id.begins_with("desconocida") else "pueblos: ???"
			Util.texto(ci, Vector2(caja.end.x - 16 - Util.ancho(extra, 14), y + 8), extra, 14, Datos.GRIS)
			var yy := Util.parrafo(ci, Vector2(xi, y + 36), d["desc"], ancho_txt, 14, Datos.TEXTO, 1.2)
			yy = maxf(yy + 4, caja.end.y - 46)
			if d["riqueza"] > 0 or d["ejercito"] > 0:
				Util.texto(ci, Vector2(xi, yy - 3), "Riqueza", 14, Datos.TEXTO)
				Util.barra(ci, Vector2(xi + 80, yy), d["riqueza"], 5, Datos.ORO, Vector2(20, 10))
				Util.texto(ci, Vector2(xi, yy + 17), "Ejército", 14, Datos.TEXTO)
				Util.barra(ci, Vector2(xi + 80, yy + 20), d["ejercito"], 5, Color("d6503e"), Vector2(20, 10))
			else:
				Util.texto(ci, Vector2(xi, yy), "Riqueza: ???   Ejército: ???", 14, Datos.GRIS)
			_boton_info(ci, Rect2(caja.end.x - 150, y + 32, 134, 30), "Atacar", "aviso",
					"Para atacar una nación grande necesitás más nivel (próximamente)", false, Color("d6503e"), true)
		"pueblo":
			var pu: Dictionary = mundo.pueblos[seleccion["id"]]
			var nacion: String = pu["nacion"]
			var oculto := nacion.begins_with("desconocida")
			var clase: String = ["", "Aldea", "Pueblo", "Villa"][pu["tam"]]
			var color := Color("b8b2a0")
			var de_quien := "%s libre: no es de ningún reino" % clase
			if nacion != "":
				color = Datos.NACIONES[nacion]["color"]
				de_quien = "%s de %s" % [clase, Datos.NACIONES[nacion]["nombre"]]
			Util.titulo(ci, Vector2(xi, y - 2), "???" if oculto else pu["nombre"], 26, Datos.TEXTO)
			Util.texto(ci, Vector2(caja.end.x - 16 - Util.ancho(clase, 14), y + 8), clase, 14, Datos.GRIS)
			ci.draw_circle(Vector2(xi + 6, y + 46), 6, color, true, -1, true)
			Util.texto(ci, Vector2(xi + 18, y + 36), de_quien, 16, color.lightened(0.3), -1, true)
			if oculto:
				Util.parrafo(ci, Vector2(xi, y + 64), "Nadie que haya entrado en la niebla volvió para contar cómo se llama este lugar.",
						ancho_txt, 14, Datos.GRIS, 1.2)
			else:
				var i_pu := int(seleccion["id"])
				var tuyo := Imperio.es_tuyo(estado, i_pu)
				var gs := Imperio.guerreros_de(estado, i_pu, pu)
				Util.texto(ci, Vector2(xi, y + 62), "Habitantes: %d  ·  Guerreros: %d" % [pu["habitantes"], gs], 15, Datos.TEXTO, -1, true)
				var nc := mundo.niveles_de_casas(pu)
				Util.texto(ci, Vector2(xi, y + 84), "Casas: %d de nivel 1, %d de nivel 2, %d de nivel 3" % nc, 14, Datos.GRIS)
				var fama: String = "Lo conquistaste: es tuyo." if tuyo else pu["fama"]
				var yy := Util.parrafo(ci, Vector2(xi, y + 106), fama, ancho_txt, 14, COLOR_MIO if tuyo else Datos.GRIS, 1.2)
				if i_pu in _clientes():
					Util.texto(ci, Vector2(xi, yy + 4), "Te compra comida a %.2f de oro cada una" % Imperio.precio_comida(pu, aldea), 14, Color("8fd06a"))
				var rb := Rect2(xi, caja.end.y - 50, ancho_txt, 36)
				if not tuyo:
					var motivo := Imperio.puede_atacar(estado, i_pu, pu)
					if motivo == "" or motivo.begins_with("No tenés"):
						var g := Imperio.premio(pu)
						Util.texto(ci, Vector2(xi, rb.position.y - 48), "Si ganás: %d oro, %d madera y %d trigo" % [g["oro"], g["madera"], g["comida"]],
								14, Datos.ORO, -1, true)
						Util.texto(ci, Vector2(xi, rb.position.y - 26), "Poder sumado: vos %d  ·  ellos %d (%d cada uno)" % [Imperio.fuerza_propia(estado),
								Imperio.fuerza_pueblo(estado, i_pu, pu), Imperio.poder_medio(pu)], 14, Color("f0a060"), -1, true)
						var txt := "Atacar  ·  chance de ganar: %d%%" % int(round(Imperio.chance(estado, i_pu, pu) * 100)) if motivo == "" else "Atacar (no tenés guerreros)"
						_boton_info(ci, rb, txt, "atacar", i_pu, motivo == "", Color("d6503e"))
					else:
						Util.parrafo(ci, Vector2(xi, rb.position.y - 40), motivo, ancho_txt, 13, Color("f0a060"), 1.15)
						_boton_info(ci, rb, "Atacar", "aviso", motivo, false, Color("d6503e"), true)
		"lugar":
			var lugar: String = seleccion["id"]
			Util.titulo(ci, Vector2(xi, y - 2), lugar, 26, Datos.TEXTO)
			var subs := {
				"Isla de Cristal": "Aquí vive el Gran Maestro del Cristal.",
				"Grandes Murallas Cho": "Las murallas que rodean Chochocity. Nadie entra y nadie sale.",
				"Picos nevados": "Cumbres heladas. Ningún palito puede cruzarlas.",
				"Montañas": "Roca y precipicios: los palitos tienen que rodearlas.",
				"Sierras": "Colinas de piedra entre los valles.",
				"Playa": "Arena, caracoles y olas.",
				"Bosque": "Un bosque espeso, lejos de todo reino.",
				"Bosque nevado": "Pinos cubiertos de nieve, en el norte helado.",
				"Tundra nevada": "El norte helado: frío, viento y silencio.",
			}
			var sub: String = subs.get(lugar, "Tierras salvajes que no son de ningún reino.")
			Util.parrafo(ci, Vector2(xi, y + 38), sub, ancho_txt, 15, Datos.GRIS, 1.2)


func _dibujar_pausa(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, Datos.ANCHO, Datos.ALTO), Color(0, 0, 0, 0.6))
	var caja := Rect2(Datos.ANCHO / 2.0 - 260, Datos.ALTO / 2.0 - 190, 520, 380)
	Util.marco(ci, caja, 18, 14)
	Util.titulo_centrado(ci, caja.position.y + 22, "PAUSA", 44, Datos.ORO)
	rects_pausa.clear()
	for i in OPCIONES_PAUSA.size():
		var r := Rect2(caja.position.x + 50, caja.position.y + 100 + i * 66, caja.size.x - 100, 54)
		Util.boton(ci, r, OPCIONES_PAUSA[i], i == pausa_sel, true, 22)
		rects_pausa.append(r)


# ------------------------------------------------- capturas (para pruebas)
# Si el juego se abre con "-- --recorrido=CARPETA", saca fotos del mapa y de las ventanas.
func _recorrido_de_capturas() -> void:
	var carpeta := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--recorrido="):
			carpeta = a.substr(12)
	if carpeta == "":
		return
	# una sabana (para mostrar las acacias)
	var sabana := aldea
	for a in mundo.arboles:
		if a[2] in Mundo.ARBOL_ACACIA and mundo.objetos_en(Rect2(a[0] - Vector2(200, 120), Vector2(400, 240))).size() > 25:
			sabana = a[0]
			break
	# [archivo, cámara, zoom, ventana, vista política, hora, selección, qué preparar]
	var pasos := [
		["1_celeste", aldea + Vector2(0, 60), 2.0, "", false, 10.0, {}, "tutorial0"],
		["1b_salteado", aldea, 2.0, "", false, 10.0, {}, "saltear"],
		["2_celeste_ayuntamiento", aldea + Vector2(0, 30), 1.3, "", false, 10.0, {}, "tutorial3"],
		["3_celeste_palito", aldea, 2.6, "", false, 10.0, {}, "tutorial5"],
		["4_celeste_granjero", aldea, 2.6, "", false, 10.0, {}, "tutorial6"],
		["5_aldea", aldea + Vector2(0, 10), 1.9, "", false, 14.0, {}, "construir_todo"],
		["6_casa_de", aldea, 1.9, "", false, 14.0, {}, "casa"],
		["6b_contenedor", aldea, 2.4, "", false, 14.0, {}, "contenedor"],
		["6c_contenedor2", aldea, 2.4, "", false, 21.5, {}, "contenedor2"],
		["6d_menu", aldea, 1.9, "", false, 14.0, {}, "menu"],
		["6e_ayuntamiento", aldea, 2.0, "", false, 14.0, {}, "ayuntamiento"],
		["6f_palitos", aldea, 1.9, "palitos", false, 14.0, {}, ""],
		["6g_transformar", aldea, 1.9, "palitos", false, 14.0, {}, "transformar"],
		["7_comercio", aldea, 1.9, "", false, 14.0, {}, "comercio"],
		["8_carrito", aldea, 1.3, "", false, 14.0, {}, "carrito"],
		["9_pueblo_chico", aldea, 1.7, "", false, 14.0, {}, "pueblo_chico"],
		["10_batalla", aldea, 1.9, "", false, 14.0, {}, "batalla"],
		["11_pueblo_grande", aldea, 1.6, "", false, 14.0, {}, "pueblo_grande"],
		["12_ajustes", aldea, 1.9, "", false, 14.0, {}, "ajustes"],
		["13_te_atacan", aldea, 1.8, "", false, 14.0, {}, "te_atacan"],
	]
	var chico := -1
	for i in _clientes():
		if int(mundo.pueblos[i]["tam"]) == 1:
			chico = i
			break
	if chico < 0:
		for i in mundo.pueblos.size():
			if int(mundo.pueblos[i]["tam"]) == 1 and (chico < 0 or aldea.distance_to(mundo.pueblos[i]["pos"]) < aldea.distance_to(mundo.pueblos[chico]["pos"])):
				chico = i
	for p in pasos:
		cam = p[1]
		zoom = p[2]
		zoom_obj = p[2]
		politica = p[4]
		mundo.set_politica(politica)
		pantallas.abierta = ""
		pantallas.queue_redraw()
		if p[3] != "":
			pantallas.abrir(p[3])
		estado["hora"] = p[5]
		seleccion = p[6].duplicate()
		tutorial = -1
		menu_construir = false
		colocando = ""
		ajustes_abierto = false
		comercio_abierto = false
		raton = Vector2(500, 300)
		match p[7]:
			"transformar":
				for h in estado["habitantes"]:
					if str(h["oficio"]) == "palito":
						pantallas.transformar_id = int(h["id"])
						break
			"saltear":   # prueba saltearlo, saca la foto y más abajo se deshace
				print("produce sin nada: ", Imperio.produccion(estado))
				_saltar_tutorial()
				print("salteado: ", estado["edificios"], " oro ", estado["oro"], " piedra ", estado["piedra"], " produce ", Imperio.produccion(estado))
				zoom = 2.0
			"tutorial0":
				tutorial = 0
			"tutorial3":
				tutorial = 3
				menu_construir = true
			"tutorial5":
				for tipo in ["ayuntamiento", "contenedor", "campo"]:   # lo que pusiste en los pasos anteriores
					for intento in 300:
						var q := aldea + Vector2.from_angle(intento * 0.7) * (0.0 if tipo == "ayuntamiento" and intento == 0 else 70.0 + intento)
						if Aldea.puede_construir(estado, tipo, q, mundo) == "":
							Aldea.construir(estado, tipo, q)
							break
				aldea = Aldea.pos_aldea(estado)
				tutorial = PASO_PALITO - 1
				_siguiente_paso()
				zoom = zoom_obj
			"tutorial6":
				tutorial = PASO_PALITO - 1
				_siguiente_paso()
				zoom = zoom_obj
				for h in estado["habitantes"]:
					if str(h["oficio"]) == "palito":
						seleccion = {"tipo": "palito", "id": int(h["id"])}
						break
				tutorial = PASO_PALITO + 1
			"casa":
				for i in estado["edificios"].size():
					if estado["edificios"][i]["tipo"] == "casa" and not Aldea.vecinos(estado, i).is_empty():
						seleccion = {"tipo": "edificio", "id": i}
						cam = Aldea.pos_de(estado["edificios"][i]) + Vector2(150, 0)
						break
			"comercio":
				comercio_abierto = true
			"ayuntamiento":
				seleccion = _sel_ayuntamiento()
			"menu":
				menu_construir = true
				raton = Vector2(360, 34)   # sobre la barra de oro, para ver el cartelito
			"contenedor", "contenedor2":
				for i in estado["edificios"].size():
					var ed: Dictionary = estado["edificios"][i]
					if ed["tipo"] != "contenedor":
						continue
					seleccion = {"tipo": "edificio", "id": i}
					cam = Aldea.pos_de(ed) + Vector2(100, -10)
					if p[7] == "contenedor2":   # de verdad: se paga de a poco hasta subir de nivel
						while int(ed["nivel"]) == 1:
							print("mejora: ", Aldea.puede_mejorar(estado, ed), " subió=", Aldea.mejorar(estado, ed), " falta=", Aldea.falta_oro(ed))
							estado["oro"] = 0
							Aldea.sumar_oro(estado, 5000)
						print("tope ", Aldea.capacidad_oro(estado), " oro ", estado["oro"], " chances ", Imperio.chance_entre(20, 15), " ",
								Imperio.chance_entre(15, 15), " ", Imperio.chance_entre(10, 30))
			"te_atacan":
				estado["batalla"] = {}
				_sincronizar_mis_palitos()
				Imperio.empezar_ataque(estado, chico)
				_sincronizar_mis_palitos()
				cam = aldea + Vector2(0, 60)
			"carrito":
				if estado["envios"].is_empty() and not _clientes().is_empty():
					var i_pu: int = _clientes()[0]
					Imperio.vender(estado, i_pu, mundo.pueblos[i_pu], aldea, 20)
					estado["envios"][0]["salida"] = Imperio.ahora(estado) - 1.0
					estado["envios"][0]["llegada"] = Imperio.ahora(estado) + 2.0
				if not estado["envios"].is_empty():
					cam = aldea.lerp(mundo.pueblos[int(estado["envios"][0]["pueblo"])]["pos"], 0.33)
			"pueblo_chico", "batalla":
				seleccion = {"tipo": "pueblo", "id": chico}
				cam = mundo.pueblos[chico]["pos"] + Vector2(120, 20)
				if p[7] == "batalla":
					seleccion = {}
					cam = mundo.pueblos[chico]["pos"] + Vector2(0, 10)
					Imperio.atacar(estado, chico)
					_sincronizar_mis_palitos()
			"pueblo_grande":
				var g := -1
				for i in mundo.pueblos.size():
					if int(mundo.pueblos[i]["tam"]) == 3 and (g < 0 or aldea.distance_to(mundo.pueblos[i]["pos"]) < aldea.distance_to(mundo.pueblos[g]["pos"])):
						g = i
				seleccion = {"tipo": "pueblo", "id": g}
				cam = mundo.pueblos[g]["pos"] + Vector2(120, 10)
			"ajustes":
				ajustes_abierto = true
			"elegir_palito":
				for id in mis_palitos:
					seleccion = {"tipo": "palito", "id": id}
					cam = mis_palitos[id].pos + Vector2(0, 20)
					break
			"ultra", "baja", "estandar":
				Guardado.ajustes["calidad"] = {"baja": 0, "estandar": 1, "ultra": 2}[p[7]]
				_aplicar_calidad()
				if p[7] == "ultra":
					var mejor_n := -1
					for pa in palitos:
						var n := mundo.objetos_en(Rect2(pa.pos - Vector2(150, 90), Vector2(300, 180))).size()
						if n > mejor_n and pa.nacion == "vittcity":
							mejor_n = n
							cam = pa.pos
			"colocar":
				colocando = "casa"
				raton = Vector2(Datos.MAPA_ANCHO / 2.0 + 120, Datos.ALTO / 2.0 - 20)
			"construir_todo":
				_aldea_de_prueba()
			"bosque":
				var mejor_n := -1
				for pa in palitos:
					var n := mundo.objetos_en(Rect2(pa.pos - Vector2(150, 90), Vector2(300, 180))).size()
					if n > mejor_n and pa.nacion == "vittcity":
						mejor_n = n
						cam = pa.pos
		for i in 20:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(carpeta.path_join(p[0] + ".png"))
		if p[7] == "saltear":
			estado["edificios"] = []
			estado["oro"] = 300
			estado["piedra"] = 60
			t_aviso = 0.0
	get_tree().quit()


# Arma una aldea de ejemplo para las capturas: casas, campos, sala, salón y palitos.
func _aldea_de_prueba() -> void:
	estado["oro"] = 5000
	estado["piedra"] = 5000
	estado["madera"] = 500
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	for tipo in ["ayuntamiento", "contenedor", "entrenamiento", "minita", "casa", "casa", "casa", "casa", "campo", "campo"]:
		for intento in 400:
			var dist := azar.randf_range(80, Aldea.RADIO_ALDEA * 0.75)
			var p := aldea + Vector2.from_angle(azar.randf() * TAU) * Vector2(dist, dist * 0.7)
			if Aldea.puede_construir(estado, tipo, p, mundo) == "":
				Aldea.construir(estado, tipo, p)
				mundo.quitar_arboles(p, Aldea.EDIFICIOS[tipo]["radio"] * 1.3 + 24.0)
				break
	while estado["habitantes"].size() < 6:
		estado["habitantes"].append(Aldea.nuevo_habitante(estado, azar))
	var hs: Array = estado["habitantes"]
	Aldea.jurar(estado, hs[2], "granjero")
	Aldea.jurar(estado, hs[3], "guerrero")
	Aldea.jurar(estado, hs[4], "guerrero")
	Aldea.jurar(estado, hs[5], "minero")
	while estado["habitantes"].size() < 9:   # más guerreros, para ver los duelos
		var g := Aldea.nuevo_habitante(estado, azar)
		estado["habitantes"].append(g)
		Aldea.jurar(estado, g, "guerrero")
	for ed in estado["edificios"]:   # una casa mejorada, de piedra
		if ed["tipo"] == "casa":
			ed["nivel"] = 2
			break
	Aldea.asignar_casas(estado)
	aldea = Aldea.pos_aldea(estado)
	estado["oro"] = 640
	hs[0]["entrenando"] = true
	hs[0]["entreno"] = 2
	hs[1]["entrenando"] = true
	Aldea.sincronizar(estado)
	_sincronizar_mis_palitos()
	for h in hs:   # que se vean cerca de la cámara
		var pm: PalitoMapa = mis_palitos[int(h["id"])]
		pm.pos = pm.casa + Vector2(azar.randf_range(-60, 60), azar.randf_range(-30, 30))
