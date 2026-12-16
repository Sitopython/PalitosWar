# Reglas de tu aldea: los edificios que construís y cada uno de tus palitos.
# Todo trabaja sobre el diccionario de la partida (Guardado.estado).
#
# Cada palito nace con su "prosperidad": qué tan bueno sería como guerrero, granjero o minero
# (de 0 a 100). Con el Ayuntamiento en nivel 1, casi siempre sale entre 0 y 10, a veces entre
# 10 y 20, muy pocas veces entre 20 y 30, y nunca más de 30. Mejorar el Ayuntamiento (todavía no
# se puede) va a subir ese tope. Además:
# - cada Campo sube un poquito la prosperidad de granjero de los que nacen,
# - cada Sala de entrenamiento sube un poquito la de guerrero.
# En la Sala de entrenamiento un palito sube hasta 5 niveles su prosperidad de guerrero.
# Desde la ventana Palitos (o tocándolo en el mapa) se transforma en guerrero, en granjero
# (hace falta un Campo) o en minero (hace falta una Minita).
# Los costos son [oro, piedra] o [oro, piedra, madera].
extends RefCounted

const RADIO_ALDEA := 420.0          # se puede construir hasta esta distancia del Ayuntamiento
const LUGARES_FOGATA := 2           # los dos primeros palitos viven en el Ayuntamiento
const HORAS_POR_NIVEL := 8.0        # horas de entrenamiento para subir un nivel
const NIVELES_ENTRENAMIENTO := 5    # máximo de niveles que da la Sala de entrenamiento
const PUNTOS_POR_NIVEL := 5         # cada nivel suma esto de prosperidad de guerrero
const OFICIOS := ["guerrero", "granjero", "minero"]
const UNIDAD_DE_OFICIO := {"guerrero": "guerrero", "granjero": "granjero1", "minero": "minero1"}

const EDIFICIOS := {
	"casa": {"nombre": "Casa", "costo": [30, 0, 10], "radio": 15.0,
		"desc": "Hogar para tus palitos. Nivel 1: 1 habitante; nivel 2: 4. Sin lugar no nacen palitos nuevos.",
		"capacidad": [0, 1, 4], "mejora": [0, [150, 25]]},
	"campo": {"nombre": "Campo", "costo": [15, 0], "radio": 21.0,
		"desc": "Un campo de trigo. Con un campo tus palitos pueden ser granjeros, que dan comida."},
	"entrenamiento": {"nombre": "Sala de entrenamiento", "costo": [80, 0, 20], "radio": 23.0,
		"desc": "Entrena palitos: suben hasta 5 niveles de prosperidad de guerrero. Más salas, mejores guerreros nacen.",
		"cupo": [0, 2, 4]},
	"minita": {"nombre": "Minita", "costo": [60, 0], "radio": 18.0,
		"desc": "Una mina chiquita. Con ella tus palitos pueden ser mineros, que sacan oro y piedra."},
	"contenedor": {"nombre": "Contenedor de oro", "costo": [0, 0], "radio": 17.0, "unico": true,
		"desc": "Acá se guarda tu oro. Nivel 1: hasta 1000; nivel 2: hasta 2000. Cuando está lleno, no entra más. Por ahora podés tener uno solo.",
		"guarda": [0, 1000, 2000], "mejora": [0, [2000, 0]]},
	"ayuntamiento": {"nombre": "Ayuntamiento", "costo": [100, 40], "radio": 21.0, "unico": true,
		"desc": "El centro de tu aldea: ahí viven tus 2 primeros palitos. Decide cuántas casas podés tener y qué tan buenos nacen.",
		"mejora": [0, [15000, 1500]]},
}
# Mejoras que todavía se pueden hacer (más niveles: más adelante).
const NIVEL_MAXIMO := {"casa": 2, "ayuntamiento": 2, "contenedor": 2}
const ORO_SIN_CONTENEDOR := 300     # lo que podés guardar antes de construir el Contenedor
# Casas que podés tener según el nivel del Ayuntamiento (sin Ayuntamiento cuenta como nivel 1).
const CASAS_MAXIMAS := [3, 3, 6, 10, 15]
# Lo que cuesta que un palito tome un oficio: el minero es el más caro porque da oro directo.
const COSTO_OFICIO := {"guerrero": [25, 0], "granjero": [10, 0], "minero": [45, 10]}
const ORDEN := ["casa", "campo", "minita", "contenedor", "entrenamiento", "ayuntamiento"]
# prosperidad máxima al nacer según el nivel del Ayuntamiento (sin Ayuntamiento cuenta como nivel 1)
const TOPE_AYUNTAMIENTO := [30, 30, 45, 60, 80]

