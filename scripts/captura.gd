# Herramienta de prueba: si el juego se abre con "-- --foto=ARCHIVO.png",
# saca una foto de la pantalla a los pocos segundos y se cierra.
# En una partida normal no hace nada.
extends Node

var archivo := ""
var espera := 2.5


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--foto="):
			archivo = a.substr(7)
		elif a.begins_with("--espera="):
			espera = float(a.substr(9))
	if archivo == "":
		set_process(false)


func _process(dt: float) -> void:
	espera -= dt
	if espera <= 0:
		get_viewport().get_texture().get_image().save_png(archivo)
		get_tree().quit()
