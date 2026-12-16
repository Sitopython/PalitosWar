# El mundo de Palitos War: un solo continente grande, con un Mar Central, la isla de
# Magigatasand y la Isla de Cristal. Seis naciones chicas, separadas por tierras salvajes
# donde hay pueblos libres.
#
# Cómo está hecho:
# - El terreno (mar, costas, relieve, nieve, bosques y fronteras) lo pinta la placa de video
#   con un shader, a partir de un mapa de alturas. El shader le suma ruido fino, así que
#   cuanto más te acercás, más detalle aparece en las costas y el relieve.
# - Los objetos (árboles, montañas, pueblos, castillos, campos y caminos) son dibujos
#   vectoriales guardados por pedazos ("chunks"): solo se dibujan los que están a la vista.
# - De muy cerca, juego.gd dibuja los objetos uno por uno ordenados de arriba hacia abajo,
#   junto con los palitos, para que pasen por detrás de los árboles.
extends Node2D

const Util = preload("res://scripts/util.gd")
const Figuras = preload("res://scripts/figuras.gd")
const Pincel = preload("res://scripts/pincel.gd")

const CELDA := 40.0                       # separación de los puntos del mapa de alturas
const NX := 301                           # 12000 / 40 + 1
const NY := 201                           # 8000 / 40 + 1
const CHUNK := 1000.0
const OCUP := 256.0                       # celda de la rejilla de lugares ocupados
const LINEA_NIEVE := 1350.0               # al norte de esta línea todo está nevado
const UMBRAL_BOSQUE := 0.62
const MONTANA := 0.5                      # relieve desde el que ya es montaña (no se camina)
const ZOOM_OBJETOS := 0.28                # desde acá se ven árboles, pueblos y castillos
const ZOOM_PLANOS := 0.2                  # desde acá se ven campos y caminos

const IDS := ["vittcity", "chochocity", "hertrodos", "magigatasand", "desconocida1", "desconocida2"]
const RUIDO_FRONTERA := {"vittcity": 0.3, "chochocity": 0.0, "hertrodos": 0.3, "magigatasand": 0.15,
		"desconocida1": 0.3, "desconocida2": 0.3}

# Forma del continente: óvalos que se unen. [centro, radios, ángulo]
const LOBULOS := [
	[Vector2(3200, 2500), Vector2(2300, 1400), -0.15],   # noroeste (Vittcity)
	[Vector2(5900, 1900), Vector2(1800, 800), 0.05],     # puente del norte
	[Vector2(8700, 2300), Vector2(1800, 1300), 0.3],     # noreste (Chochocity)
	[Vector2(2700, 5700), Vector2(1700, 1400), 0.4],     # suroeste (Hertrodos)
	[Vector2(1800, 4100), Vector2(800, 1400), 0.0],      # puente del oeste
	[Vector2(7600, 6000), Vector2(2600, 1250), -0.1],    # sur (las naciones sin nombre)
	[Vector2(9700, 4200), Vector2(750, 1500), 0.15],     # puente del este
	[Vector2(4700, 6500), Vector2(1500, 850), -0.1],     # puente del sur
]
# Mares que muerden el continente: [centro, radios, ángulo, fuerza]
const MARES := [
	[Vector2(5900, 4000), Vector2(2300, 1500), 0.1, 1.8],   # el Mar Central
	[Vector2(10750, 4500), Vector2(300, 1100), 0.0, 1.5],   # el estrecho de Magigatasand
]
const ISLAS := [
	[Vector2(11250, 4600), Vector2(480, 400)],   # Magigatasand
	[Vector2(5900, 4100), Vector2(300, 240)],    # Isla de Cristal
]

# ---------------------------------------------------------- nombres de pueblos
const NOMBRES := {
	"vittcity": ["Vittoria Chica", "Doradilla", "Monedero", "Ducado Alto", "Arcas del Norte", "Lingote",
		"Puerto Ducado", "Villa Oro", "Cofre Viejo", "Balanza", "Mercado Nuevo", "Pradoro", "Trigal Dorado",
		"Campana de Oro", "Vittaluz", "Escudero", "Las Pepitas", "Orilla Rica", "Tesorera", "Cuño",
		"Real de Vitt", "Florín", "Alto Florín", "Moneda Vieja", "San Lingote", "Vittamar", "Colmena",
		"Platería", "Joyel", "Ámbar", "Bronceda", "Las Arcas", "Villa Ducados", "Doblón", "Relicario"],
	"chochocity": ["Torreta", "Vigía", "Atalaya Cho", "Choclo", "Chocolina", "Puerta Cerrada", "Totinia",
		"Muralla Chica", "Choza Alta", "Centinela", "Candado", "Cerrojo", "Chopampa", "Ojo del Rey",
		"Choquito", "Mirador", "Garita", "Almena"],
	"hertrodos": ["Hertria", "Estratega", "Trodosa", "Bastión", "Fuerte Hertren", "Lanza Rota",
		"Campo de Marte", "Escudo Viejo", "Tropel", "Victoria", "Herradura", "Yelmo", "Ballesta",
		"Trinchera", "Cuartel", "Estandarte", "Tambor", "Guardia Alta", "Trodillo", "Hertenia", "Laurel",
		"Coraza", "Armería", "Paso del Emperador", "Valle Hertren", "Fanfarria", "Clarín", "Muralleta"],
	"magigatasand": ["Gatarena", "Duna Negra", "Arenal", "Zarpa", "Michi Alto", "Maullido", "Bigote"],
	"libre": ["Astilla", "Ramita Alta", "Villa Fósforo", "Mondadientes", "Leñadero", "Palitolandia",
		"Puerto Rama", "Los Brotes", "Corteza", "Raíz Honda", "Tronquito", "Nudo Viejo", "Hojarasca",
		"Varilla", "Escarbadientes", "Chispa", "Aserrín", "Viruta", "Rastrojo", "Junco", "Mimbre",
		"La Horqueta", "Ramal", "Las Astillas", "Palillo", "Vareta", "Sarmiento", "Retoño", "Tallo Verde",
		"Bellota", "Piña Seca", "Leña Blanca", "Fogata", "Brasa", "Rama Torcida", "Ceniza", "Musgo",
		"Raigón", "Tronco Hueco", "La Ramada", "Encina Sola", "Viento Norte", "Cruce de Caminos",
		"Molino Viejo", "Posada del Palito", "Pozo Hondo", "Tres Pinos", "Las Liebres", "Piedra Blanca",
		"Charco Azul", "Colina Verde", "El Refugio", "Nido de Cuervos", "Ermita", "Fin del Mundo",
		"Pocas Casas", "Recodo", "Barranca", "Juncal", "Los Sauces", "Palo Alto", "Tierra de Nadie",
		"Vado Seco", "Puente Roto", "Cardales", "Pastizal", "Matorral", "Hornito", "La Herrería",
		"Ventisca", "Abrojo", "Cañada", "Las Moras", "Paja Brava"],
}
const PUEBLOS_POR_NACION := {"vittcity": 30, "chochocity": 13, "hertrodos": 24, "magigatasand": 5,
		"desconocida1": 12, "desconocida2": 12}
const PUEBLOS_LIBRES := 70
const FAMAS := ["Famoso por sus quesos de cabra.", "Aquí se tallan los mejores bastones del reino.",
	"Tiene la feria de otoño más grande de la región.", "Vive del trigo y de la cebada.",
	"Dicen que en su pozo vive un espíritu.", "Sus herreros forjan espadas para el ejército.",
	"Lo cruza un camino de peregrinos.", "Produce la mejor miel del continente.",
	"Sus casas están pintadas de colores.", "Cuna de grandes arqueros.", "Aquí se cría la mejor lana.",
	"Sus panaderos se levantan antes que el sol.", "Cada verano hace una carrera de palitos.",
	"Tiene una posada donde paran los viajeros.", "Sus abuelos todavía recuerdan el Gran Imperio."]
const FAMAS_LIBRES := ["No le paga impuestos a ningún rey.", "Aquí se esconden los que escaparon de las guerras.",
	"Un pueblo de cazadores, lejos de todo.", "Los viajeros paran acá antes de cruzar las tierras salvajes.",
	"Nadie sabe quién lo fundó.", "Comercia con todas las naciones y no se casa con ninguna."]

const COLORES_CAMPO := [Color("d8bf68"), Color("c9ad55"), Color("9cc260"), Color("86ad4f"), Color("a7845a"), Color("b9a26a")]
const TECHOS := [Color("b6503a"), Color("9c4432"), Color("c25e3e"), Color("8a4a3a"), Color("6f6a78")]
const C_CAMINO := Color("cdb27c")

var semilla := 0
var rng := RandomNumberGenerator.new()

# mapa de alturas y compañía (una grilla de NX x NY)
var alt := PackedFloat32Array()   # altura: tierra si es > 0
var elev := PackedFloat32Array()  # relieve: 0 llano, 1 picos
var hum := PackedFloat32Array()   # humedad: bosques donde es alta
var ter := PackedFloat32Array()   # ruido para que las fronteras no sean círculos
var det := PackedByteArray()      # ruido fino de 512 x 512 (se repite)
var tex_datos: ImageTexture
var tex_detalle: ImageTexture
var material_suelo: ShaderMaterial

var rios := []            # PackedVector2Array
var montanas := []        # [pos, tamaño]
var arboles := []         # [pos, tamaño, nevado, variante]
var pueblos := []         # {pos, nombre, nacion, tam, habitantes, fama}
var campos := []          # [polígono, color, surcos, centro]
var caminos := []         # [PackedVector2Array, ancho]
var muralla_centro := Vector2.ZERO
var muralla_radio := 0.0
var mini_normal: Image    # minimapas
var mini_politico: Image

var _objetos := {}        # chunk -> [[y, tipo, dato], ...]
var _planos := {}         # chunk -> [[tipo, dato], ...]
var _rejilla := {}        # lugares ocupados: celda -> [[pos, radio], ...]
var _rej_pueblos := {}
var _usados := {}
var _detalles := {}       # pastito y flores de muy cerca, por celda
var suelo: Node2D
var fijo: Node2D          # ríos y la muralla: se ven siempre
var nodos_plano: Array[Node2D] = []
var nodos_obj: Array[Node2D] = []


# Tipos de árbol (cada uno tiene su dibujo ya armado como malla)
const ARBOL_VERDE := [0, 1, 2]
const ARBOL_PINO_NEVADO := 3
const ARBOL_ACACIA := [4, 5]
const ARBOL_PINO := 6
const TIPOS_ARBOL := 7
const TAM_MONTANA := 40.0         # la malla de la montaña está hecha con este tamaño

