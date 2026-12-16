# Un palito (stickman) que pasea cerca de su pueblo o de su capital.
# Cada uno tiene su oficio y su ropa. No cruza montañas ni el agua,
# y los de Chochocity nunca salen de las murallas.
extends RefCounted

const Mundo = preload("res://scripts/mundo.gd")
const Figuras = preload("res://scripts/figuras.gd")

const TELAS := [Color("b5523b"), Color("4f7a3a"), Color("3f5f8f"), Color("8a6a3a"), Color("7a4a7a"),
	Color("c08a3a"), Color("5a7f7f"), Color("9a3a4a"), Color("d6c39a"), Color("6a6a72")]

var nacion: String         # "" si es de un pueblo libre
var mundo: Mundo
var rng: RandomNumberGenerator
var casa := Vector2.ZERO   # el centro de su pueblo
var radio := 220.0         # cuánto se aleja de casa
var pos := Vector2.ZERO    # en unidades del mundo
var destino := Vector2.ZERO
var vel := 14.0
var fase := 0.0
var espera := 0.0
var ropa := {}


func _init(p_nacion: String, p_casa: Vector2, p_radio: float, p_mundo: Mundo, p_rng: RandomNumberGenerator) -> void:
	nacion = p_nacion
	mundo = p_mundo
	rng = p_rng
	casa = p_casa
	radio = p_radio
	pos = casa + Vector2(0, 30)
	for i in 40:
		var p := casa + Vector2(rng.randf_range(-radio, radio), rng.randf_range(-radio, radio) * 0.8) * 0.6
		if mundo.caminable(p, nacion):
			pos = p
			break
	vel = rng.randf_range(10, 20)
	fase = rng.randf() * TAU
	var oficio: String = Figuras.OFICIOS[rng.randi_range(0, Figuras.OFICIOS.size() - 1)]
	var tela: Color = TELAS[rng.randi_range(0, TELAS.size() - 1)]
	if oficio == "soldado" and nacion != "":
		tela = Datos.NACIONES[nacion]["color"].darkened(0.1)
	elif oficio == "monje":
		tela = Color("6b5236")
	ropa = {"oficio": oficio, "tela": tela, "tela2": TELAS[rng.randi_range(0, TELAS.size() - 1)], "mira": 1.0}
	if oficio == "nino":
		vel *= 1.3
	_nuevo_destino()


# Elige adónde ir: un lugar cerca de casa al que se pueda llegar en línea recta
# sin pisar montañas, agua ni tierras de otro reino.
func _nuevo_destino() -> void:
	destino = pos
	for i in 10:
		var p := pos + Vector2(rng.randf_range(-130, 130), rng.randf_range(-100, 100))
		if pos.distance_to(casa) > radio * 1.3:   # se fue lejos (o se mudó): vuelve para casa
			p = pos + (casa - pos).limit_length(140.0) + Vector2(rng.randf_range(-30, 30), rng.randf_range(-30, 30))
		if p.distance_to(casa) > radio:
			p = p.lerp(casa, 0.5)
		if _camino_libre(pos, p):
			destino = p
			break
	espera = rng.randf_range(0.5, 4.0)


func _camino_libre(a: Vector2, b: Vector2) -> bool:
	var pasos := maxi(1, int(a.distance_to(b) / 18.0))
	for k in range(1, pasos + 1):
		if not mundo.caminable(a.lerp(b, float(k) / pasos), nacion):
			return false
	return true


func actualizar(dt: float) -> void:
	if espera > 0:
		espera -= dt
		return
	var falta := destino - pos
	if falta.length() < 2:
		_nuevo_destino()
		return
	fase += dt * vel * 0.55
	if absf(falta.x) > 0.5:
		ropa["mira"] = signf(falta.x)
	pos += falta.normalized() * minf(falta.length(), vel * dt)


# Cambia el lugar donde pasea (por ejemplo, cuando va a entrenar).
func mudar(p_casa: Vector2, p_radio: float) -> void:
	if p_casa == casa and p_radio == radio:
		return
	casa = p_casa
	radio = p_radio
	espera = 0.0
	_nuevo_destino()


func caminando() -> bool:
	return espera <= 0