const NOMBRES := ["Ramón", "Astillo", "Palitín", "Tito", "Rulo", "Pocho", "Chispa", "Nacho", "Lalo", "Tomi",
	"Fito", "Beto", "Coco", "Juancho", "Lucho", "Pipo", "Toto", "Rama", "Mimbre", "Tallo", "Brote", "Nudo",
	"Leño", "Varilla", "Fósforo", "Tronquito", "Ñato", "Cacho", "Quique", "Manolo", "Rufino", "Ciro",
	"Lola", "Pepa", "Tina", "Nina", "Rita", "Coca", "Mora", "Ramita", "Hojita", "Juana", "Dora", "Flor",
	"Roberto", "Ernesto", "Gustavo", "Horacio", "Aníbal", "Teodoro", "Bautista", "Felipe", "Simón", "Marcos",
	"Olga", "Berta", "Clara", "Elsa", "Irma", "Marta", "Sofía", "Agustina", "Valentina", "Paloma", "Chiqui",
	"Cholo", "Pancho", "Tano", "Rocco", "Bruno", "Lorenzo", "Ofelia", "Remedios", "Zulema"]


static func pos_aldea(e: Dictionary) -> Vector2:
	var a: Array = e["aldea"]
	return Vector2(a[0], a[1]) if a.size() == 2 else Vector2.ZERO


static func pos_de(ed: Dictionary) -> Vector2:
	return Vector2(ed["x"], ed["y"])


static func contar(e: Dictionary, tipo: String) -> int:
	var n := 0
	for ed in e["edificios"]:
		if ed["tipo"] == tipo:
			n += 1
	return n


static func capacidad(e: Dictionary) -> int:
	var n := LUGARES_FOGATA
	for ed in e["edificios"]:
		if ed["tipo"] == "casa":
			n += EDIFICIOS["casa"]["capacidad"][int(ed["nivel"])]
	return n


static func cupo_entrenamiento(e: Dictionary) -> int:
	var n := 0
	for ed in e["edificios"]:
		if ed["tipo"] == "entrenamiento":
			n += EDIFICIOS["entrenamiento"]["cupo"][int(ed["nivel"])]
	return n


static func entrenando(e: Dictionary) -> int:
	var n := 0
	for h in e["habitantes"]:
		if h["entrenando"]:
			n += 1
	return n


# El oficio del palito ("palito" si todavía no juró ninguno) y su línea: guerrero, granjero o minero.
static func linea(unidad: String) -> String:
	if unidad.begins_with("granjero"):
		return "granjero"
	if unidad.begins_with("minero"):
		return "minero"
	if unidad == "palito":
		return ""
	return "guerrero"


static func prosperidad(h: Dictionary, oficio: String) -> int:
	return int(h["apt"][oficio])


# Lo que rinde un palito en su oficio: 0.5 con prosperidad 0, 1.5 con prosperidad 100.
static func factor(h: Dictionary) -> float:
	var l := linea(str(h["oficio"]))
	if l == "":
		return 1.0
	return 0.5 + prosperidad(h, l) / 100.0