var plantillas: Array[ArrayMesh] = []   # una malla por tipo de árbol
var plantilla_montana: ArrayMesh
var _mallas := {}                       # pueblos y castillos ya armados como malla
var _nodo_obj := {}                     # chunk -> su nodo
var calidad := 1                        # 0 baja, 1 estándar, 2 ultra


# Genera el mundo. Después hay que llamar a armar() (antes se puede despejar el lugar de tu aldea).
func _init(p_semilla: int = 1347) -> void:
	semilla = p_semilla
	rng.seed = p_semilla
	_generar_datos()
	_generar_objetos()


func armar() -> void:
	_armar_plantillas()
	_armar_nodos()


# Saca los árboles alrededor de tu aldea, para que haya lugar para construir.
func despejar(c: Vector2, radio: float) -> void:
	var quedan := []
	for a in arboles:
		if a[0].distance_to(c) > radio:
			quedan.append(a)
	arboles = quedan
	var campos_q := []
	for cp in campos:
		if cp[3].distance_to(c) > radio:
			campos_q.append(cp)
	campos = campos_q


# Saca los árboles que quedan debajo de algo que construiste (con el mapa ya armado).
func quitar_arboles(c: Vector2, radio: float) -> void:
	var k := _clave(c)
	for cy in range(k.y - 1, k.y + 2):
		for cx in range(k.x - 1, k.x + 2):
			var kk := Vector2i(cx, cy)
			if not _objetos.has(kk):
				continue
			var antes: int = _objetos[kk].size()
			_objetos[kk] = _objetos[kk].filter(func(ob): return ob[1] != 0 or ob[2][0].distance_to(c) > radio)
			if _objetos[kk].size() != antes and _nodo_obj.has(kk):
				_nodo_obj[kk].queue_redraw()


# Un lugar al azar para fundar tu aldea: no puede ser un pueblo, una montaña, un reino ni el agua.
func lugar_para_aldea(r: RandomNumberGenerator) -> Vector2:
	for intento in 6000:
		var estricto := intento < 4000
		var p := Vector2(r.randf_range(500, Datos.MUNDO.x - 500), r.randf_range(LINEA_NIEVE + 300, Datos.MUNDO.y - 500))
		if not caminable(p, "") or nacion_en(p) != "" or relieve(p) > 0.3 or altura(p) < 0.08 or en_nieve(p):
			continue
		if p.distance_to(ISLAS[0][0]) < 900 or p.distance_to(ISLAS[1][0]) < 900:
			continue
		if pueblo_en(p, 650.0 if estricto else 400.0) >= 0:
			continue
		var lejos := true
		for id in IDS:
			var d: Dictionary = Datos.NACIONES[id]
			if p.distance_to(d["capital"]) < d["radio"] * 1.3 + 300:
				lejos = false
		for id in Datos.VILLANOS:
			if id != "marron" and p.distance_to(Datos.VILLANOS[id]["guarida"]) < 800:
				lejos = false
		if not lejos:
			continue
		# que haya lugar para construir alrededor
		var lugar := true
		for k in 12:
			var q := p + Vector2.from_angle(TAU * k / 12.0) * (330.0 if estricto else 220.0)
			if not caminable(q, "") or nacion_en(q) != "" or relieve(q) > 0.42:
				lugar = false
				break
		if lugar and (not estricto or not en_bosque(p)):
			return p
	return Vector2(6000, 1900)


# ======================================================== mapa de alturas
func _ruido(f: float, octavas: int, s: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = s
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = f
	n.fractal_type = FastNoiseLite.FRACTAL_FBM
	n.fractal_octaves = octavas
	return n


func _dist_elipse(p: Vector2, c: Vector2, r: Vector2, ang: float) -> float:
	var q := (p - c).rotated(-ang)
	return Vector2(q.x / r.x, q.y / r.y).length()


# Forma grande del continente (sin el ruido): > 0 adentro.
func _forma(p: Vector2) -> float:
	var m := -1.0
	for l in LOBULOS:
		m = maxf(m, 1.0 - _dist_elipse(p, l[0], l[1], l[2]))
	for s in MARES:
		var k := 1.0 - _dist_elipse(p, s[0], s[1], s[2])
		if k > 0:
			m -= k * s[3]
	for isla in ISLAS:
		m = maxf(m, 1.0 - _dist_elipse(p, isla[0], isla[1], 0.0))
	# tierra firme asegurada alrededor de las capitales y las guaridas
	for id in IDS:
		var d: Dictionary = Datos.NACIONES[id]
		var r0: float = d["radio"] * 0.95 if id == "chochocity" else 320.0
		m = maxf(m, 0.8 * (1.0 - smoothstep(r0, r0 + 450.0, p.distance_to(d["capital"]))))
	for id in Datos.VILLANOS:
		if id != "marron":
			m = maxf(m, 0.8 * (1.0 - smoothstep(200.0, 520.0, p.distance_to(Datos.VILLANOS[id]["guarida"]))))
	return m


# Qué tan lejos está p de los lugares donde no puede haber montañas (0 cerca, 1 lejos).
func _sin_montanas(p: Vector2) -> float:
	var k := 1.0
	for id in IDS:
		var d: Dictionary = Datos.NACIONES[id]
		var r0: float = d["radio"] + 150.0 if id == "chochocity" else 500.0
		k = minf(k, smoothstep(r0, r0 + 550.0, p.distance_to(d["capital"])))
	for id in Datos.VILLANOS:
		if id != "marron":
			k = minf(k, smoothstep(350.0, 800.0, p.distance_to(Datos.VILLANOS[id]["guarida"])))
	return k


func _generar_datos() -> void:
	var forma := _ruido(1.0 / 2300.0, 5, semilla)
	forma.domain_warp_enabled = true
	forma.domain_warp_amplitude = 700.0
	forma.domain_warp_frequency = 1.0 / 2600.0
	var cresta := _ruido(1.0 / 1300.0, 3, semilla + 1)
	var zona := _ruido(1.0 / 3200.0, 2, semilla + 2)
	var humedad := _ruido(1.0 / 1700.0, 4, semilla + 3)
	var fronteras := _ruido(1.0 / 650.0, 3, semilla + 4)
	var n := NX * NY
	alt.resize(n)
	elev.resize(n)
	hum.resize(n)
	ter.resize(n)
	var img := Image.create_empty(NX, NY, false, Image.FORMAT_RGBAF)
	for j in NY:
		for i in NX:
			var p := Vector2(i * CELDA, j * CELDA)
			var h := _forma(p) * 0.8 + forma.get_noise_2dv(p) * 0.6 - 0.05
			var borde := minf(minf(p.x, Datos.MUNDO.x - p.x), minf(p.y, Datos.MUNDO.y - p.y))
			h = minf(h, (borde - 200.0) / 500.0)   # siempre hay mar en los bordes del mundo
			var r := 1.0 - absf(cresta.get_noise_2dv(p))
			var e := 0.0
			if h > 0:
				var montes := r * r * r * smoothstep(-0.1, 0.35, zona.get_noise_2dv(p)) \
						* smoothstep(0.06, 0.4, h) * _sin_montanas(p)
				e = clampf(0.3 * smoothstep(0.0, 0.7, h) + 0.95 * montes, 0.0, 1.0)
			var hu := clampf(0.5 + humedad.get_noise_2dv(p) * 0.9, 0.0, 1.0)
			var t := clampf(fronteras.get_noise_2dv(p) * 1.8, -1.0, 1.0)
			var k := j * NX + i
			alt[k] = h
			elev[k] = e
			hum[k] = hu
			ter[k] = t
			img.set_pixel(i, j, Color(h, e, hu, t * 0.5 + 0.5))
	img.convert(Image.FORMAT_RGBAH)
	tex_datos = ImageTexture.create_from_image(img)
	# ruido fino que se repite, para el detalle de cerca
	var fino := _ruido(0.035, 3, semilla + 5)
	var dimg := fino.get_seamless_image(512, 512)
	dimg.convert(Image.FORMAT_L8)
	det = dimg.get_data()
	dimg.generate_mipmaps()
	tex_detalle = ImageTexture.create_from_image(dimg)
	muralla_centro = Datos.NACIONES["chochocity"]["capital"]
	muralla_radio = Datos.NACIONES["chochocity"]["radio"] * 0.8


# ------------------------------------------------------------- consultas
func _bil(arr: PackedFloat32Array, p: Vector2) -> float:
	var x := clampf(p.x / CELDA, 0.0, NX - 1.001)
	var y := clampf(p.y / CELDA, 0.0, NY - 1.001)
	var ix := int(x)
	var iy := int(y)
	var fx := x - ix
	var fy := y - iy
	var k := iy * NX + ix
	var a := arr[k] + (arr[k + 1] - arr[k]) * fx
	var b := arr[k + NX] + (arr[k + NX + 1] - arr[k + NX]) * fx
	return a + (b - a) * fy


func _det(p: Vector2, esc: float) -> float:
	var x := p.x / esc
	var y := p.y / esc
	var ix := floori(x)
	var iy := floori(y)
	var fx := x - ix
	var fy := y - iy
	var x0 := posmod(ix, 512)
	var x1 := posmod(ix + 1, 512)
	var y0 := posmod(iy, 512) * 512
	var y1 := posmod(iy + 1, 512) * 512
	var a := float(det[y0 + x0]) + float(det[y0 + x1] - det[y0 + x0]) * fx
	var b := float(det[y1 + x0]) + float(det[y1 + x1] - det[y1 + x0]) * fx
	return (a + (b - a) * fy) / 255.0


# Altura del terreno (igual a la que pinta el shader): tierra si es > 0.
func altura(p: Vector2) -> float:
	return _bil(alt, p) + (_det(p, 6.0) - 0.5) * 0.07 + (_det(p, 1.6) - 0.5) * 0.02


func relieve(p: Vector2) -> float:
	return _bil(elev, p)


func en_tierra(p: Vector2) -> bool:
	return altura(p) > 0.0


func en_bosque(p: Vector2) -> bool:
	return _bil(hum, p) + (_det(p, 2.0) - 0.5) * 0.08 > UMBRAL_BOSQUE


func en_nieve(p: Vector2) -> bool:
	return p.y + (_det(p, 8.0) - 0.5) * 500.0 < LINEA_NIEVE or relieve(p) > 0.74


func nacion_en(p: Vector2) -> String:
	if altura(p) <= 0.0:
		return ""
	var t := _bil(ter, p)
	var mejor := 0.0
	var id_mejor := ""
	for id: String in IDS:
		var d: Dictionary = Datos.NACIONES[id]
		var v: float = d["radio"] * (1.0 + RUIDO_FRONTERA[id] * t) - p.distance_to(d["capital"])
		if v > mejor:
			mejor = v
			id_mejor = id
	return id_mejor


# Lugar por donde puede caminar un palito de esa nación ("" = de un pueblo libre, "*" = cualquiera).
func caminable(p: Vector2, nacion: String) -> bool:
	if altura(p) < 0.012 or relieve(p) > MONTANA:
		return false
	if nacion == "*":
		return true
	var dm := p.distance_to(muralla_centro)
	if nacion == "chochocity":
		return dm < muralla_radio * 0.93   # nadie sale de las murallas
	if dm < muralla_radio * 1.08:
		return false   # y nadie entra
	var n := nacion_en(p)
	if nacion == "":
		return n != "chochocity"
	return n == nacion


# El pueblo más cercano a p dentro de "radio" (índice en "pueblos", o -1).
func pueblo_en(p: Vector2, radio: float) -> int:
	var mejor := -1
	var dist := radio * radio
	for i in pueblos.size():
		var d: float = p.distance_squared_to(pueblos[i]["pos"])
		if d < dist:
			dist = d
			mejor = i
	return mejor


func terreno_en(p: Vector2) -> String:
	var h := altura(p)
	if h <= 0:
		return "Mar profundo" if h < -0.25 else "Mar"
	if p.distance_to(ISLAS[1][0]) < 500:
		return "Isla de Cristal"
	var dm := p.distance_to(muralla_centro)
	if dm < muralla_radio * 1.04 and dm > muralla_radio * 0.96:
		return "Grandes Murallas Cho"
	var e := relieve(p)
	if e > 0.74:
		return "Picos nevados"
	if e > MONTANA:
		return "Montañas"
	if h < 0.02:
		return "Playa"
	if e > 0.38:
		return "Sierras"
	if en_bosque(p):
		return "Bosque nevado" if en_nieve(p) else "Bosque"
	return "Tundra nevada" if en_nieve(p) else "Llanura"


# ================================================================ objetos
func _ocupar(rej: Dictionary, p: Vector2, radio: float) -> void:
	var k := Vector2i(floori(p.x / OCUP), floori(p.y / OCUP))
	if not rej.has(k):
		rej[k] = []
	rej[k].append([p, minf(radio, OCUP)])


func _ocupado(rej: Dictionary, p: Vector2) -> bool:
	var kx := floori(p.x / OCUP)
	var ky := floori(p.y / OCUP)
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var k := Vector2i(kx + dx, ky + dy)
			if rej.has(k):
				for o in rej[k]:
					if p.distance_squared_to(o[0]) < o[1] * o[1]:
						return true
	return false


func _generar_objetos() -> void:
	for id in IDS:
		_ocupar(_rejilla, Datos.NACIONES[id]["capital"], 150.0)
		_ocupar(_rej_pueblos, Datos.NACIONES[id]["capital"], 230.0)
	for id in Datos.VILLANOS:
		if id != "marron":
			_ocupar(_rejilla, Datos.VILLANOS[id]["guarida"], 120.0)
			_ocupar(_rej_pueblos, Datos.VILLANOS[id]["guarida"], 256.0)
	_rios()
	_montanas()
	_pueblos()
	_campos()
	_arboles()
	_minimapas()


func _rios() -> void:
	var visitado := {}
	var intentos := 0
	while rios.size() < 34 and intentos < 4000:
		intentos += 1
		var i := rng.randi_range(2, NX - 3)
		var j := rng.randi_range(2, NY - 3)
		var k := j * NX + i
		if elev[k] < 0.6 or alt[k] < 0.15:
			continue
		var linea := PackedVector2Array()
		var ok := false
		for paso in 500:
			linea.append(Vector2(i, j) * CELDA + Vector2(rng.randf_range(-9, 9), rng.randf_range(-9, 9)))
			if alt[j * NX + i] < -0.01:
				ok = true   # llegó al mar
				break
			if visitado.has(Vector2i(i, j)) and paso > 0:
				ok = true   # se unió a otro río
				break
			visitado[Vector2i(i, j)] = true
			var mejor := Vector2i(-1, -1)
			var mejor_h: float = alt[j * NX + i] + elev[j * NX + i] * 0.4
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var ni := i + di
					var nj := j + dj
					if (di == 0 and dj == 0) or ni < 0 or nj < 0 or ni >= NX or nj >= NY:
						continue
					var hh: float = alt[nj * NX + ni] + elev[nj * NX + ni] * 0.4
					if hh < mejor_h:
						mejor_h = hh
						mejor = Vector2i(ni, nj)
			if mejor.x < 0:
				break   # un pozo: el río se pierde en la tierra
			i = mejor.x
			j = mejor.y
		if ok and linea.size() > 10:
			var suave := _suavizar(_suavizar(linea))
			rios.append(suave)
			for q in suave:
				_ocupar(_rejilla, q, 26.0)


func _suavizar(pts: PackedVector2Array) -> PackedVector2Array:
	var r := PackedVector2Array([pts[0]])
	for i in pts.size() - 1:
		r.append(pts[i].lerp(pts[i + 1], 0.25))
		r.append(pts[i].lerp(pts[i + 1], 0.75))
	r.append(pts[pts.size() - 1])
	return r


func _montanas() -> void:
	var j := 0
	while j < NY:
		var i := 0
		while i < NX:
			var p := Vector2(i, j) * CELDA + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30))
			var e := relieve(p)
			if e > 0.56 and altura(p) > 0.05:
				montanas.append([p, clampf(28.0 + (e - 0.56) * 150.0, 28.0, 64.0)])
			i += 2
		j += 2


