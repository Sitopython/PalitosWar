# Reglas de tu imperio: recursos por día, mejoras de palitos, héroes y poder militar.
# Todo trabaja sobre el diccionario de la partida (Guardado.estado).
extends RefCounted

const Aldea = preload("res://scripts/aldea.gd")

const DIAS_POR_PALITO := 4.0
const COMIDA_POR_PALITO := 15
const MAX_CARRITOS := 3
const HORAS_BATALLA := 4.0


# ------------------------------------------------------------ comercio
# Cuánto oro te da un pueblo por cada comida: los más grandes, los de un reino y los
# más lejanos pagan más (pero el carrito tarda más en llegar).
static func precio_comida(pu: Dictionary, desde: Vector2) -> float:
	var d: float = desde.distance_to(pu["pos"])
	var p := 0.4 + 0.1 * int(pu["tam"]) + (0.15 if pu["nacion"] != "" else 0.0) + minf(0.4, d / 5000.0)
	return snappedf(p, 0.05)


static func horas_de_viaje(pu: Dictionary, desde: Vector2) -> float:
	return maxf(2.0, desde.distance_to(pu["pos"]) / 150.0)


static func ahora(e: Dictionary) -> float:
	return (int(e["dia"]) - 1) * 24.0 + float(e["hora"])


static func puede_vender(e: Dictionary, cantidad: int) -> String:
	if cantidad <= 0 or int(e["comida"]) < cantidad:
		return "No tenés esa comida"
	if e["envios"].size() >= MAX_CARRITOS:
		return "Ya hay %d carritos en camino" % MAX_CARRITOS
	return ""


static func vender(e: Dictionary, i_pueblo: int, pu: Dictionary, desde: Vector2, cantidad: int) -> void:
	e["comida"] = int(e["comida"]) - cantidad
	var oro := int(round(cantidad * precio_comida(pu, desde)))
	e["envios"].append({"pueblo": i_pueblo, "comida": cantidad, "oro": oro,
		"salida": ahora(e), "llegada": ahora(e) + horas_de_viaje(pu, desde)})


# Los carritos que ya llegaron pagan. Devuelve un aviso (o "").
static func cobrar_envios(e: Dictionary, pueblos: Array) -> String:
	var aviso := ""
	var quedan := []
	for env in e["envios"]:
		if ahora(e) >= float(env["llegada"]):
			var entro := Aldea.sumar_oro(e, int(env["oro"]))
			aviso = "El carrito llegó a %s: +%d de oro" % [pueblos[int(env["pueblo"])]["nombre"], entro]
			if entro < int(env["oro"]):
				aviso += " (no entra más)"
		else:
			quedan.append(env)
	e["envios"] = quedan
	return aviso


# ------------------------------------------------------------ guerras
static func conquistados(e: Dictionary) -> Array:
	var lista := []
	for k in e["pueblos"]:
		if e["pueblos"][k].get("tuyo", false):
			lista.append(int(k))
	return lista


# Los guerreros que le quedan a un pueblo (si lo atacaste cambia).
static func guerreros_de(e: Dictionary, i_pueblo: int, pu: Dictionary) -> int:
	var k := str(i_pueblo)
	if e["pueblos"].has(k):
		return int(e["pueblos"][k].get("guerreros", pu["guerreros"]))
	return int(pu["guerreros"])


static func es_tuyo(e: Dictionary, i_pueblo: int) -> bool:
	return e["pueblos"].get(str(i_pueblo), {}).get("tuyo", false)


# El poder de un guerrero es su prosperidad de guerrero (al menos 1).
static func poder_guerrero(h: Dictionary) -> int:
	return maxi(1, Aldea.prosperidad(h, "guerrero"))


# En una batalla se suma el poder de todos los guerreros de cada lado.
static func fuerza_propia(e: Dictionary) -> int:
	var f := 0
	for h in Aldea.guerreros(e):
		f += poder_guerrero(h)
	return f


# El poder promedio de los guerreros de un pueblo: de 4 a 12 en las aldeas, más en los grandes.
static func poder_medio(pu: Dictionary) -> int:
	var base := 4.0 + clampf((float(pu["defensa"]) - 0.55) / 0.4, 0.0, 1.0) * 8.0
	return int(round(base * [1.0, 1.0, 2.5, 5.0][int(pu["tam"])]))


static func fuerza_pueblo(e: Dictionary, i_pueblo: int, pu: Dictionary) -> int:
	return guerreros_de(e, i_pueblo, pu) * poder_medio(pu)


