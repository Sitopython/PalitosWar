# Sonido del ambiente, generado en el momento (no hay archivos de audio):
# - viento suave con ráfagas que mueven las hojas,
# - de día: pájaros, un pájaro carpintero en el bosque y chicharras al mediodía,
# - al amanecer: un gallo,
# - de noche: grillos, un búho y, cerca del agua, ranas,
# - cerca del río o del mar: un murmullo de agua bajito, con alguna gotita,
# - en las peleas: espadas que chocan y gritos,
# - al construir o mejorar: martillazos (tum, tum, tum).
# juego.gd le dice cada cuadro la hora, cuánta agua y bosque hay cerca y si hay una pelea.
extends Node

const FRECUENCIA := 22050.0
const VOLUMENES := [0.0, 0.35, 0.65, 1.0]   # apagado, bajo, medio, alto

var dia := 1.0          # 1 = pleno día, 0 = noche
var hora := 12.0
var agua := 0.0         # 0 = lejos del agua, 1 = al lado
var bosque := 0.3       # 1 = en el medio del bosque
var pelea := 0.0        # 0 = paz, 1 = batalla con todo
var volumen := 0.65
var _prox_buho := 8.0
var _prox_rana := 2.0
var _prox_carpintero := 6.0
var _gallo_dia := -1.0
var _hojas := 0.0
var _hojas2 := 0.0
var _rafaga := 0.0

var _jugador: AudioStreamPlayer
var _salida: AudioStreamGeneratorPlayback
var _rng := RandomNumberGenerator.new()
var _t := 0.0                     # segundos de audio generados
# filtros y estados
var _viento := 0.0
var _viento2 := 0.0
var _agua1 := 0.0
var _agua2 := 0.0
var _lfo := 0.0
# voces activas: pájaros, gotas, espadas y gritos
var _voces: Array = []           # {tipo, t, dur, f0, f1, amp, fase, ...}
var _prox_pajaro := 1.0
var _prox_gota := 0.5
var _prox_golpe := 0.3
var _prox_grito := 1.0
var _grillo_fase := [0.0, 0.0]
var _dia_suave := 1.0
var _agua_suave := 0.0
var _pelea_suave := 0.0


func _ready() -> void:
	_rng.randomize()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = FRECUENCIA
	gen.buffer_length = 0.25
	_jugador = AudioStreamPlayer.new()
	_jugador.stream = gen
	_jugador.volume_db = -4.0
	add_child(_jugador)
	_jugador.play()
	_salida = _jugador.get_stream_playback() as AudioStreamGeneratorPlayback


func _process(_dt: float) -> void:
	if _salida == null:
		return
	var n := _salida.get_frames_available()
	if n <= 0:
		return
	var buf := PackedVector2Array()
	buf.resize(n)
	var paso := 1.0 / FRECUENCIA
	for i in n:
		# los parámetros cambian de a poco, para que nada aparezca de golpe
		_dia_suave += (dia - _dia_suave) * 0.00005
		_agua_suave += (agua - _agua_suave) * 0.00005
		_pelea_suave += (pelea - _pelea_suave) * 0.0002
		var s := _muestra(paso)
		var v := clampf(s * volumen, -1.0, 1.0)
		buf[i] = Vector2(v, v)
		_t += paso
	_salida.push_buffer(buf)