func _nombre(lista: String) -> String:
	var opciones: Array = NOMBRES[lista]
	for intento in 60:
		var n: String = opciones[rng.randi_range(0, opciones.size() - 1)]
		if not _usados.has(n):
			_usados[n] = true
			return n
	return "Nuevo " + str(opciones[rng.randi_range(0, opciones.size() - 1)])


func _agregar_pueblo(p: Vector2, nacion: String, tam: int) -> Dictionary:
	var nombre := "???"
	if nacion == "":
		nombre = _nombre("libre")
	elif NOMBRES.has(nacion):
		nombre = _nombre(nacion)
	var fama: String = FAMAS[rng.randi_range(0, FAMAS.size() - 1)]
	if nacion == "" and rng.randf() < 0.6:
		fama = FAMAS_LIBRES[rng.randi_range(0, FAMAS_LIBRES.size() - 1)]
	elif en_nieve(p) and rng.randf() < 0.5:
		fama = "Cada invierno la nieve lo deja aislado."
	elif relieve(p) > 0.35 and rng.randf() < 0.5:
		fama = "Sus canteras de piedra dan trabajo a todos."
	var habitantes: int = [0, rng.randi_range(40, 220), rng.randi_range(200, 650), rng.randi_range(600, 1600)][tam]
	var pu := {"pos": p, "nombre": nombre, "nacion": nacion, "tam": tam, "habitantes": habitantes, "fama": fama}
	# sus guerreros (con un azar propio, para no cambiar el resto del mapa)
	var r2 := RandomNumberGenerator.new()
	r2.seed = int(p.x) * 92821 + int(p.y) * 6151 + semilla
	var guerreros: int = [0, r2.randi_range(2, 5), r2.randi_range(8, 18), r2.randi_range(20, 40)][tam]
	if nacion != "":
		guerreros = int(guerreros * 1.5)
	pu["guerreros"] = guerreros
	pu["defensa"] = r2.randf_range(0.55, 0.95)    # qué tan buenos son sus guerreros
	pueblos.append(pu)
	_ocupar(_rejilla, p, 40.0 + tam * 10.0)
	_ocupar(_rej_pueblos, p, 170.0 if nacion != "" else 256.0)
	return pu


func _lugar_para_pueblo(p: Vector2, nacion: String) -> bool:
	if altura(p) < 0.05 or relieve(p) > 0.42 or nacion_en(p) != nacion:
		return false
	if _ocupado(_rejilla, p) or _ocupado(_rej_pueblos, p):
		return false
	var dm := p.distance_to(muralla_centro)
	if nacion == "chochocity":
		return dm < muralla_radio * 0.82
	return dm > muralla_radio * 1.12


func _pueblos() -> void:
	for id: String in PUEBLOS_POR_NACION:
		var cap: Vector2 = Datos.NACIONES[id]["capital"]
		var radio: float = Datos.NACIONES[id]["radio"]
		var meta: int = PUEBLOS_POR_NACION[id]
		var puestos := 0
		# las villas grandes, unidas a la capital
		var villas := 1 if id == "magigatasand" else 3
		for k in 400:
			if puestos >= villas:
				break
			var p := cap + Vector2.from_angle(rng.randf() * TAU) * radio * rng.randf_range(0.35, 0.75)
			if id == "chochocity":
				p = cap + Vector2.from_angle(rng.randf() * TAU) * muralla_radio * rng.randf_range(0.35, 0.75)
			if _lugar_para_pueblo(p, id):
				_agregar_pueblo(p, id, 3)
				_camino(cap, p, 4.5)
				puestos += 1
		# los pueblitos
		for k in 4000:
			if puestos >= meta:
				break
			var lim := muralla_radio * 0.82 if id == "chochocity" else radio * 1.05
			var p := cap + Vector2.from_angle(rng.randf() * TAU) * lim * sqrt(rng.randf())
			if not _lugar_para_pueblo(p, id):
				continue
			_agregar_pueblo(p, id, 2 if rng.randf() < 0.3 else 1)
			puestos += 1
			_unir(p, id, 700.0)
	# pueblos libres en las tierras salvajes, entre los reinos
	var libres := 0
	for k in 12000:
		if libres >= PUEBLOS_LIBRES:
			break
		var p := Vector2(rng.randf_range(300, Datos.MUNDO.x - 300), rng.randf_range(300, Datos.MUNDO.y - 300))
		if p.distance_to(ISLAS[1][0]) < 700 or p.distance_to(ISLAS[0][0]) < 800:
			continue
		if not _lugar_para_pueblo(p, ""):
			continue
		var tam := 3 if rng.randf() < 0.1 else (2 if rng.randf() < 0.35 else 1)
		_agregar_pueblo(p, "", tam)
		libres += 1
		_unir(p, "", 950.0)


# Camino desde p hasta el lugar poblado más cercano de su nación (o cualquiera, si es libre).
func _unir(p: Vector2, nacion: String, maximo: float) -> void:
	var mejor := Vector2.INF
	var dist := maximo
	if nacion != "":
		mejor = Datos.NACIONES[nacion]["capital"]
		dist = minf(p.distance_to(mejor), maximo)
	for pu in pueblos:
		if pu["pos"] == p:
			continue
		if nacion != "" and pu["nacion"] != nacion:
			continue
		var d: float = p.distance_to(pu["pos"])
		if d < dist:
			dist = d
			mejor = pu["pos"]
	if mejor != Vector2.INF and p.distance_to(mejor) <= maximo:
		_camino(mejor, p, 3.4 if nacion != "" else 2.8)