static func puede_atacar(e: Dictionary, i_pueblo: int, pu: Dictionary) -> String:
	if int(pu["tam"]) > 1:
		return "Para atacar pueblos grandes necesitás más nivel (próximamente)"
	if es_tuyo(e, i_pueblo):
		return "Este pueblo ya es tuyo"
	if not e["batalla"].is_empty() or not e["ataque"].is_empty():
		return "Ya estás en una batalla"
	if Aldea.guerreros(e).is_empty():
		return "No tenés guerreros: elegí un palito y hacelo Guerrero"
	return ""


# Chances de ganar, de 0 a 1. Con el mismo poder sumado es 50%; cuanta más diferencia hay, más
# sube o baja (el doble de poder: 83%). Siempre queda al menos un 5% de sorpresa.
static func chance_entre(a: int, b: int) -> float:
	if a <= 0:
		return 0.0
	if b <= 0:
		return 1.0
	return clampf(0.5 + float(a - b) / float(a + b), 0.05, 0.95)


static func chance(e: Dictionary, i_pueblo: int, pu: Dictionary) -> float:
	return chance_entre(fuerza_propia(e), fuerza_pueblo(e, i_pueblo, pu))


static func atacar(e: Dictionary, i_pueblo: int) -> void:
	e["batalla"] = {"pueblo": i_pueblo, "fin": ahora(e) + HORAS_BATALLA}


# El oro que guarda un pueblo: los que tienen más gente y los más grandes tienen más.
static func oro_de(pu: Dictionary) -> int:
	return (300 + int(pu["habitantes"]) * 3) * int(pu["tam"])


# Lo que ganás en una guerra: la mitad del oro del pueblo, y además madera y trigo.
# Si te defendiste en tu aldea es la mitad de eso (parte = 0.5).
static func premio(pu: Dictionary, parte: float = 1.0) -> Dictionary:
	var hab := int(pu["habitantes"])
	return {"oro": int(oro_de(pu) / 2 * parte), "madera": int((20 + hab / 4) * parte), "comida": int((30 + hab / 3) * parte)}


static func _cobrar_premio(e: Dictionary, pu: Dictionary, parte: float) -> Dictionary:
	var g := premio(pu, parte)
	g["oro"] = Aldea.sumar_oro(e, g["oro"])   # solo lo que entra en el Contenedor
	e["madera"] = int(e["madera"]) + g["madera"]
	e["comida"] = int(e["comida"]) + g["comida"]
	return g


static func texto_premio(g: Dictionary) -> String:
	return "+%d oro, +%d madera, +%d trigo" % [g["oro"], g["madera"], g["comida"]]


