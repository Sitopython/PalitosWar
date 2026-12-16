# Bosque nevado de noche, ilustrado (se usa en el menú, la cinemática y el nombre).
# Todo es vectorial: se ve liso a cualquier tamaño.
extends Node2D

const Util = preload("res://scripts/util.gd")
const Figuras = preload("res://scripts/figuras.gd")

const W := 1280
const H := 720
const ANCHO_CAPA := 1600.0   # las capas se repiten de costado

# Configurables ANTES de add_child()
var suelo := 560.0
var semilla := 7
var luna := Vector2(1040, 130)
var velocidad := 70.0          # qué tan rápido avanza el paisaje
var palito_x := -1.0           # -1 = sin palito caminando

var rng := RandomNumberGenerator.new()
var estrellas := []
var copos := []
var huellas := []
var montanas := PackedVector2Array()
var capas := []               # [factor, base, color, nieve, [[x, alto], ...]]
var scroll := 0.0
var t := 0.0
var ultimo_paso := 0


func _ready() -> void:
	rng.seed = semilla
	for i in 140:
		estrellas.append([Vector2(rng.randf_range(0, W), rng.randf_range(0, suelo * 0.6)),
				rng.randf() * TAU, rng.randf_range(0.8, 2.0)])
	# cordillera lejana
	var f := [rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU]
	var x := 0.0
	while x <= ANCHO_CAPA:
		var a := TAU * x / ANCHO_CAPA
		var alto := 55 * sin(a * 3 + f[0]) + 30 * sin(a * 7 + f[1]) + 14 * sin(a * 17 + f[2])
		montanas.append(Vector2(x, suelo - 150 - alto))
		x += 16.0
	capas.append([0.25, suelo + 4, Color("26355e"), Color("8b9bc8"), _pinos(26, 40, 70)])
	capas.append([0.5, suelo + 12, Color("172443"), Color("b4c3e3"), _pinos(16, 80, 120)])
	for i in 200:
		copos.append(_nuevo_copo(true))


func _pinos(cantidad: int, alto_min: float, alto_max: float) -> Array:
	var lista := []
	for i in cantidad:
		lista.append([(i + rng.randf() * 0.8) * ANCHO_CAPA / cantidad, rng.randf_range(alto_min, alto_max)])
	return lista


func _nuevo_copo(inicial: bool) -> Array:
	var cerca := rng.randf() < 0.25
	return [rng.randf_range(0, W), rng.randf_range(0, H) if inicial else -6.0,
			rng.randf_range(70, 120) if cerca else rng.randf_range(28, 60),
			rng.randf_range(2.6, 4.0) if cerca else rng.randf_range(1.0, 2.2), rng.randf() * TAU]


func _process(dt: float) -> void:
	t += dt
	scroll += velocidad * dt
	for i in copos.size():
		var c: Array = copos[i]
		c[1] += c[2] * dt
		c[0] += (sin(t * 1.3 + c[4]) * 20 - velocidad * 0.25 * c[3] * 0.5) * dt
		if c[1] > H + 6:
			copos[i] = _nuevo_copo(false)
		else:
			c[0] = fposmod(c[0], W)
	queue_redraw()


# ---------------------------------------------------------------- dibujo
func _pino(x: float, base: float, alto: float, color: Color, nieve: Color) -> void:
	var tronco := maxf(3.0, alto / 12.0)
	draw_rect(Rect2(x - tronco / 2, base - alto / 6, tronco, alto / 6 + 4), color.darkened(0.3))
	for k in 3:
		var arriba := base - alto + k * alto * 0.24
		var abajo := arriba + alto * 0.42
		var mitad := alto * 0.14 * (k + 1) + 2
		draw_colored_polygon(PackedVector2Array([Vector2(x, arriba), Vector2(x + mitad, abajo), Vector2(x - mitad, abajo)]), color)
		# nieve en la punta y en el borde de cada piso
		draw_colored_polygon(PackedVector2Array([Vector2(x, arriba), Vector2(x + mitad * 0.35, arriba + alto * 0.12),
				Vector2(x - mitad * 0.45, arriba + alto * 0.14)]), nieve)
		draw_line(Vector2(x - mitad, abajo), Vector2(x + mitad * 0.2, abajo - 2), nieve, maxf(2.0, alto / 45.0), true)


func _capa_pinos(c: Array) -> void:
	var off := fposmod(scroll * c[0], ANCHO_CAPA)
	for d in [-off, ANCHO_CAPA - off]:
		for p in c[4]:
			var x: float = p[0] + d
			if x > -80 and x < W + 80:
				_pino(x, c[1], p[1], c[2], c[3])