func _camino(a: Vector2, b: Vector2, ancho: float) -> void:
	var mitad := a.lerp(b, 0.5) + (b - a).orthogonal().normalized() * rng.randf_range(-0.12, 0.12) * a.distance_to(b)
	var n := maxi(8, int(a.distance_to(b) / 30.0))
	var pts := PackedVector2Array()
	for i in n + 1:
		var k := float(i) / n
		pts.append(a.lerp(mitad, k).lerp(mitad.lerp(b, k), k))
	caminos.append([pts, ancho])
	for q in pts:
		_ocupar(_rejilla, q, 12.0)


func _campos() -> void:
	for pu in pueblos:
		var c0: Vector2 = pu["pos"]
		if en_nieve(c0):
			continue
		var tam: int = pu["tam"]
		var cant: int = 2 + tam * 2 + rng.randi_range(0, 2)
		var ang_base := rng.randf_range(-0.6, 0.6)
		for i in cant * 3:
			if cant <= 0:
				break
			var centro := c0 + Vector2.from_angle(rng.randf() * TAU) * Vector2(1, 0.8) * rng.randf_range(50, 75 + tam * 22)
			var w := rng.randf_range(18, 32)
			var h := rng.randf_range(11, 20)
			if altura(centro) < 0.04 or relieve(centro) > 0.42 or nacion_en(centro) != pu["nacion"]:
				continue
			if _ocupado(_rejilla, centro):
				continue
			var ang := ang_base + rng.randf_range(-0.25, 0.25)
			var ex := Vector2(w, 0).rotated(ang)
			var ey := Vector2(0, h).rotated(ang)
			var quad := PackedVector2Array([centro - ex - ey, centro + ex - ey, centro + ex + ey, centro - ex + ey])
			var surcos := []
			for f in 4:
				var k := (f + 1.0) / 5.0 * 2.0 - 1.0
				surcos.append([centro - ex * 0.9 + ey * k, centro + ex * 0.9 + ey * k])
			campos.append([quad, COLORES_CAMPO[rng.randi_range(0, COLORES_CAMPO.size() - 1)], surcos, centro])
			_ocupar(_rejilla, centro, maxf(w, h) + 4.0)
			cant -= 1


func _arboles() -> void:
	# bosques: donde la humedad es alta
	var y := 0.0
	while y < Datos.MUNDO.y:
		var x := 0.0
		while x < Datos.MUNDO.x:
			var p := Vector2(x + rng.randf_range(-11, 11), y + rng.randf_range(-9, 9))
			x += 30.0
			if _bil(hum, p) < UMBRAL_BOSQUE - 0.06:
				continue
			if not en_bosque(p) or altura(p) < 0.03 or relieve(p) > 0.52 or _ocupado(_rejilla, p):
				continue
			arboles.append([p, rng.randf_range(0.85, 1.2), _tipo_arbol(p)])
		y += 22.0
	# árboles sueltos y bosquecitos en el resto del campo
	for i in 11000:
		var p := Vector2(rng.randf_range(0, Datos.MUNDO.x), rng.randf_range(0, Datos.MUNDO.y))
		if altura(p) < 0.03 or relieve(p) > 0.5:
			continue
		for g in rng.randi_range(1, 4):
			var q := p + Vector2(rng.randf_range(-22, 22), rng.randf_range(-16, 16)) * (1 if g > 0 else 0)
			if altura(q) > 0.03 and not _ocupado(_rejilla, q):
				arboles.append([q, rng.randf_range(0.7, 1.05), _tipo_arbol(q)])
	# sabanas: en las tierras secas y amarillas crecen acacias
	for i in 16000:
		var p := Vector2(rng.randf_range(0, Datos.MUNDO.x), rng.randf_range(0, Datos.MUNDO.y))
		if _bil(hum, p) > 0.4 or altura(p) < 0.05 or relieve(p) > 0.45 or en_nieve(p):
			continue
		for g in rng.randi_range(1, 2):
			var q := p + Vector2(rng.randf_range(-40, 40), rng.randf_range(-26, 26)) * (1 if g > 0 else 0)
			if altura(q) > 0.04 and not _ocupado(_rejilla, q):
				arboles.append([q, rng.randf_range(0.8, 1.15), ARBOL_ACACIA[rng.randi_range(0, 1)]])


func _tipo_arbol(p: Vector2) -> int:
	if en_nieve(p):
		return ARBOL_PINO_NEVADO
	if relieve(p) > 0.36:
		return ARBOL_PINO
	if _bil(hum, p) < 0.36:
		return ARBOL_ACACIA[rng.randi_range(0, 1)]
	return ARBOL_VERDE[rng.randi_range(0, 2)]


# Los dos minimapas (normal y político), calculados una sola vez.
func _minimapas() -> void:
	var w := 360
	var h := 240
	mini_normal = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	mini_politico = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for j in h:
		for i in w:
			var p := Vector2((i + 0.5) / w * Datos.MUNDO.x, (j + 0.5) / h * Datos.MUNDO.y)
			var a := _bil(alt, p)
			var c: Color
			var n := ""
			if a <= 0:
				c = Color(0.33, 0.62, 0.74).lerp(Color(0.09, 0.24, 0.42), clampf(-a * 3.0, 0, 1))
			else:
				var e := _bil(elev, p)
				var hu := _bil(hum, p)
				c = Color(0.74, 0.70, 0.46).lerp(Color(0.45, 0.62, 0.31), smoothstep(0.22, 0.55, hu))
				if hu > UMBRAL_BOSQUE:
					c = Color(0.25, 0.42, 0.22)
				c = c.lerp(Color(0.58, 0.55, 0.52), smoothstep(0.45, 0.65, e))
				if p.y < LINEA_NIEVE or e > 0.74:
					c = Color(0.92, 0.94, 0.97)
				n = nacion_en(p)
			mini_normal.set_pixel(i, j, c)
			mini_politico.set_pixel(i, j, c.lerp(Datos.NACIONES[n]["color"], 0.6) if n != "" else c)


# ============================================================ nodos y LOD
func _clave(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / CHUNK), floori(p.y / CHUNK))


func _poner(p: Vector2, tipo: int, dato) -> void:
	var k := _clave(p)
	if not _objetos.has(k):
		_objetos[k] = []
	_objetos[k].append([p.y, tipo, dato])


func _armar_nodos() -> void:
	# objetos con altura (se ordenan de arriba hacia abajo)
	for a in arboles:
		_poner(a[0], 0, a)
	for m in montanas:
		_poner(m[0], 1, m)
	for pu in pueblos:
		_poner(pu["pos"], 2, pu)
	for id in IDS:
		_poner(Datos.NACIONES[id]["capital"], 3, id)
	_poner(Datos.VILLANOS["ouster"]["guarida"], 4, null)
	_poner(Datos.VILLANOS["muneca"]["guarida"], 5, null)
	_poner(Datos.VILLANOS["cristal"]["guarida"], 6, null)
	for k in _objetos:
		_objetos[k].sort_custom(func(x, y): return x[0] < y[0])
	# cosas planas: campos y caminos
	for cp in campos:
		var k := _clave(cp[3])
		if not _planos.has(k):
			_planos[k] = []
		_planos[k].append([0, cp])
	for cm in caminos:
		var pts: PackedVector2Array = cm[0]
		var k := _clave(pts[pts.size() / 2])
		if not _planos.has(k):
			_planos[k] = []
		_planos[k].append([1, cm])
	# el suelo, pintado por la placa de video
	suelo = Node2D.new()
	suelo.material = _material()
	add_child(suelo)
	suelo.draw.connect(_dibujar_suelo)
	# los pedazos, en orden de filas para que los de abajo tapen a los de arriba
	var claves := _planos.keys()
	claves.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	for k in claves:
		var n := Node2D.new()
		add_child(n)
		n.draw.connect(_dibujar_plano.bind(n, k))
		nodos_plano.append(n)
	fijo = Node2D.new()
	add_child(fijo)
	fijo.draw.connect(_dibujar_fijo)
	claves = _objetos.keys()
	claves.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	for k in claves:
		var n := Node2D.new()
		add_child(n)
		n.draw.connect(_dibujar_objetos.bind(n, k))
		nodos_obj.append(n)
		_nodo_obj[k] = n


# Qué se dibuja según el zoom. "cerca": juego.gd dibuja los objetos ordenados con los palitos.
func aplicar_zoom(zoom: float, cerca: bool) -> void:
	for n in nodos_plano:
		n.visible = zoom >= ZOOM_PLANOS
	for n in nodos_obj:
		n.visible = zoom >= ZOOM_OBJETOS and not cerca


# 0 baja (terreno de colores lisos, sin pastito), 1 estándar, 2 ultra (casas y árboles con más detalle).
func set_calidad(q: int) -> void:
	calidad = q
	material_suelo.set_shader_parameter("calidad", float(q))
	_armar_plantillas()
	_mallas.clear()
	for n in nodos_obj:
		n.queue_redraw()


func set_politica(activa: bool) -> void:
	material_suelo.set_shader_parameter("politica", 1.0 if activa else 0.0)


func set_seleccion(nacion: String) -> void:
	material_suelo.set_shader_parameter("seleccion", IDS.find(nacion))


# Los objetos que hay en un rectángulo (para dibujarlos de cerca).
func objetos_en(r: Rect2) -> Array:
	var lista := []
	var a := _clave(r.position)
	var b := _clave(r.end)
	for cy in range(a.y, b.y + 1):
		for cx in range(a.x, b.x + 1):
			var k := Vector2i(cx, cy)
			if _objetos.has(k):
				for ob in _objetos[k]:
					if r.has_point(_pos_objeto(ob)):
						lista.append(ob)
	return lista


func _pos_objeto(ob: Array) -> Vector2:
	match ob[1]:
		0, 1:
			return ob[2][0]
		2:
			return ob[2]["pos"]
		3:
			return Datos.NACIONES[ob[2]]["capital"]
		4:
			return Datos.VILLANOS["ouster"]["guarida"]
		5:
			return Datos.VILLANOS["muneca"]["guarida"]
	return Datos.VILLANOS["cristal"]["guarida"]


