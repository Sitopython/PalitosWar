# Sistema de guardado (autoload "Guardado").
# La partida se guarda como JSON en user://partida1.json
# (en Windows: %APPDATA%\Godot\app_userdata\Palitos War\partida1.json).
extends Node

const RUTA := "user://partida1.json"
const VERSION := 8 # v3: un solo continente grande. v4: tu aldea. v5: prosperidad más baja y tutorial guiado. v6: comercio y guerras
const RUTA_AJUSTES := "user://ajustes.cfg"

# Partida en curso. El menú y la pantalla del nombre la llenan antes de abrir el mapa.
var estado: Dictionary = {}
# Ajustes de esta compu (no de la partida): calidad 0 baja, 1 estándar, 2 ultra.
var ajustes := {"calidad": 1, "territorio": true, "volumen": 2}


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_AJUSTES) == OK:
		ajustes["calidad"] = clampi(int(cfg.get_value("graficos", "calidad", 1)), 0, 2)
		ajustes["territorio"] = bool(cfg.get_value("mapa", "territorio", true))
		ajustes["volumen"] = clampi(int(cfg.get_value("sonido", "volumen", 2)), 0, 3)


func guardar_ajustes() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graficos", "calidad", ajustes["calidad"])
	cfg.set_value("mapa", "territorio", ajustes["territorio"])
	cfg.set_value("sonido", "volumen", ajustes["volumen"])
	cfg.save(RUTA_AJUSTES)


func nuevo_estado(nombre_imperio: String) -> Dictionary:
	var unidades := {}
	for id in Datos.UNIDADES:
		unidades[id] = 0
	return {
		"version": VERSION,
		"nombre_imperio": nombre_imperio,
		"semilla": Datos.SEMILLA_MUNDO,
		"camara": [Datos.MUNDO.x / 2.0, Datos.MUNDO.y / 2.0],
		"zoom": Datos.ZOOM_MIN,
		"dia": 1,
		"hora": 8.0,            # hora del día (0 a 24), para el ciclo de día y noche
		"tiempo_jugado": 0.0,
		"vista_politica": false,
		# economía
		"oro": 300,
		"comida": 60,
		"piedra": 60,
		"madera": 60,
		"unidades": unidades,       # cuántos hay de cada tipo (sale de "habitantes")
		"progreso_nacimiento": 0.0,
		# tu aldea: la fogata, lo que construiste y cada uno de tus palitos
		"aldea": [],                # [x, y] de la fogata; vacío hasta que empieza la partida
		"edificios": [],            # {tipo, x, y, nivel}
		"habitantes": [],           # {id, nombre, apt, oficio, entreno, progreso, entrenando, dia}
		"prox_id": 1,
		"tutorial_visto": false,
		# comercio y guerras
		"envios": [],               # carritos con comida en camino: {pueblo, comida, oro, salida, llegada}
		"pueblos": {},              # lo que cambió en cada pueblo: "número" -> {tuyo, guerreros}
		"batalla": {},              # {pueblo, fin} mientras tus guerreros pelean
		"ataque": {},               # {pueblo, fin} cuando un pueblo te ataca a vos
		"ultimo_ataque": 0,         # día del último ataque que recibiste
		# héroes conseguidos en la ruleta
		"heroes": [],
		"piedra_cian": "ataque",
		"tiradas": 0,
	}


func existe() -> bool:
	return FileAccess.file_exists(RUTA)


func guardar(datos: Dictionary) -> void:
	var copia := datos.duplicate(true)
	copia["guardado_en"] = Time.get_datetime_string_from_system(false, true)
	var archivo := FileAccess.open(RUTA, FileAccess.WRITE)
	if archivo == null:
		push_error("No se pudo guardar la partida: %s" % FileAccess.get_open_error())
		return
	archivo.store_string(JSON.stringify(copia, "\t"))
	archivo.close()