# ------------------------------------------------------------ nacimientos
static func nuevo_habitante(e: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var apt := prosperidad_al_nacer(e, rng)
	var id := int(e["prox_id"])
	e["prox_id"] = id + 1
	var nombre: String = NOMBRES[rng.randi_range(0, NOMBRES.size() - 1)]
	return {"id": id, "nombre": nombre, "apt": apt, "oficio": "palito", "entreno": 0,
		"progreso": 0.0, "entrenando": false, "dia": int(e["dia"])}


static func nivel_ayuntamiento(e: Dictionary) -> int:
	for ed in e["edificios"]:
		if ed["tipo"] == "ayuntamiento":
			return int(ed["nivel"])
	return 1


# 90% entre 0 y 9, 8% entre 10 y 19, 2% entre 20 y 29 (con el Ayuntamiento en nivel 1).
static func _tirada(rng: RandomNumberGenerator) -> int:
	var r := rng.randf()
	if r < 0.90:
		return rng.randi_range(0, 9)
	if r < 0.98:
		return rng.randi_range(10, 19)
	return rng.randi_range(20, 29)


static func prosperidad_al_nacer(e: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var tope: int = TOPE_AYUNTAMIENTO[clampi(nivel_ayuntamiento(e), 0, TOPE_AYUNTAMIENTO.size() - 1)]
	var apt := {}
	for o in OFICIOS:
		apt[o] = _tirada(rng)
	apt["granjero"] = int(apt["granjero"]) + mini(5, contar(e, "campo"))
	apt["guerrero"] = int(apt["guerrero"]) + mini(6, contar(e, "entrenamiento") * 2)
	apt["minero"] = int(apt["minero"]) + mini(5, contar(e, "minita") * 2)
	for o in OFICIOS:
		apt[o] = mini(tope, int(apt[o]))
	return apt


# Las partidas de antes tenían prosperidades muy altas: se vuelven a tirar con las reglas nuevas
# (se respeta lo que ya entrenaron).
static func rehacer_prosperidad(e: Dictionary, rng: RandomNumberGenerator) -> void:
	for h in e["habitantes"]:
		var apt := prosperidad_al_nacer(e, rng)
		apt["guerrero"] = int(apt["guerrero"]) + int(h["entreno"]) * PUNTOS_POR_NIVEL
		h["apt"] = apt


# Pasa los palitos de las partidas viejas (que eran solo números) a palitos con nombre.
static func migrar(e: Dictionary, rng: RandomNumberGenerator) -> void:
	if not e["habitantes"].is_empty():
		return
	for unidad in e["unidades"]:
		for i in int(e["unidades"][unidad]):
			var h := nuevo_habitante(e, rng)
			h["oficio"] = unidad
			e["habitantes"].append(h)
	if e["habitantes"].is_empty():
		for i in 2:
			e["habitantes"].append(nuevo_habitante(e, rng))
	sincronizar(e)


# Las cuentas de unidades (las usa el Árbol de mejoras) salen de los palitos.
static func sincronizar(e: Dictionary) -> void:
	for id in e["unidades"]:
		e["unidades"][id] = 0
	for h in e["habitantes"]:
		var u := str(h["oficio"])
		if e["unidades"].has(u):
			e["unidades"][u] = int(e["unidades"][u]) + 1


static func buscar(e: Dictionary, id: int) -> Dictionary:
	for h in e["habitantes"]:
		if int(h["id"]) == id:
			return h
	return {}


# ------------------------------------------------------------ construir
# "" si te alcanza para ese edificio (y no es uno único que ya tenés); si no, el motivo.
static func puede_elegir(e: Dictionary, tipo: String) -> String:
	if EDIFICIOS[tipo].get("unico", false) and contar(e, tipo) > 0:
		return "Ya tenés %s" % EDIFICIOS[tipo]["nombre"].to_lower()
	if tipo != "ayuntamiento" and contar(e, "ayuntamiento") == 0:
		return "Primero construí el Ayuntamiento"
	if tipo == "casa" and contar(e, "casa") >= casas_maximas(e):
		return "Máximo %d casas: mejorá el Ayuntamiento" % casas_maximas(e)
	return le_falta(e, EDIFICIOS[tipo]["costo"])


# "" si te alcanza para ese costo; si no, qué te falta.
static func le_falta(e: Dictionary, c: Array) -> String:
	var nombres := ["oro", "piedra", "madera"]
	for i in c.size():
		if int(e[nombres[i]]) < int(c[i]):
			return "Te falta " + nombres[i]
	return ""


static func pagar(e: Dictionary, c: Array) -> void:
	var nombres := ["oro", "piedra", "madera"]
	for i in c.size():
		e[nombres[i]] = maxi(0, int(e[nombres[i]]) - int(c[i]))


static func texto_costo(c: Array) -> String:
	var partes := PackedStringArray()
	for i in c.size():
		if int(c[i]) > 0:
			partes.append("%d %s" % [int(c[i]), ["oro", "piedra", "madera"][i]])
	return " · ".join(partes) if not partes.is_empty() else "¡GRATIS!"


# "" si se puede construir ese edificio ahí; si no, el motivo.
static func puede_construir(e: Dictionary, tipo: String, p: Vector2, mundo) -> String:
	var falta := puede_elegir(e, tipo)
	return falta if falta != "" else puede_ubicar(e, tipo, p, mundo)


# Lo mismo, pero solo mira si el lugar sirve.
static func puede_ubicar(e: Dictionary, tipo: String, p: Vector2, mundo) -> String:
	if p.distance_to(pos_aldea(e)) > RADIO_ALDEA:
		return "Muy lejos de tu aldea"
	var radio: float = EDIFICIOS[tipo]["radio"]
	for k in 8:
		var q := p + Vector2.from_angle(TAU * k / 8.0) * Vector2(radio, radio * 0.6)
		if not mundo.caminable(q, "") or mundo.nacion_en(q) != "" or mundo.relieve(q) > 0.42:
			return "Ahí no se puede construir"
	if not mundo.caminable(p, ""):
		return "Ahí no se puede construir"
	for ed in e["edificios"]:
		var r2: float = EDIFICIOS[ed["tipo"]]["radio"]
		if p.distance_to(pos_de(ed)) < radio + r2 + 6.0:
			return "Ya hay algo construido"
	return ""


static func construir(e: Dictionary, tipo: String, p: Vector2) -> void:
	pagar(e, EDIFICIOS[tipo]["costo"])
	e["edificios"].append({"tipo": tipo, "x": p.x, "y": p.y, "nivel": 1})
	if tipo == "ayuntamiento":   # el Ayuntamiento pasa a ser el centro de la aldea
		e["aldea"] = [p.x, p.y]
	asignar_casas(e)


static func casas_maximas(e: Dictionary) -> int:
	return CASAS_MAXIMAS[clampi(nivel_ayuntamiento(e), 0, CASAS_MAXIMAS.size() - 1)]


# ------------------------------------------------------------ mejorar edificios
# Lo que cuesta subir ese edificio al nivel siguiente ([] si todavía no se puede).
static func costo_mejora(ed: Dictionary) -> Array:
	var d: Dictionary = EDIFICIOS[ed["tipo"]]
	if not d.has("mejora") or int(ed["nivel"]) >= int(NIVEL_MAXIMO.get(ed["tipo"], 1)):
		return []
	return d["mejora"][int(ed["nivel"])]


# El oro que ya pusiste en la mejora de un edificio, y el que falta.
static func aportado(ed: Dictionary) -> int:
	return int(ed.get("aportado", 0))


static func falta_oro(ed: Dictionary) -> int:
	var c := costo_mejora(ed)
	return 0 if c.is_empty() else maxi(0, int(c[0]) - aportado(ed))


# Una mejora que cuesta más oro del que te entra en el Contenedor se paga de a poco.
static func de_a_poco(e: Dictionary, ed: Dictionary) -> bool:
	var c := costo_mejora(ed)
	return not c.is_empty() and (int(c[0]) > capacidad_oro(e) or aportado(ed) > 0)


static func puede_mejorar(e: Dictionary, ed: Dictionary) -> String:
	var c := costo_mejora(ed)
	if c.is_empty():
		return "Más niveles: próximamente"
	var alcanza := int(e["oro"]) >= falta_oro(ed)
	if not alcanza and (int(e["oro"]) <= 0 or not de_a_poco(e, ed)):
		return "Te falta oro"
	if alcanza and int(e["piedra"]) < int(c[1]):
		return "Te falta piedra"
	return ""


# Pone el oro que tengas (hasta lo que falta). Devuelve true si el edificio subió de nivel.
static func mejorar(e: Dictionary, ed: Dictionary) -> bool:
	var c := costo_mejora(ed)
	var pago := mini(int(e["oro"]), falta_oro(ed))
	e["oro"] = int(e["oro"]) - pago
	ed["aportado"] = aportado(ed) + pago
	if falta_oro(ed) > 0:
		return false
	e["piedra"] = int(e["piedra"]) - int(c[1])
	ed["nivel"] = int(ed["nivel"]) + 1
	ed["aportado"] = 0
	asignar_casas(e)
	return true


# ------------------------------------------------------------ contenedor de oro
static func capacidad_oro(e: Dictionary) -> int:
	var n := 0
	for ed in e["edificios"]:
		if ed["tipo"] == "contenedor":
			n += int(EDIFICIOS["contenedor"]["guarda"][int(ed["nivel"])])
	return maxi(n, ORO_SIN_CONTENEDOR)


# Suma oro hasta llenar el Contenedor. Si ya tenías de más (partidas viejas) no te saca nada.
# Devuelve cuánto entró de verdad.
static func sumar_oro(e: Dictionary, cantidad: int) -> int:
	var antes := int(e["oro"])
	var entra := clampi(capacidad_oro(e) - antes, 0, maxi(0, cantidad))
	e["oro"] = antes + entra
	return entra


# ------------------------------------------------------------ dónde vive cada uno
# Cada palito vive en una casa ("casa" = número del edificio) o junto a la fogata (-1).
# Los que ya tienen casa se quedan; los nuevos van a la primera casa con lugar.
static func asignar_casas(e: Dictionary) -> void:
	var ocupados := {}
	var edificios: Array = e["edificios"]
	for h in e["habitantes"]:
		var c := int(h.get("casa", -1))
		var valida: bool = c >= 0 and c < edificios.size() and edificios[c]["tipo"] == "casa"
		if valida and int(ocupados.get(c, 0)) < int(EDIFICIOS["casa"]["capacidad"][int(edificios[c]["nivel"])]):
			ocupados[c] = int(ocupados.get(c, 0)) + 1
		else:
			h["casa"] = -1
	for h in e["habitantes"]:
		if int(h["casa"]) >= 0:
			continue
		for i in edificios.size():
			if edificios[i]["tipo"] != "casa":
				continue
			if int(ocupados.get(i, 0)) < int(EDIFICIOS["casa"]["capacidad"][int(edificios[i]["nivel"])]):
				h["casa"] = i
				ocupados[i] = int(ocupados.get(i, 0)) + 1
				break


static func vecinos(e: Dictionary, i_casa: int) -> Array:
	var lista := []
	for h in e["habitantes"]:
		if int(h.get("casa", -1)) == i_casa:
			lista.append(h)
	return lista


# "Casa de Roberto" (el primero que se mudó), o "Casa vacía".
static func nombre_casa(e: Dictionary, i_casa: int) -> String:
	var v := vecinos(e, i_casa)
	return "Casa de %s" % v[0]["nombre"] if not v.is_empty() else "Casa vacía"


static func guerreros(e: Dictionary) -> Array:
	var lista := []
	for h in e["habitantes"]:
		if linea(str(h["oficio"])) == "guerrero":
			lista.append(h)
	return lista


# ------------------------------------------------------------ entrenar y jurar
static func puede_entrenar(e: Dictionary, h: Dictionary) -> String:
	if contar(e, "entrenamiento") == 0:
		return "Primero construí una Sala de entrenamiento"
	if str(h["oficio"]) != "palito":
		return "Ya tiene su oficio"
	if int(h["entreno"]) >= NIVELES_ENTRENAMIENTO:
		return "Ya entrenó los 5 niveles"
	if not h["entrenando"] and entrenando(e) >= cupo_entrenamiento(e):
		return "La sala está llena (%d lugares)" % cupo_entrenamiento(e)
	return ""


# Cada hora del reloj avanza el entrenamiento. Devuelve un aviso si alguien subió de nivel.
static func pasar_hora(e: Dictionary) -> String:
	var aviso := ""
	for h in e["habitantes"]:
		if not h["entrenando"]:
			continue
		h["progreso"] = float(h["progreso"]) + 1.0 / HORAS_POR_NIVEL
		if float(h["progreso"]) >= 1.0:
			h["progreso"] = 0.0
			h["entreno"] = int(h["entreno"]) + 1
			h["apt"]["guerrero"] = mini(100, int(h["apt"]["guerrero"]) + PUNTOS_POR_NIVEL)
			aviso = "%s subió a nivel %d de entrenamiento" % [h["nombre"], h["entreno"]]
			if int(h["entreno"]) >= NIVELES_ENTRENAMIENTO:
				h["entrenando"] = false
				aviso = "%s terminó su entrenamiento" % h["nombre"]
	return aviso


static func costo_juramento(_e: Dictionary, oficio: String) -> Array:
	return COSTO_OFICIO[oficio]


static func puede_jurar(e: Dictionary, h: Dictionary, oficio: String) -> String:
	if str(h["oficio"]) != "palito":
		return "Ya tiene su oficio"
	if oficio == "granjero" and contar(e, "campo") == 0:
		return "Para granjeros hace falta un Campo"
	if oficio == "minero" and contar(e, "minita") == 0:
		return "Para mineros hace falta una Minita"
	var c := costo_juramento(e, oficio)
	if int(e["oro"]) < int(c[0]):
		return "Te falta oro"
	if int(e["piedra"]) < int(c[1]):
		return "Te falta piedra"
	return ""


static func jurar(e: Dictionary, h: Dictionary, oficio: String) -> void:
	var c := costo_juramento(e, oficio)
	e["oro"] = int(e["oro"]) - int(c[0])
	e["piedra"] = int(e["piedra"]) - int(c[1])
	h["oficio"] = UNIDAD_DE_OFICIO[oficio]
	h["entrenando"] = false
	sincronizar(e)


# El oficio que más le conviene a un palito (el de mayor prosperidad).
static func mejor_oficio(h: Dictionary) -> String:
	var mejor := "guerrero"
	for o in OFICIOS:
		if prosperidad(h, o) > prosperidad(h, mejor):
			mejor = o
	return mejor