# Pastito, flores y piedritas que aparecen solo de muy cerca (más detalle al hacer zoom).
# Devuelve una malla por cada cuadrado de 200 x 200 que se ve (se arman una sola vez).
func detalles_en(r: Rect2) -> Array:
	var lista := []
	if calidad == 0:
		return lista
	var c := 200.0
	for cy in range(floori(r.position.y / c), floori(r.end.y / c) + 1):
		for cx in range(floori(r.position.x / c), floori(r.end.x / c) + 1):
			var k := Vector2i(cx, cy)
			if not _detalles.has(k):
				var pc := Pincel.new()
				for d in _crear_detalles(k, c):
					dibujar_detalle(pc, d)
				_detalles[k] = null if pc.vacio() else pc.malla()
			if _detalles[k] != null:
				lista.append(_detalles[k])
	return lista


func _crear_detalles(k: Vector2i, c: float) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash(k) + semilla
	var lista := []
	for i in 40:
		var p := Vector2(k) * c + Vector2(r.randf() * c, r.randf() * c)
		var h := altura(p)
		if h < 0.02:
			continue
		var tipo := 0                        # mata de pasto
		if relieve(p) > 0.36 or h < 0.03:
			tipo = 2                         # piedrita
		elif r.randf() < 0.18:
			tipo = 1                         # flores
		if tipo != 2 and (en_nieve(p) or _ocupado(_rejilla, p)):
			continue
		lista.append([p, tipo, r.randi_range(0, 3)])
	return lista


# ---------------------------------------------------------------- shader
func _material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform sampler2D datos : filter_linear, repeat_disable;
uniform sampler2D detalle : filter_linear_mipmap, repeat_enable;
uniform vec2 celdas;
uniform float celda = 40.0;
uniform vec2 capitales[6];
uniform float radios[6];
uniform float ruidos[6];
uniform vec4 colores[6];
uniform float ocultas[6];
uniform int seleccion = -1;
uniform float politica = 0.0;
uniform float linea_nieve = 1350.0;
uniform float umbral_bosque = 0.62;
uniform float calidad = 1.0;   // 0: solo colores, sin texturas
varying vec2 pm;

void vertex() {
	pm = VERTEX;
}

vec4 dato(vec2 p) {
	return texture(datos, (p / celda + 0.5) / celdas);
}

float det(vec2 p, float esc) {
	return texture(detalle, (p / esc + 0.5) / 512.0).r;
}