# El Salón del Juramento ya no existe: se saca de las partidas viejas y se devuelve lo que costó.
# Las casas de los palitos se guardan por número de edificio, así que hay que correr los números.
func _sacar_salones(e: Dictionary) -> void:
	var i := 0
	while i < e["edificios"].size():
		if e["edificios"][i]["tipo"] != "juramento":
			i += 1
			continue
		e["edificios"].remove_at(i)
		e["oro"] += 120
		e["piedra"] += 30
		for h in e["habitantes"]:
			if h["casa"] > i:
				h["casa"] -= 1


# Devuelve la partida guardada, o un diccionario vacío si no hay.
func cargar() -> Dictionary:
	if not existe():
		return {}
	var archivo := FileAccess.open(RUTA, FileAccess.READ)
	if archivo == null:
		return {}
	var datos = JSON.parse_string(archivo.get_as_text())
	if typeof(datos) != TYPE_DICTIONARY:
		return {}
	# Arranca de una partida nueva y pisa con lo guardado (por si faltan campos,
	# por ejemplo si la partida es de la versión vieja en pixel art).
	var base := nuevo_estado(str(datos.get("nombre_imperio", "Imperio Palito")))
	var version := int(datos.get("version", 1))
	if version < 3:
		datos.erase("camara")   # el mundo nuevo tiene otro tamaño
	if version < 5:
		datos["tutorial_visto"] = false   # Celeste te muestra el tutorial nuevo
		datos["rehacer_prosperidad"] = true
	if version < 8:
		datos["tutorial_visto"] = false   # v8: el oro ya no aparece solo, Celeste lo explica
	datos.erase("version")
	var unidades: Dictionary = base["unidades"]
	if datos.has("unidades") and typeof(datos["unidades"]) == TYPE_DICTIONARY:
		for id in datos["unidades"]:
			if unidades.has(id):
				unidades[id] = int(datos["unidades"][id])
		datos.erase("unidades")
	base.merge(datos, true)
	base["unidades"] = unidades
	# JSON guarda todos los números como decimales: los pasamos a enteros.
	for k in ["dia", "semilla", "oro", "comida", "piedra", "madera", "tiradas", "prox_id"]:
		base[k] = int(base[k])
	base["hora"] = fposmod(float(base["hora"]), 24.0)
	for k in ["aldea", "edificios", "habitantes"]:
		if typeof(base[k]) != TYPE_ARRAY:
			base[k] = []
	if base["aldea"].size() != 2:
		base["aldea"] = []
	if typeof(base["envios"]) != TYPE_ARRAY:
		base["envios"] = []
	for k in ["pueblos", "batalla", "ataque"]:
		if typeof(base[k]) != TYPE_DICTIONARY:
			base[k] = {}
		if not base[k].is_empty() and base[k].has("pueblo"):
			base[k]["pueblo"] = int(base[k]["pueblo"])
	base["ultimo_ataque"] = int(base["ultimo_ataque"])
	for env in base["envios"]:
		env["pueblo"] = int(env["pueblo"])
	for ed in base["edificios"]:
		ed["nivel"] = int(ed["nivel"])
		ed["aportado"] = int(ed.get("aportado", 0))   # oro que ya pusiste en su próxima mejora
	for h in base["habitantes"]:
		h["id"] = int(h["id"])
		h["entreno"] = int(h.get("entreno", 0))
		h["entrenando"] = bool(h.get("entrenando", false))
		h["casa"] = int(h.get("casa", -1))
		for o in h["apt"]:
			h["apt"][o] = int(h["apt"][o])
	_sacar_salones(base)
	base["zoom"] = clampf(float(base["zoom"]), Datos.ZOOM_MIN, Datos.ZOOM_MAX)
	var lista: Array = []
	for h in base["heroes"]:
		if Datos.HEROES.has(str(h)):
			lista.append(str(h))
	base["heroes"] = lista
	return base