func _muestra(dt: float) -> float:
	var ruido := _rng.randf() * 2.0 - 1.0
	var s := 0.0
	# viento: ruido muy filtrado, apenas se nota
	_viento += (ruido - _viento) * 0.02
	_viento2 += (_viento - _viento2) * 0.02
	_lfo += dt * 0.11
	s += _viento2 * (0.35 + 0.25 * sin(_lfo * TAU)) * (0.5 + 0.5 * _dia_suave)
	# agua: murmullo grave que sube y baja, y alguna gotita
	if _agua_suave > 0.01:
		_agua1 += (ruido - _agua1) * 0.12
		_agua2 += (_agua1 - _agua2) * 0.25
		var ola := 0.55 + 0.45 * sin(_t * 0.7) * sin(_t * 0.23 + 1.0)
		s += (_agua1 - _agua2) * 0.55 * _agua_suave * ola
		_prox_gota -= dt
		if _prox_gota <= 0.0:
			_prox_gota = _rng.randf_range(0.25, 1.4)
			_voces.append({"tipo": "gota", "t": 0.0, "dur": 0.07, "f0": _rng.randf_range(700, 1300), "f1": 0.0,
				"amp": 0.05 * _agua_suave, "fase": 0.0})
			_voces[-1]["f1"] = _voces[-1]["f0"] * 1.6
	# hojas: cuando sopla una ráfaga, un susurro agudo
	_rafaga = 0.5 + 0.5 * sin(_t * 0.17) * sin(_t * 0.071 + 2.0)
	_hojas += (ruido - _hojas) * 0.6
	_hojas2 += (_hojas - _hojas2) * 0.35
	s += (_hojas - _hojas2) * 0.05 * pow(_rafaga, 3.0) * (0.4 + 0.6 * bosque)
	# cada voz nueva, según la hora
	_ambiente(dt)
	# pájaros de día
	_prox_pajaro -= dt
	if _prox_pajaro <= 0.0:
		_prox_pajaro = _rng.randf_range(1.5, 6.0)
		if _rng.randf() < _dia_suave:
			_pajaro()
	# grillos de noche: un zumbido agudo que va a pulsitos
	var noche := 1.0 - _dia_suave
	if noche > 0.05:
		for g in 2:
			var f: float = [4300.0, 3900.0][g]
			_grillo_fase[g] = fmod(_grillo_fase[g] + dt, [0.62, 0.81][g])
			var tg: float = _grillo_fase[g]
			if tg < 0.12:   # tres pulsitos
				var pulso := 0.5 - 0.5 * cos(tg * 3.0 / 0.12 * TAU)
				s += sin(_t * f * TAU) * pulso * 0.035 * noche
	# chicharras al mediodía: un zumbido agudo que crece y se apaga
	var mediodia := clampf(1.0 - absf(hora - 13.5) / 2.5, 0.0, 1.0)
	if mediodia > 0.0:
		var ola := clampf(sin(_t * 0.45) * 1.6 - 0.4, 0.0, 1.0)
		s += sin(_t * 5200.0 * TAU) * (0.5 + 0.5 * sin(_t * 95.0 * TAU)) * 0.012 * mediodia * ola * (0.3 + 0.7 * bosque)
	# pelea: espadas que chocan y gritos
	if _pelea_suave > 0.02:
		_prox_golpe -= dt
		if _prox_golpe <= 0.0:
			_prox_golpe = _rng.randf_range(0.12, 0.6) / maxf(0.3, _pelea_suave)
			_voces.append({"tipo": "espada", "t": 0.0, "dur": 0.45, "f0": _rng.randf_range(0.85, 1.2), "f1": 0.0,
				"amp": 0.16 * _pelea_suave, "fase": 0.0})
		_prox_grito -= dt
		if _prox_grito <= 0.0:
			_prox_grito = _rng.randf_range(0.6, 2.2) / maxf(0.3, _pelea_suave)
			var f0 := _rng.randf_range(260, 520)
			_voces.append({"tipo": "grito", "t": 0.0, "dur": _rng.randf_range(0.35, 0.7), "f0": f0, "f1": f0 * 0.7,
				"amp": 0.09 * _pelea_suave, "fase": 0.0, "r1": 0.0, "r1b": 0.0, "r2": 0.0, "r2b": 0.0})
		s += (ruido * 0.04) * _pelea_suave   # bullicio
	# las voces que están sonando
	var i := 0
	while i < _voces.size():
		var v: Dictionary = _voces[i]
		v["t"] += dt
		if v["t"] < 0.0:   # todavía no le toca (las notas de un pájaro van una atrás de otra)
			i += 1
			continue
		var k: float = v["t"] / v["dur"]
		if k >= 1.0:
			_voces.remove_at(i)
			continue
		match v["tipo"]:
			"nota", "gota":
				var f: float = lerpf(v["f0"], v["f1"], k)
				v["fase"] += f * dt
				s += sin(v["fase"] * TAU) * sin(k * PI) * v["amp"]
			"espada":
				# varias frecuencias que no combinan (suena a metal) y un golpe de ruido al principio
				var tt: float = v["t"]
				var esc: float = v["f0"]
				var metal := sin(tt * 1180.0 * esc * TAU) + 0.7 * sin(tt * 1630.0 * esc * TAU) \
						+ 0.5 * sin(tt * 2510.0 * esc * TAU) + 0.35 * sin(tt * 3270.0 * esc * TAU)
				s += (metal * exp(-tt * 11.0) * 0.4 + ruido * exp(-tt * 60.0)) * v["amp"]
			"golpe":   # martillazo: un golpe grave sobre madera
				var tt: float = v["t"]
				s += (sin(tt * TAU * lerpf(140.0, 70.0, minf(1.0, tt * 8.0))) * exp(-tt * 14.0) * 0.9
						+ ruido * exp(-tt * 90.0) * 0.6) * v["amp"]
			"toc":   # golpecito seco (pájaro carpintero)
				var tt: float = v["t"]
				s += (sin(tt * TAU * v["f0"]) * 0.6 + ruido * 0.5) * exp(-tt * 160.0) * v["amp"]
			"croar":   # rana: tono grave que vibra rápido
				var tt: float = v["t"]
				v["fase"] = fmod(v["fase"] + v["f0"] * dt, 1.0)
				var am := 0.5 + 0.5 * sin(tt * TAU * 32.0)
				s += (float(v["fase"]) * 2.0 - 1.0) * am * sin(k * PI) * v["amp"]
			"grito":
				# una "a" gritada: diente de sierra que baja de tono, con dos resonancias de voz
				var f: float = lerpf(v["f0"], v["f1"], k) * (1.0 + 0.03 * sin(v["t"] * 33.0))
				v["fase"] = fmod(v["fase"] + f * dt, 1.0)
				var saw: float = v["fase"] * 2.0 - 1.0
				v["r1"] = _resonar(v, "r1", saw, 800.0, 0.94)
				v["r2"] = _resonar(v, "r2", saw, 1250.0, 0.93)
				var env := minf(1.0, k * 8.0) * (1.0 - k)
				s += (v["r1"] * 0.6 + v["r2"] * 0.4) * env * v["amp"] * 0.25
		i += 1
	return s