void fragment() {
	vec4 d = dato(pm);
	// en calidad baja no hay textura: solo los colores de cada zona, que se mezclan suave en los bordes.
	// Los "if (hd)" evitan leer texturas que no se usan (en el navegador eso pesa mucho).
	bool hd = calidad > 0.5;
	float tx = hd ? 1.0 : 0.0;
	float h = d.r;
	if (hd) {
		h += (det(pm, 6.0) - 0.5) * 0.07 + (det(pm, 1.6) - 0.5) * 0.02;
	}
	float px = length(fwidth(pm));
	vec3 col;
	if (h <= 0.0) {
		// mar: más claro cerca de la costa, con brillos que se mueven
		float prof = smoothstep(0.0, -0.5, h);
		col = mix(vec3(0.33, 0.66, 0.76), vec3(0.06, 0.20, 0.38), pow(prof, 0.55));
		if (hd) {
			col *= 0.96 + 0.08 * det(pm * 0.5 + vec2(TIME * 6.0, TIME * 2.0), 3.0);
			col = mix(col, vec3(0.86, 0.94, 0.96), smoothstep(-0.012, 0.0, h) * 0.55);
		}
	} else {
		float e = d.g;
		float hu = d.b;
		col = mix(vec3(0.76, 0.71, 0.46), vec3(0.47, 0.64, 0.31), smoothstep(0.22, 0.55, hu));
		float borde_b = mix(0.06, 0.015, tx);
		float hu_b = hu;
		vec3 c_bosque = vec3(0.22, 0.39, 0.20);
		if (hd) {
			hu_b += (det(pm, 2.0) - 0.5) * 0.08;
			c_bosque *= 0.8 + 0.4 * det(pm, 0.35);
		}
		float fb = smoothstep(umbral_bosque - borde_b, umbral_bosque + borde_b, hu_b);
		col = mix(col, c_bosque, fb * 0.85);
		if (hd) {
			col *= 0.93 + 0.14 * det(pm, 0.8);
		}
		col = mix(col, vec3(0.62, 0.56, 0.43), smoothstep(0.36, 0.50, e));
		col = mix(col, vec3(0.56, 0.54, 0.53), smoothstep(0.52, 0.64, e));
		float ny = pm.y;
		if (hd) {
			ny += (det(pm, 8.0) - 0.5) * 500.0;
		}
		// la nieve aparece de a poco (más ancho el paso en calidad baja)
		float paso_n = mix(320.0, 120.0, tx);
		float nieve = max(smoothstep(mix(0.62, 0.70, tx), 0.78, e), 1.0 - smoothstep(linea_nieve - paso_n, linea_nieve + paso_n, ny));
		col = mix(col, vec3(0.93, 0.95, 0.98), nieve * 0.93);
		col = mix(vec3(0.88, 0.82, 0.60), col, smoothstep(0.004, 0.024, h));
		// relieve con luz desde arriba a la izquierda; de cerca se suma el relieve fino
		if (hd) {
			float o = celda * 1.5;
			float gx = dato(pm + vec2(o, 0.0)).g - dato(pm - vec2(o, 0.0)).g;
			float gy = dato(pm + vec2(0.0, o)).g - dato(pm - vec2(0.0, o)).g;
			float luz = (gx + gy) * 2.2;
			float fino = smoothstep(0.2, 0.6, e + 0.2);
			if (fino > 0.0) {   // el relieve fino solo en lomas y montañas
				float fx = det(pm + vec2(3.0, 0.0), 1.6) - det(pm - vec2(3.0, 0.0), 1.6);
				float fy = det(pm + vec2(0.0, 3.0), 1.6) - det(pm - vec2(0.0, 3.0), 1.6);
				luz += (fx + fy) * 0.35 * fino;
			}
			col *= 1.0 + clamp(luz, -0.5, 0.45);
		}
		// naciones: franja de color en el borde, línea de frontera, niebla y selección
		float nt = d.a * 2.0 - 1.0;
		float mejor = -1e9;
		float segundo = -1e9;
		int idx = -1;
		for (int i = 0; i < 6; i++) {
			float v = radios[i] * (1.0 + ruidos[i] * nt) - distance(pm, capitales[i]);
			if (v > mejor) {
				segundo = mejor;
				mejor = v;
				idx = i;
			} else if (v > segundo) {
				segundo = v;
			}
		}
		if (mejor > 0.0) {
			vec3 nc = colores[idx].rgb;
			float borde = min(mejor, (mejor - segundo) * 0.5);
			float banda = 1.0 - smoothstep(0.0, px * 14.0, borde);
			float linea = 1.0 - smoothstep(px * 0.8, px * 2.2, borde);
			col = mix(col, nc, politica * 0.42);
			col = mix(col, mix(col, nc, 0.6), banda * 0.6);
			col = mix(col, nc * 0.45, linea * 0.85);
			if (ocultas[idx] > 0.5) {
				float remolino = det(pm * 0.7 + vec2(TIME * 10.0, -TIME * 6.0), 4.0);
				col = mix(col, vec3(0.28, 0.20, 0.38), 0.40 + 0.2 * remolino);
			}
			if (idx == seleccion) {
				float pulso = 0.55 + 0.45 * sin(TIME * 4.0);
				float sel = 1.0 - smoothstep(px * 1.5, px * 4.5, borde);
				col = mix(col, nc, 0.12);
				col = mix(col, vec3(1.0, 0.96, 0.78), sel * pulso);
			}
		}
	}
	COLOR = vec4(col, 1.0);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("datos", tex_datos)
	m.set_shader_parameter("detalle", tex_detalle)
	m.set_shader_parameter("celdas", Vector2(NX, NY))
	m.set_shader_parameter("celda", CELDA)
	m.set_shader_parameter("linea_nieve", LINEA_NIEVE)
	m.set_shader_parameter("umbral_bosque", UMBRAL_BOSQUE)
	var caps := PackedVector2Array()
	var radios := PackedFloat32Array()
	var ruidos := PackedFloat32Array()
	var colores := PackedColorArray()
	var ocultas := PackedFloat32Array()
	for id: String in IDS:
		var d: Dictionary = Datos.NACIONES[id]
		caps.append(d["capital"])
		radios.append(d["radio"])
		ruidos.append(RUIDO_FRONTERA[id])
		colores.append(d["color"])
		ocultas.append(1.0 if id.begins_with("desconocida") else 0.0)
	m.set_shader_parameter("capitales", caps)
	m.set_shader_parameter("radios", radios)
	m.set_shader_parameter("ruidos", ruidos)
	m.set_shader_parameter("colores", colores)
	m.set_shader_parameter("ocultas", ocultas)
	material_suelo = m
	return m


# ================================================================== dibujo
func _ready() -> void:
	suelo.queue_redraw()
	fijo.queue_redraw()
	for n in nodos_plano:
		n.queue_redraw()
	for n in nodos_obj:
		n.queue_redraw()


func _dibujar_suelo() -> void:
	suelo.draw_rect(Rect2(-10000, -10000, Datos.MUNDO.x + 20000, Datos.MUNDO.y + 20000), Color.WHITE)


func _dibujar_plano(nodo: Node2D, k: Vector2i) -> void:
	var ci := Pincel.new()
	for item in _planos[k]:
		if item[0] == 0:
			var cp: Array = item[1]
			ci.draw_colored_polygon(cp[0], cp[1])
			for sc in cp[2]:
				ci.draw_line(sc[0], sc[1], cp[1].darkened(0.18), 1.2, true)
			_contorno(ci, cp[0], Color(0.35, 0.28, 0.15, 0.45), 1.2)
	for item in _planos[k]:
		if item[0] == 1:
			ci.draw_polyline(item[1][0], Color(0.45, 0.35, 0.2, 0.35), item[1][1] * 2.0, true)
			ci.draw_polyline(item[1][0], C_CAMINO, item[1][1], true)
	_dibujar_malla(nodo, ci)


# La malla tiene que seguir viva mientras se dibuje: se guarda en el nodo.
func _dibujar_malla(nodo: Node2D, ci) -> void:
	if ci.vacio():
		return
	var m: ArrayMesh = ci.malla()
	nodo.set_meta("malla", m)
	nodo.draw_mesh(m, null)


# Ríos y muralla juntos en una sola malla: antes eran cientos de dibujos sueltos por cuadro
# (cada pedacito de la muralla punteada), y en el navegador eso trababa el juego.
func _dibujar_fijo() -> void:
	var ci := Pincel.new()
	for r in rios:
		ci.draw_polyline(r, Color("2f6f9f"), 11.0, true)
		ci.draw_polyline(r, Color("6fb0d8"), 5.0, true)
	_muralla_cho(ci)
	_dibujar_malla(fijo, ci)


# Los árboles y las montañas de un pedazo van en "multimallas" (una por tipo: la placa de video
# dibuja miles de copias de un solo golpe). Pueblos y castillos van juntos en una malla.
func _dibujar_objetos(nodo: Node2D, k: Vector2i) -> void:
	var por_tipo := {}   # tipo de malla -> [Transform2D]
	var ci := Pincel.new()
	var aparte := []
	for ob in _objetos[k]:
		match ob[1]:
			0:
				var a: Array = ob[2]
				if not por_tipo.has(a[2]):
					por_tipo[a[2]] = []
				por_tipo[a[2]].append(Transform2D(0.0, Vector2(a[1], a[1]), 0.0, a[0]))
			1:
				if not por_tipo.has(-1):
					por_tipo[-1] = []
				var esc: float = ob[2][1] / TAM_MONTANA
				por_tipo[-1].append(Transform2D(0.0, Vector2(esc, esc), 0.0, ob[2][0]))
			2:
				_pueblo(ci, ob[2])
			3:
				_castillo(ci, Datos.NACIONES[ob[2]]["capital"], Datos.NACIONES[ob[2]]["color"], ob[2].begins_with("desconocida"))
			_:
				aparte.append(ob)
	var guardar := []
	var orden: Array = por_tipo.keys()
	orden.sort()   # primero las montañas (-1), después los árboles
	for tipo in orden:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_2D
		mm.mesh = plantilla_montana if tipo == -1 else plantillas[tipo]
		var lista: Array = por_tipo[tipo]
		lista.sort_custom(func(x, y): return x.origin.y < y.origin.y)
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform_2d(i, lista[i])
		guardar.append(mm)
		nodo.draw_multimesh(mm, null)
	nodo.set_meta("multimallas", guardar)
	_dibujar_malla(nodo, ci)
	for ob in aparte:
		dibujar_objeto(nodo, ob)


func _armar_plantillas() -> void:
	plantillas.clear()
	for tipo in TIPOS_ARBOL:
		var pc := Pincel.new()
		_arbol(pc, Vector2.ZERO, 1.0, tipo)
		plantillas.append(pc.malla())
	var pm := Pincel.new()
	_montana(pm, Vector2.ZERO, TAM_MONTANA)
	plantilla_montana = pm.malla()


# Dibuja un objeto del mundo en un lienzo de verdad (de cerca, ordenado con los palitos).
func dibujar_objeto(ci: CanvasItem, ob: Array) -> void:
	match ob[1]:
		0:
			var a: Array = ob[2]
			ci.draw_set_transform(a[0], 0.0, Vector2(a[1], a[1]))
			ci.draw_mesh(plantillas[a[2]], null)
			ci.draw_set_transform(Vector2.ZERO)
		1:
			var esc: float = ob[2][1] / TAM_MONTANA
			ci.draw_set_transform(ob[2][0], 0.0, Vector2(esc, esc))
			ci.draw_mesh(plantilla_montana, null)
			ci.draw_set_transform(Vector2.ZERO)
		2, 3:
			var clave = ob[2]["pos"] if ob[1] == 2 else ob[2]
			if not _mallas.has(clave):
				var pc := Pincel.new()
				if ob[1] == 2:
					_pueblo(pc, ob[2])
				else:
					_castillo(pc, Datos.NACIONES[ob[2]]["capital"], Datos.NACIONES[ob[2]]["color"], ob[2].begins_with("desconocida"))
				_mallas[clave] = pc.malla()
			ci.draw_mesh(_mallas[clave], null)
		4:
			_prision(ci, Datos.VILLANOS["ouster"]["guarida"])
		5:
			_casa_munecas(ci, Datos.VILLANOS["muneca"]["guarida"])
		6:
			_fortaleza_cristal(ci, Datos.VILLANOS["cristal"]["guarida"])


func dibujar_detalle(ci, d: Array) -> void:
	var p: Vector2 = d[0]
	match d[1]:
		0:
			var verde: Color = [Color("4f7d34"), Color("5d8c3c"), Color("6a9844"), Color("44702e")][d[2]]
			for k in 3:
				var a := -PI / 2 + (k - 1) * 0.45
				ci.draw_line(p + Vector2((k - 1) * 1.5, 0), p + Vector2.from_angle(a) * 6.0, verde, 1.2, true)
		1:
			var flor: Color = [Color("f2e05a"), Color("f4f1ea"), Color("d9708a"), Color("9a8ad8")][d[2]]
			ci.draw_line(p, p + Vector2(0, -4), Color("4f7d34"), 1.0, true)
			ci.draw_circle(p + Vector2(0, -4.5), 1.8, flor, true, -1, true)
		2:
			ci.draw_circle(p, 3.0 + d[2] * 0.6, Color("8d877c"), true, -1, true)
			ci.draw_circle(p + Vector2(-0.8, -0.8), 1.6 + d[2] * 0.3, Color("b3ada2"), true, -1, true)


func _contorno(ci, poli: PackedVector2Array, color: Color, w: float) -> void:
	var v := poli.duplicate()
	v.append(poli[0])
	ci.draw_polyline(v, color, w, true)


func _punteada(ci, pts: PackedVector2Array, color: Color, w: float, guion: float) -> void:
	var acumulado := 0.0
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var largo := a.distance_to(b)
		var k := 0.0
		while k < largo:
			var fin := minf(k + guion * 0.6, largo)
			if int((acumulado + k) / guion) % 2 == 0:
				ci.draw_line(a.lerp(b, k / largo), a.lerp(b, fin / largo), color, w, true)
			k += guion * 0.5
		acumulado += largo


func _elipse(ci, c: Vector2, r: Vector2, color: Color) -> void:
	ci.draw_set_transform(c, 0, Vector2(1, r.y / r.x))
	ci.draw_circle(Vector2.ZERO, r.x, color)
	ci.draw_set_transform(Vector2.ZERO)


# Los árboles (más chicos que antes, con copa de varias partes, luz y sombra).
func _arbol(ci, p: Vector2, tam: float, tipo: int) -> void:
	var k := tam
	if tipo == ARBOL_PINO_NEVADO or tipo == ARBOL_PINO:
		_elipse(ci, p + Vector2(3, 1) * k, Vector2(8, 2.6) * k, Color(0, 0, 0, 0.18))
		var nevado := tipo == ARBOL_PINO_NEVADO
		var oscuro := Color("244a3c") if nevado else Color("24503a")
		var claro := Color("3a6e58") if nevado else Color("3d7a4f")
		ci.draw_rect(Rect2(p + Vector2(-1.2, -5) * k, Vector2(2.4, 5) * k), Color("5c3a1f"))
		for n in 4:
			var arriba := p + Vector2(0, -27 + n * 5.5) * k
			var abajo := p + Vector2(0, -15 + n * 3.6) * k
			var ancho := (4.5 + n * 1.6) * k
			ci.draw_colored_polygon(PackedVector2Array([arriba, Vector2(p.x + ancho, abajo.y), Vector2(p.x - ancho, abajo.y)]), oscuro)
			ci.draw_colored_polygon(PackedVector2Array([arriba, Vector2(p.x, abajo.y), Vector2(p.x - ancho, abajo.y)]), claro)
			if nevado:
				ci.draw_colored_polygon(PackedVector2Array([arriba, arriba.lerp(Vector2(p.x + ancho, abajo.y), 0.45),
						arriba.lerp(Vector2(p.x - ancho, abajo.y), 0.45)]), Color("f4f8fc"))
				ci.draw_line(Vector2(p.x - ancho, abajo.y), Vector2(p.x + ancho * 0.2, abajo.y - 0.6 * k), Color("e8f0f8"), 1.3 * k)
			if calidad == 2:   # ultra: puntas de ramas en cada piso
				for s in [-1.0, -0.5, 0.5, 1.0]:
					var q := Vector2(p.x + ancho * s * 0.9, abajo.y)
					ci.draw_colored_polygon(PackedVector2Array([q + Vector2(-1.4, 0) * k, q + Vector2(1.4, 0) * k, q + Vector2(0, 1.8) * k]),
							claro if s < 0 else oscuro)
				ci.draw_line(arriba.lerp(Vector2(p.x - ancho, abajo.y), 0.5), arriba.lerp(Vector2(p.x, abajo.y), 0.5), oscuro.darkened(0.2), 0.4 * k)
		if calidad == 2:
			ci.draw_circle(p + Vector2(-1.5, -24) * k, 1.0 * k, claro.lightened(0.3))
		return
	if tipo in ARBOL_ACACIA:
		# acacia de sabana: tronco torcido y copa chata, amarilla
		_elipse(ci, p + Vector2(4, 1) * k, Vector2(12, 3) * k, Color(0, 0, 0, 0.16))
		var tronco := Color("6e4f33")
		ci.draw_line(p, p + Vector2(0.5, -8) * k, tronco, 2.2 * k)
		ci.draw_line(p + Vector2(0.5, -8) * k, p + Vector2(-5, -14) * k, tronco, 1.5 * k)
		ci.draw_line(p + Vector2(0.5, -8) * k, p + Vector2(5.5, -15) * k, tronco, 1.5 * k)
		ci.draw_line(p + Vector2(-2, -11) * k, p + Vector2(-8, -13.5) * k, tronco, 1.0 * k)
		var copa := Color("c9b04a") if tipo == ARBOL_ACACIA[0] else Color("b7aa48")
		_elipse(ci, p + Vector2(0.5, -15) * k, Vector2(12.5, 3.6) * k, copa.darkened(0.35))
		_elipse(ci, p + Vector2(0, -16.3) * k, Vector2(12, 3.4) * k, copa)
		_elipse(ci, p + Vector2(-5, -17.5) * k, Vector2(5.5, 2.0) * k, copa.lightened(0.2))
		_elipse(ci, p + Vector2(4.5, -17.2) * k, Vector2(4.5, 1.7) * k, copa.lightened(0.1))
		for d in [Vector2(-8, -15.5), Vector2(-1, -15), Vector2(7, -15.4)]:
			ci.draw_circle(p + d * k, 1.1 * k, copa.darkened(0.2))
		if calidad == 2:   # ultra: hojitas sueltas por toda la copa
			var r := RandomNumberGenerator.new()
			r.seed = tipo * 13
			for i in 40:
				var q := p + Vector2(r.randf_range(-11, 11), -16.3 + r.randf_range(-2.6, 2.6)) * k
				ci.draw_circle(q, 0.7 * k, copa.lightened(r.randf_range(-0.25, 0.3)))
		return
	# árbol de hojas: copa hecha de varias bolas, con luz de arriba a la izquierda
	var verdes := [Color("3f7d3a"), Color("4f8f3e"), Color("356b35")]
	var verde: Color = verdes[tipo % 3]
	_elipse(ci, p + Vector2(3, 1) * k, Vector2(9, 2.8) * k, Color(0, 0, 0, 0.18))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-1.7, 0.5) * k, p + Vector2(1.7, 0.5) * k,
			p + Vector2(1.0, -10) * k, p + Vector2(-1.0, -10) * k]), Color("6b4423"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.3, 0.5) * k, p + Vector2(1.7, 0.5) * k,
			p + Vector2(1.0, -10) * k, p + Vector2(0.3, -10) * k]), Color("4e311a"))
	ci.draw_line(p + Vector2(0, -7) * k, p + Vector2(-3.5, -11) * k, Color("6b4423"), 1.0 * k)
	var c := p + Vector2(0, -14) * k
	var bolas := [[Vector2(-4.5, 1), 5.2], [Vector2(4.5, 1.2), 5.0], [Vector2(0, -3.5), 6.2], [Vector2(-2, 2.5), 4.6], [Vector2(2.5, -1), 5.0]]
	for b in bolas:   # borde oscuro
		ci.draw_circle(c + (b[0] + Vector2(0.7, 0.9)) * k, (b[1] + 0.8) * k, verde.darkened(0.45))
	for b in bolas:
		ci.draw_circle(c + b[0] * k, b[1] * k, verde)
	for b in bolas:   # sombra abajo a la derecha de cada bola
		ci.draw_circle(c + (b[0] + Vector2(1.4, 1.6)) * k, b[1] * 0.55 * k, verde.darkened(0.16))
	ci.draw_circle(c + Vector2(-2.2, -5.5) * k, 2.8 * k, verde.lightened(0.22))
	ci.draw_circle(c + Vector2(-6, -0.5) * k, 2.0 * k, verde.lightened(0.16))
	ci.draw_circle(c + Vector2(2.5, -3) * k, 1.6 * k, verde.lightened(0.12))
	if calidad == 2:
		_arbol_ultra(ci, p, c, k, verde)