func _draw() -> void:
	Util.degradado(self, Rect2(0, 0, W, suelo), Color("070a1c"), Color("33457a"))
	Util.degradado(self, Rect2(0, suelo, W, H - suelo), Color("33457a"), Color("33457a"))
	for e in estrellas:
		var v := 0.45 + 0.5 * (0.5 + 0.5 * sin(t * 2 + e[1]))
		draw_circle(e[0], e[2], Color(1, 1, 0.95, v), true, -1, true)
	Util.brillo(self, luna, 150, Color("aeb8e8"), 0.7)
	draw_circle(luna, 44, Color("f1eed8"), true, -1, true)
	for k in [[-14, -12, 8], [12, 10, 11], [6, -20, 5], [-18, 14, 5]]:
		draw_circle(luna + Vector2(k[0], k[1]), k[2], Color("dcd8bf"), true, -1, true)
	# cordillera
	var off := fposmod(scroll * 0.08, ANCHO_CAPA)
	for d in [-off, ANCHO_CAPA - off]:
		var pts := PackedVector2Array()
		for p in montanas:
			pts.append(p + Vector2(d, 0))
		var cuerpo := pts.duplicate()
		cuerpo.append(Vector2(ANCHO_CAPA + d, suelo + 10))
		cuerpo.append(Vector2(d, suelo + 10))
		draw_colored_polygon(cuerpo, Color("2f3e6c"))
		draw_polyline(pts, Color("a9b6dd"), 3.0, true)
	for c in capas:
		_capa_pinos(c)
	# suelo nevado
	var suelo_pts := PackedVector2Array()
	var x := 0.0
	while x <= W:
		suelo_pts.append(Vector2(x, suelo + 4 * sin((x + scroll) / 70.0)))
		x += 20.0
	var relleno := suelo_pts.duplicate()
	relleno.append(Vector2(W, H))
	relleno.append(Vector2(0, H))
	draw_colored_polygon(relleno, Color("d9e3f2"))
	draw_polyline(suelo_pts, Color("f6f9ff"), 4.0, true)
	for i in 30:
		var px := fposmod(i * 97.0 - scroll, W + 100) - 50
		draw_set_transform(Vector2(px, suelo + 40 + (i % 5) * 26), 0, Vector2(1, 0.25))
		draw_circle(Vector2.ZERO, 18 + (i % 3) * 8, Color(0.6, 0.68, 0.85, 0.35), true, -1, true)
		draw_set_transform(Vector2.ZERO)

	if palito_x >= 0:
		var caminando := velocidad > 0
		var pie := Vector2(palito_x, suelo + 8)
		if caminando:
			var paso := int(t * 3.4)
			if paso != ultimo_paso:
				ultimo_paso = paso
				huellas.append(scroll + palito_x + (5.0 if paso % 2 == 1 else -5.0))
			huellas = huellas.filter(func(h): return h - scroll > -20)
			for h in huellas:
				draw_set_transform(Vector2(h - scroll, pie.y + 3), 0, Vector2(1, 0.4))
				draw_circle(Vector2.ZERO, 5, Color("a9b8d6"), true, -1, true)
				draw_set_transform(Vector2.ZERO)
		dibujar_palito(pie, caminando)

	# pinos de adelante, muy oscuros
	var off_c := fposmod(scroll * 1.6, ANCHO_CAPA)
	for d in [-off_c, ANCHO_CAPA - off_c]:
		for px in [180.0, 820.0, 1350.0]:
			if px + d > -200 and px + d < W + 200:
				_pino(px + d, H + 40, 330, Color("0b1222"), Color("c9d6ee"))
	for c in copos:
		draw_circle(Vector2(c[0], c[1]), c[3], Color(1, 1, 1, 0.85 if c[3] > 2.5 else 0.6), true, -1, true)


# Palito (stickman) con bufanda roja. Si camina, mueve piernas y brazos.
func dibujar_palito(pie: Vector2, caminando: bool = true) -> void:
	var paso := sin(t * 7) * 8.0 if caminando else 0.0
	var rebote := absf(sin(t * 7)) * 1.5 if caminando else 0.0
	var pose := {
		"cab": Vector2(0, -52 - rebote), "cue": Vector2(0, -43 - rebote), "hom": Vector2(0, -40 - rebote),
		"cad": Vector2(0, -22 - rebote), "pi": Vector2(-paso, 0), "pd": Vector2(paso, 0),
		"mi": Vector2(paso * 0.9, -24 - rebote), "md": Vector2(-paso * 0.9, -24 - rebote),
		"sin_sombra": true,
	}
	Figuras.ci = self
	Figuras.o = pie
	Figuras.s = 1.9
	Figuras.t = t
	Figuras.espejo = 1.0
	Figuras.cuerpo(Color("10121a"), pose)
	# bufanda flameando con el viento
	var cuello := Vector2(0, -43 - rebote)
	Figuras.L(cuello + Vector2(-5, 0), cuello + Vector2(5, 0), Color("c8302c"), 4)
	var pts := PackedVector2Array()
	for i in 6:
		var k := float(i)
		pts.append(Figuras.P(cuello + Vector2(-3 - k * 4, 1 + sin(t * 9 + k) * 1.5 + k * 0.6)))
	draw_polyline(pts, Color("c8302c"), 3.2 * 1.9, true)