# Un filtro resonante muy simple (dos polos) para darle forma de voz al grito.
func _resonar(v: Dictionary, clave: String, x: float, f: float, r: float) -> float:
	var w := TAU * f / FRECUENCIA
	var y: float = x * (1.0 - r) + 2.0 * r * cos(w) * float(v[clave]) - r * r * float(v[clave + "b"])
	v[clave + "b"] = v[clave]
	return y


# Martillazos al construir o mejorar algo: tum, tum, tum (y un tac de madera).
func martillar() -> void:
	for i in 4:
		_voces.append({"tipo": "golpe", "t": -i * 0.3, "dur": 0.35, "f0": 0.0, "f1": 0.0, "amp": 0.55, "fase": 0.0})
	_voces.append({"tipo": "toc", "t": -1.3, "dur": 0.08, "f0": 900.0, "f1": 0.0, "amp": 0.3, "fase": 0.0})


# Las voces del ambiente que aparecen de a ratos.
func _ambiente(dt: float) -> void:
	var noche := 1.0 - _dia_suave
	# búho de noche: "hu... huuu"
	_prox_buho -= dt
	if _prox_buho <= 0.0:
		_prox_buho = _rng.randf_range(14.0, 35.0)
		if noche > 0.6:
			var f := _rng.randf_range(360, 420)
			var amp := 0.07 * noche
			_voces.append({"tipo": "nota", "t": 0.0, "dur": 0.35, "f0": f * 1.05, "f1": f, "amp": amp, "fase": 0.0})
			_voces.append({"tipo": "nota", "t": -0.55, "dur": 0.8, "f0": f, "f1": f * 0.92, "amp": amp, "fase": 0.0})
	# ranas de noche, cerca del agua
	_prox_rana -= dt
	if _prox_rana <= 0.0:
		_prox_rana = _rng.randf_range(0.4, 2.5)
		if noche > 0.4 and _agua_suave > 0.2:
			var f := _rng.randf_range(120, 190)
			for i in _rng.randi_range(1, 3):
				_voces.append({"tipo": "croar", "t": -i * 0.22, "dur": 0.16, "f0": f, "f1": 0.0, "amp": 0.06 * _agua_suave * noche, "fase": 0.0})
	# pájaro carpintero de día, en el bosque
	_prox_carpintero -= dt
	if _prox_carpintero <= 0.0:
		_prox_carpintero = _rng.randf_range(10.0, 30.0)
		if _dia_suave > 0.6 and _rng.randf() < bosque:
			var f := _rng.randf_range(1200, 1800)
			for i in _rng.randi_range(8, 14):
				_voces.append({"tipo": "toc", "t": -i * 0.055, "dur": 0.05, "f0": f, "f1": 0.0, "amp": 0.12 * _dia_suave, "fase": 0.0})
	# el gallo, una vez cada mañana
	if hora > 5.5 and hora < 7.0 and _gallo_dia < 0.0:
		_gallo_dia = 1.0
		var t0 := 0.0
		for n in [[620.0, 0.12], [700.0, 0.12], [760.0, 0.14], [820.0, 0.55]]:
			_voces.append({"tipo": "grito", "t": -t0, "dur": n[1], "f0": n[0], "f1": n[0] * (0.75 if n[1] > 0.3 else 1.0),
				"amp": 0.07, "fase": 0.0, "r1": 0.0, "r1b": 0.0, "r2": 0.0, "r2b": 0.0})
			t0 += n[1] + 0.03
	elif hora > 8.0:
		_gallo_dia = -1.0


# Un pájaro: de 2 a 6 notitas agudas que suben o bajan.
func _pajaro() -> void:
	var base := _rng.randf_range(2400, 4200)
	var notas := _rng.randi_range(2, 6)
	var t0 := 0.0
	var amp := _rng.randf_range(0.03, 0.06) * _dia_suave
	var sube := _rng.randf() < 0.5
	for n in notas:
		var dur := _rng.randf_range(0.05, 0.13)
		var f0 := base * _rng.randf_range(0.9, 1.1)
		var f1 := f0 + (_rng.randf_range(300, 900) * (1.0 if sube else -1.0))
		_voces.append({"tipo": "nota", "t": -t0, "dur": dur, "f0": f0, "f1": f1, "amp": amp, "fase": 0.0})
		t0 += dur + _rng.randf_range(0.02, 0.09)