# Calidad ultra: raíces, corteza, ramas que asoman y cientos de hojitas con luz y sombra.
func _arbol_ultra(ci, p: Vector2, c: Vector2, k: float, verde: Color) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(verde.r8) * 31 + 7
	ci.draw_line(p + Vector2(-1.5, 0) * k, p + Vector2(-3.8, 1.2) * k, Color("4e311a"), 0.9 * k)
	ci.draw_line(p + Vector2(1.5, 0) * k, p + Vector2(3.6, 1.0) * k, Color("4e311a"), 0.9 * k)
	for y in [-2.5, -5.0, -7.5]:
		ci.draw_line(p + Vector2(-0.9, y) * k, p + Vector2(0.2, y - 1.2) * k, Color("3d2614"), 0.35 * k)
	ci.draw_line(p + Vector2(0.5, -9) * k, p + Vector2(4.5, -12) * k, Color("5a3a1e"), 0.8 * k)
	ci.draw_line(p + Vector2(-0.5, -10) * k, p + Vector2(-5, -15) * k, Color("5a3a1e"), 0.7 * k)
	for i in 70:
		var a := r.randf() * TAU
		var d := sqrt(r.randf())
		var q := c + Vector2(cos(a) * 8.5, sin(a) * 7.5 - 1.5) * d * k
		var luz := clampf((-(q.x - c.x) - (q.y - c.y)) / (11.0 * k), -1.0, 1.0)
		var col := verde.lightened(0.28 * luz) if luz > 0 else verde.darkened(-0.3 * luz)
		ci.draw_circle(q, (0.9 + r.randf() * 0.7) * k, col)
	for i in 6:   # hojas sueltas en el borde
		var a := -PI * 0.9 + r.randf() * PI * 0.8
		ci.draw_circle(c + Vector2(cos(a) * 10, sin(a) * 9 - 1) * k, 0.9 * k, verde.lightened(0.1))


func _montana(ci, p: Vector2, tam: float) -> void:
	var w := tam * 0.95
	var cima := p + Vector2(tam * 0.08, -tam)
	ci.draw_set_transform(p + Vector2(6, 2), 0, Vector2(1, 0.3))
	ci.draw_circle(Vector2.ZERO, w, Color(0, 0, 0, 0.15), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-w, 0), cima, p]), Color("a89f90"))
	ci.draw_colored_polygon(PackedVector2Array([cima, p + Vector2(w, 0), p]), Color("7c7366"))
	ci.draw_colored_polygon(PackedVector2Array([cima, cima.lerp(p + Vector2(w, 0), 0.36),
			cima.lerp(p, 0.43) + Vector2(2, 3), cima.lerp(p + Vector2(-w, 0), 0.36)]), Color("f3f6fa"))
	ci.draw_polyline(PackedVector2Array([p + Vector2(-w, 0), cima, p + Vector2(w, 0)]), Color("4e463c"), 2.0, true)


func _casita(ci, p: Vector2, techo: Color, e: float, nevado: bool) -> void:
	ci.draw_rect(Rect2(p + Vector2(-8, -10) * e, Vector2(16, 11) * e), Color("efdcb4"))
	ci.draw_rect(Rect2(p + Vector2(2, -10) * e, Vector2(6, 11) * e), Color("d9c49a"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-11, -9) * e, p + Vector2(0, -20) * e, p + Vector2(11, -9) * e]), techo)
	if nevado:
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -13) * e, p + Vector2(0, -20) * e, p + Vector2(7, -13) * e]), Color("f4f8fc"))
	ci.draw_rect(Rect2(p + Vector2(-2.5, -6) * e, Vector2(5, 7) * e), Color("6b4423"))
	ci.draw_rect(Rect2(p + Vector2(3.5, -8) * e, Vector2(3, 3) * e), Color("4a5a6a"))   # ventana
	ci.draw_polyline(PackedVector2Array([p + Vector2(-8, 1) * e, p + Vector2(-8, -10) * e, p + Vector2(8, -10) * e,
			p + Vector2(8, 1) * e, p + Vector2(-8, 1) * e]), Color(0.3, 0.2, 0.1, 0.6), 1.0, true)
	if calidad == 2:
		_casita_ultra(ci, p, techo, e, nevado)


# Calidad ultra: zócalo de piedra, vigas, tejas, chimenea, marco de ventana y una mata en la puerta.
func _casita_ultra(ci, p: Vector2, techo: Color, e: float, nevado: bool) -> void:
	var viga := Color("6b4423")
	ci.draw_rect(Rect2(p + Vector2(-8.5, -1.5) * e, Vector2(17, 2.5) * e), Color("9a9284"))
	for x in [-5.0, -1.0, 3.0, 7.0]:
		ci.draw_line(p + Vector2(x, -1.5) * e, p + Vector2(x, 1) * e, Color("7a7268"), 0.5 * e)
	ci.draw_line(p + Vector2(-8, -5) * e, p + Vector2(-2.5, -5) * e, viga, 0.8 * e)
	ci.draw_line(p + Vector2(-8, -10) * e, p + Vector2(-4, -2) * e, viga, 0.6 * e)
	ci.draw_line(p + Vector2(8, -5) * e, p + Vector2(2.5, -5) * e, viga, 0.8 * e)
	if not nevado:
		for k in 3:
			var y := -11.0 - k * 2.6
			var w := (y + 20.0) / 11.0 * 11.0
			ci.draw_line(p + Vector2(-w, y) * e, p + Vector2(w, y) * e, techo.darkened(0.3), 0.5 * e)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -20) * e, p + Vector2(11, -9) * e, p + Vector2(5, -9) * e]), Color(0, 0, 0, 0.12))
	ci.draw_rect(Rect2(p + Vector2(4.5, -19) * e, Vector2(2.5, 5) * e), Color("8a8276"))
	ci.draw_rect(Rect2(p + Vector2(4.2, -19.5) * e, Vector2(3.1, 1) * e), Color("a59d92"))
	ci.draw_rect(Rect2(p + Vector2(3.2, -8.3) * e, Vector2(3.6, 3.6) * e), viga, false, 0.6 * e)
	ci.draw_line(p + Vector2(5, -8.3) * e, p + Vector2(5, -4.7) * e, viga, 0.4 * e)
	ci.draw_rect(Rect2(p + Vector2(2.6, -4.6) * e, Vector2(4.8, 0.8) * e), viga)
	ci.draw_circle(p + Vector2(1.6, -2.5) * e, 0.45 * e, Color("e2b347"))
	ci.draw_circle(p + Vector2(-6, 0) * e, 1.8 * e, Color("3f7d3a"))
	ci.draw_circle(p + Vector2(-5, -0.6) * e, 1.2 * e, Color("5d9a4a"))
	ci.draw_circle(p + Vector2(-6.5, -0.8) * e, 0.5 * e, Color("d9708a"))


# Las casas de un pueblo: [posición, escala, es_iglesia, color del techo]. Siempre salen iguales.
func casas_de(pu: Dictionary) -> Array:
	if pu.has("_casas"):
		return pu["_casas"]
	var p: Vector2 = pu["pos"]
	var tam: int = pu["tam"]
	var r := RandomNumberGenerator.new()
	r.seed = int(p.x) * 7919 + int(p.y) * 104729
	var e: float = [0.0, 0.8, 0.9, 1.0][tam]
	var cant: int = [0, 3, 5, 8][tam]
	var casas := []
	for i in cant:
		var a := TAU * i / cant + r.randf_range(-0.4, 0.4)
		var d := r.randf_range(8, 14 + tam * 7)
		casas.append([p + Vector2(cos(a), sin(a) * 0.7) * d, e, false, TECHOS[r.randi_range(0, TECHOS.size() - 1)]])
	# el nivel de cada casa: en las villas y en los reinos hay casas más grandes
	var r3 := RandomNumberGenerator.new()
	r3.seed = int(p.x) * 31 + int(p.y) * 17 + 5
	var prob: Array = [[1, 1], [0.85, 1.0], [0.55, 0.93], [0.35, 0.8]][tam]
	for c in casas:
		var x := r3.randf() - (0.12 if pu["nacion"] != "" else 0.0)
		c.append(1 if x < prob[0] else (2 if x < prob[1] else 3))
	if tam >= 2:
		casas.append([p + Vector2(0, -2), e, true, Color.WHITE, 1])
	casas.sort_custom(func(x, y): return x[0].y < y[0].y)
	pu["_casas"] = casas
	return casas