# Termina la batalla. Devuelve {gano, muertos (nombres), premio, perdido}.
static func resolver_batalla(e: Dictionary, pu: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var i_pueblo := int(e["batalla"]["pueblo"])
	var p := chance(e, i_pueblo, pu)
	var gano := rng.randf() < p
	var muertos := _bajas(e, gano, p, rng)
	var oro_perdido := 0
	if not gano:   # si perdés, se llevan la mitad de tu oro
		oro_perdido = int(e["oro"]) / 2
		e["oro"] = int(e["oro"]) - oro_perdido
	var k := str(i_pueblo)
	if not e["pueblos"].has(k):
		e["pueblos"][k] = {}
	var ganado := {}
	if gano:
		ganado = _cobrar_premio(e, pu, 1.0)
		e["pueblos"][k] = {"tuyo": true, "guerreros": 0}
	else:
		# perdieron algunos también
		e["pueblos"][k]["guerreros"] = maxi(1, guerreros_de(e, i_pueblo, pu) - rng.randi_range(0, 2))
	e["batalla"] = {}
	Aldea.sincronizar(e)
	Aldea.asignar_casas(e)
	return {"gano": gano, "muertos": muertos, "premio": ganado,"perdido": oro_perdido}


# Los guerreros que caen. Si perdés, muere entre el 30% y el 60% de los que pelearon (al menos 1).
# Si ganás, cae alguno según lo difícil que fue. Caen primero los de menos poder.
static func _bajas(e: Dictionary, gano: bool, chance_ganar: float, rng: RandomNumberGenerator) -> Array:
	var mios := Aldea.guerreros(e)
	mios.sort_custom(func(a, b): return poder_guerrero(a) < poder_guerrero(b))
	var n := 0
	if gano:
		for h in mios:
			if rng.randf() < (1.0 - chance_ganar) * 0.35:
				n += 1
	elif not mios.is_empty():
		n = maxi(1, int(round(mios.size() * rng.randf_range(0.3, 0.6))))
	var muertos := []
	for i in mini(n, mios.size()):
		muertos.append(mios[i]["nombre"])
		e["habitantes"].erase(mios[i])
	return muertos


# ------------------------------------------------------------ te atacan
# Muy de vez en cuando un pueblo vecino te ataca: nunca antes del día 12 y con al menos
# 12 días entre un ataque y otro. Cada día después de eso hay un 6% de chance.
const DIA_PRIMER_ATAQUE := 12
const DIAS_ENTRE_ATAQUES := 12
const CHANCE_ATAQUE := 0.06


# Se llama una vez por día. Devuelve el número del pueblo que te ataca, o -1.
static func quien_ataca(e: Dictionary, vecinos: Array, pueblos: Array, rng: RandomNumberGenerator) -> int:
	var dia := int(e["dia"])
	if dia < DIA_PRIMER_ATAQUE or dia - int(e.get("ultimo_ataque", 0)) < DIAS_ENTRE_ATAQUES:
		return -1
	if not e["ataque"].is_empty() or not e["batalla"].is_empty() or rng.randf() >= CHANCE_ATAQUE:
		return -1
	var candidatos := []
	for i in vecinos:
		if not es_tuyo(e, i) and guerreros_de(e, i, pueblos[i]) > 0:
			candidatos.append(i)
	if candidatos.is_empty():
		return -1
	return candidatos[rng.randi_range(0, candidatos.size() - 1)]


static func empezar_ataque(e: Dictionary, i_pueblo: int) -> void:
	e["ataque"] = {"pueblo": i_pueblo, "fin": ahora(e) + HORAS_BATALLA}
	e["ultimo_ataque"] = int(e["dia"])


# Tus guerreros defienden la aldea. Si no tenés guerreros, perdés.
static func resolver_ataque(e: Dictionary, pu: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var i_pueblo := int(e["ataque"]["pueblo"])
	var p := chance(e, i_pueblo, pu)   # la misma cuenta que cuando atacás vos
	var gano := rng.randf() < p
	var muertos := _bajas(e, gano, p, rng)
	var perdido := 0
	var ganado := {}
	if gano:
		ganado = _cobrar_premio(e, pu, 0.5)
		var k := str(i_pueblo)
		if not e["pueblos"].has(k):
			e["pueblos"][k] = {}
		e["pueblos"][k]["guerreros"] = maxi(0, guerreros_de(e, i_pueblo, pu) - rng.randi_range(1, 2))
	else:
		perdido = int(e["oro"]) / 2
		e["oro"] = int(e["oro"]) - perdido
		e["comida"] = int(e["comida"]) / 2
	e["ataque"] = {}
	Aldea.sincronizar(e)
	Aldea.asignar_casas(e)
	return {"gano": gano, "muertos": muertos, "perdido": perdido, "premio": ganado}


static func tiene(e: Dictionary, heroe: String) -> bool:
	return e["heroes"].has(heroe)


static func piedra_cian(e: Dictionary) -> String:
	return str(e["piedra_cian"]) if tiene(e, "cian") else ""


static func total_palitos(e: Dictionary) -> int:
	var n := 0
	for id in e["unidades"]:
		n += int(e["unidades"][id])
	return n


# Lo que produce tu aldea cada hora. El oro NO aparece por esperar: sale de las Minitas, de vender
# trigo en Comercio y de ganar guerras. Los Campos dan solo trigo (comida).
static func produccion(e: Dictionary) -> Dictionary:
	# cada Campo y cada Minita dan un poquito solos (1 por hora), y mucho más con palitos
	# trabajando, según su prosperidad. Los mineros también sacan piedra.
	var comida: float = 1.0 * Aldea.contar(e, "campo")
	var mineria: float = 0.0
	var oro: float = 1.0 * Aldea.contar(e, "minita")
	for h in e["habitantes"]:
		match str(h["oficio"]):
			"granjero1": comida += 3.0 * Aldea.factor(h)
			"granjero2": comida += 6.0 * Aldea.factor(h)
			"minero1": mineria += 1.0 * Aldea.factor(h)
			"minero2": mineria += 2.0 * Aldea.factor(h)
	oro += mineria * 3.0
	var piedra: float = mineria
	if piedra_cian(e) == "agricultura":
		comida *= 1.5
	if piedra_cian(e) == "mineria":
		oro += mineria * 0.5
		piedra *= 1.5
	return {"oro": int(round(oro)), "comida": int(round(comida)), "piedra": int(round(piedra))}


static func pasar_dia(e: Dictionary, rng: RandomNumberGenerator) -> String:
	var p := produccion(e)
	Aldea.sumar_oro(e, p["oro"])
	e["comida"] = int(e["comida"]) + p["comida"]
	e["piedra"] = int(e["piedra"]) + p["piedra"]
	var aviso := Aldea.pasar_hora(e)
	# nacen palitos nuevos si hay comida y lugar en las casas
	var velocidad := 2.0 if tiene(e, "oshi") else 1.0
	e["progreso_nacimiento"] = float(e["progreso_nacimiento"]) + velocidad / DIAS_POR_PALITO
	if float(e["progreso_nacimiento"]) >= 1.0 and int(e["comida"]) >= COMIDA_POR_PALITO:
		if e["habitantes"].size() >= Aldea.capacidad(e):
			e["progreso_nacimiento"] = 1.0
			if not e.get("aviso_casas", false):
				e["aviso_casas"] = true
				return "No hay lugar: construí una Casa para que nazcan más palitos"
			return aviso
		e["aviso_casas"] = false
		e["progreso_nacimiento"] = 0.0
		e["comida"] = int(e["comida"]) - COMIDA_POR_PALITO
		var h := Aldea.nuevo_habitante(e, rng)
		e["habitantes"].append(h)
		Aldea.sincronizar(e)
		Aldea.asignar_casas(e)
		return "¡Nació %s! Mirá su prosperidad en Palitos" % h["nombre"]
	e["progreso_nacimiento"] = minf(float(e["progreso_nacimiento"]), 1.0)
	return aviso


# Costo real de una mejora, con los descuentos de los héroes.
static func costo(e: Dictionary, unidad: String) -> Array:
	var base: Array = Datos.UNIDADES[unidad]["costo"]
	var oro := float(base[0])
	var piedra := float(base[1])
	if tiene(e, "celeste"):
		oro *= 0.8
		piedra *= 0.8
	if unidad == "guerrero" and tiene(e, "amarillo"):
		oro = 0
	if piedra_cian(e) == "construccion":
		piedra = 0
	return [int(round(oro)), int(round(piedra))]


# "" si se puede mejorar; si no, el motivo.
static func puede_mejorar(e: Dictionary, unidad: String) -> String:
	var de: String = Datos.UNIDADES[unidad]["de"]
	if de == "":
		return "Los palitos nacen solos"
	if de == "palito":
		return "Se transforma desde la ventana Palitos"
	if int(e["unidades"][de]) <= 0:
		return "Necesitás un %s %s" % [Datos.UNIDADES[de]["nombre"], _nv(de)]
	var c := costo(e, unidad)
	if int(e["oro"]) < c[0]:
		return "Te falta oro"
	if int(e["piedra"]) < c[1]:
		return "Te falta piedra"
	return ""


static func mejorar(e: Dictionary, unidad: String) -> bool:
	if puede_mejorar(e, unidad) != "":
		return false
	var de: String = Datos.UNIDADES[unidad]["de"]
	var c := costo(e, unidad)
	e["oro"] = int(e["oro"]) - c[0]
	e["piedra"] = int(e["piedra"]) - c[1]
	# sube de nivel el palito con más prosperidad para ese oficio
	var mejor := {}
	for h in e["habitantes"]:
		if str(h["oficio"]) == de and (mejor.is_empty() or Aldea.factor(h) > Aldea.factor(mejor)):
			mejor = h
	if not mejor.is_empty():
		mejor["oficio"] = unidad
	Aldea.sincronizar(e)
	return true


static func _nv(unidad: String) -> String:
	return "NV %d" % Datos.UNIDADES[unidad]["nv"]


# El poder que se ve arriba es el mismo que se usa en las batallas: la suma de tus guerreros.
# (Los héroes todavía no pelean.)
static func poder(e: Dictionary) -> int:
	return fuerza_propia(e)


# ----------------------------------------------------------------- ruleta
static func peso_total() -> int:
	var n := 0
	for h in Datos.HEROES:
		n += int(Datos.HEROES[h]["peso"])
	return n


static func sortear(rng: RandomNumberGenerator) -> String:
	var r := rng.randi_range(1, peso_total())
	for h in Datos.HEROES:
		r -= int(Datos.HEROES[h]["peso"])
		if r <= 0:
			return h
	return "celeste"