# Cuántas casas de cada nivel tiene un pueblo: [nivel 1, nivel 2, nivel 3].
func niveles_de_casas(pu: Dictionary) -> Array:
	var n := [0, 0, 0]
	for c in casas_de(pu):
		if not c[2]:
			n[int(c[4]) - 1] += 1
	return n


func _pueblo(ci, pu: Dictionary) -> void:
	var p: Vector2 = pu["pos"]
	var tam: int = pu["tam"]
	var nevado := en_nieve(p)
	ci.draw_set_transform(p + Vector2(3, 3), 0, Vector2(1, 0.45))
	ci.draw_circle(Vector2.ZERO, 18 + tam * 10, Color(0.35, 0.28, 0.15, 0.22), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	for c in casas_de(pu):
		if c[2]:
			_iglesia(ci, c[0], c[1], nevado)
		elif int(c[4]) == 1:
			_casita(ci, c[0], c[3], c[1], nevado)
		else:
			_casa_grande(ci, c[0], c[3], c[1], nevado, int(c[4]))


# Casas de nivel 2 (dos pisos) y nivel 3 (de piedra, con torrecita).
func _casa_grande(ci, p: Vector2, techo: Color, e: float, nevado: bool, nivel: int) -> void:
	var pared := Color("efdcb4") if nivel == 2 else Color("cfc6b6")
	var sombra := Color("d9c49a") if nivel == 2 else Color("aaa294")
	var w := 10.0 if nivel == 2 else 11.0
	ci.draw_rect(Rect2(p + Vector2(-w, -18) * e, Vector2(w * 2, 19) * e), pared)
	ci.draw_rect(Rect2(p + Vector2(w * 0.3, -18) * e, Vector2(w * 0.7, 19) * e), sombra)
	ci.draw_line(p + Vector2(-w, -9) * e, p + Vector2(w, -9) * e, Color("8a6a48"), 0.9 * e)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-w - 3, -17) * e, p + Vector2(0, -28) * e, p + Vector2(w + 3, -17) * e]), techo)
	if nevado:
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -21.5) * e, p + Vector2(0, -28) * e, p + Vector2(7, -21.5) * e]), Color("f4f8fc"))
	ci.draw_rect(Rect2(p + Vector2(-2.5, -6) * e, Vector2(5, 7) * e), Color("6b4423"))
	for v in [Vector2(-7, -16), Vector2(3.5, -16), Vector2(3.5, -8), Vector2(-7, -8)]:
		ci.draw_rect(Rect2(p + v * e, Vector2(3, 3) * e), Color("4a5a6a"))
	if nivel == 3:   # torrecita de piedra con bandera
		ci.draw_rect(Rect2(p + Vector2(w - 5, -32) * e, Vector2(6, 16) * e), Color("b8afa0"))
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(w - 6, -32) * e, p + Vector2(w - 2, -38) * e, p + Vector2(w + 2, -32) * e]), techo.darkened(0.2))
		ci.draw_line(p + Vector2(w - 2, -38) * e, p + Vector2(w - 2, -43) * e, Color("4a3a2a"), 0.7 * e)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(w - 2, -43) * e, p + Vector2(w + 2, -42) * e, p + Vector2(w - 2, -41) * e]), Color("c0392b"))
		for x in [-w + 1.0, -w + 5.0, -w + 9.0]:
			ci.draw_line(p + Vector2(x, -18) * e, p + Vector2(x, 0) * e, Color(0, 0, 0, 0.12), 0.5 * e)
	ci.draw_rect(Rect2(p + Vector2(-w, -18) * e, Vector2(w * 2, 19) * e), Color(0.3, 0.2, 0.1, 0.6), false, 1.0)


func _iglesia(ci, p: Vector2, e: float, nevado: bool) -> void:
	ci.draw_rect(Rect2(p + Vector2(-6, -26) * e, Vector2(12, 27) * e), Color("e9dcc0"))
	ci.draw_rect(Rect2(p + Vector2(1, -26) * e, Vector2(5, 27) * e), Color("cdbd9c"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -25) * e, p + Vector2(0, -40) * e, p + Vector2(8, -25) * e]),
			Color("f4f8fc") if nevado else Color("5d6b80"))
	ci.draw_line(p + Vector2(0, -40) * e, p + Vector2(0, -47) * e, Color("4a3a2a"), 1.2, true)
	ci.draw_line(p + Vector2(-2.5, -44.5) * e, p + Vector2(2.5, -44.5) * e, Color("4a3a2a"), 1.2, true)
	ci.draw_rect(Rect2(p + Vector2(-2, -18) * e, Vector2(4, 6) * e), Color("3b2a1e"))


func _castillo(ci, p: Vector2, color: Color, oscuro: bool) -> void:
	var piedra := Color("b9b2a6") if not oscuro else Color("6e667a")
	var sombra := piedra.darkened(0.25)
	var linea := Color("3d362f")
	ci.draw_set_transform(p + Vector2(8, 4), 0, Vector2(1, 0.3))
	ci.draw_circle(Vector2.ZERO, 48, Color(0, 0, 0, 0.2), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	var muro := Rect2(p + Vector2(-34, -26), Vector2(68, 26))
	ci.draw_rect(muro, piedra)
	ci.draw_rect(Rect2(p + Vector2(0, -26), Vector2(34, 26)), sombra)
	for i in 7:
		ci.draw_rect(Rect2(p + Vector2(-34 + i * 10, -32), Vector2(6, 6)), piedra)
	ci.draw_rect(Rect2(p + Vector2(-13, -58), Vector2(26, 34)), piedra)
	ci.draw_rect(Rect2(p + Vector2(0, -58), Vector2(13, 34)), sombra)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-17, -58), p + Vector2(0, -80), p + Vector2(17, -58)]), color.darkened(0.15))
	ci.draw_rect(Rect2(p + Vector2(-4, -50), Vector2(8, 10)), Color("2c2622"))
	for x in [-38.0, 30.0]:
		ci.draw_rect(Rect2(p + Vector2(x, -44), Vector2(10, 44)), piedra if x < 0 else sombra)
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(x - 3, -44), p + Vector2(x + 5, -60), p + Vector2(x + 13, -44)]), color)
	ci.draw_rect(Rect2(p + Vector2(-7, -16), Vector2(14, 16)), Color("3b2a1e"))
	ci.draw_circle(p + Vector2(0, -16), 7, Color("3b2a1e"), true, -1, true)
	ci.draw_line(p + Vector2(0, -80), p + Vector2(0, -100), linea, 2.0, true)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -100), p + Vector2(20, -95), p + Vector2(0, -89)]), color)
	ci.draw_rect(muro, linea, false, 1.5)


func _muralla_cho(ci) -> void:
	var pts := PackedVector2Array()
	for i in 161:
		pts.append(muralla_centro + Vector2.from_angle(TAU * i / 160.0) * muralla_radio)
	ci.draw_polyline(pts, Color("4a4540"), 22.0, true)
	ci.draw_polyline(pts, Color("a7a19a"), 15.0, true)
	_punteada(ci, pts, Color("cfcac2"), 4.0, 10.0)
	for i in 20:
		var p := muralla_centro + Vector2.from_angle(TAU * i / 20.0) * muralla_radio
		ci.draw_circle(p, 14, Color("4a4540"), true, -1, true)
		ci.draw_circle(p, 11, Color("bdb7af"), true, -1, true)
		ci.draw_circle(p + Vector2(-2, -2), 4, Color(1, 1, 1, 0.3), true, -1, true)
	var puerta := muralla_centro + Vector2(0, muralla_radio)
	ci.draw_rect(Rect2(puerta + Vector2(-22, -18), Vector2(44, 30)), Color("6e6860"))
	ci.draw_rect(Rect2(puerta + Vector2(-10, -8), Vector2(20, 20)), Color("2a2420"))
	for x in [-6.0, 0.0, 6.0]:
		ci.draw_line(puerta + Vector2(x, -8), puerta + Vector2(x, 12), Color("8a8278"), 1.5, true)


func _prision(ci: CanvasItem, p: Vector2) -> void:
	ci.draw_set_transform(p + Vector2(6, 3), 0, Vector2(1, 0.3))
	ci.draw_circle(Vector2.ZERO, 34, Color(0, 0, 0, 0.2), true, -1, true)
	ci.draw_set_transform(Vector2.ZERO)
	ci.draw_rect(Rect2(p + Vector2(-18, -62), Vector2(36, 62)), Color("7d7a80"))
	ci.draw_rect(Rect2(p + Vector2(2, -62), Vector2(16, 62)), Color("625f66"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-18, -62), p + Vector2(-10, -70), p + Vector2(-2, -64),
			p + Vector2(6, -72), p + Vector2(18, -62)]), Color("7d7a80"))
	ci.draw_rect(Rect2(p + Vector2(-8, -48), Vector2(16, 16)), Color("1d1b22"))
	for x in [-4.0, 0.0, 4.0]:
		ci.draw_line(p + Vector2(x, -48), p + Vector2(x, -32), Color("9da3ad"), 2.0, true)
	ci.draw_line(p + Vector2(4, -32), p + Vector2(10, -24), Color("9da3ad"), 2.0, true)
	Util.brillo(ci, p + Vector2(0, -36), 50, Color("4f63ff"), 0.4)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-18, -20), p + Vector2(-34, -16), p + Vector2(-18, -10)]), Color("2f48c9"))


func _casa_munecas(ci: CanvasItem, p: Vector2) -> void:
	Util.brillo(ci, p + Vector2(0, -30), 70, Color("a04ad0"), 0.5)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-24, 0), p + Vector2(-22, -34), p + Vector2(22, -38), p + Vector2(24, 0)]), Color("4b3558"))
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-30, -32), p + Vector2(2, -62), p + Vector2(28, -36)]), Color("2c1e36"))
	ci.draw_rect(Rect2(p + Vector2(-14, -26), Vector2(10, 10)), Color("ffd36b"))
	ci.draw_rect(Rect2(p + Vector2(6, -28), Vector2(10, 10)), Color("c07cf0"))
	ci.draw_rect(Rect2(p + Vector2(-5, -14), Vector2(10, 14)), Color("1a1020"))


func _fortaleza_cristal(ci: CanvasItem, p: Vector2) -> void:
	Util.brillo(ci, p + Vector2(0, -30), 110, Color("ff6ab8"), 0.55)
	Figuras.ci = ci
	Figuras.o = Vector2.ZERO
	Figuras.s = 1.0
	Figuras.espejo = 1.0
	var picos := [[-30, 0, 18], [-12, -10, 30], [8, -6, 38], [26, 2, 22], [40, 8, 14], [-44, 8, 12]]
	for k in picos:
		Figuras.cristal(p + Vector2(k[0], k[1] - k[2]), k[2] * 0.75, 0, Color("f27bbb"))
