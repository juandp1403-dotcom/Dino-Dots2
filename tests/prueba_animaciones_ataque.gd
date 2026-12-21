extends PruebaBase
## La animación de cada ataque termina siempre, la use el jugador o el rival: si una se queda esperando algo que
## ya acabó, el combate se pega (pasó con Giro de lava en la v1.3). El tiempo va acelerado, así que los cuadros
## son largos, como en un tirón del PC, que es cuando pasaba.

const ESCENA: String = "res://scenes/combate/pantalla_combate.tscn"
const ESCALAS: Array[float] = [3.0, 12.0]
## Segundos de juego: la animación más larga dura unos cuatro.
const MAX_SEGUNDOS: float = 15.0

var _pantalla: Node


func ejecutar() -> void:
	var catalogo: Node = autoload("Catalogo")
	autoload("EstadoJuego").nueva_partida("hombre", "")
	var total: int = 0
	for escala: float in ESCALAS:
		Engine.time_scale = escala
		await _abrir()
		for id: StringName in catalogo.ids_movimientos():
			for del_jugador: bool in [true, false]:
				total += 1
				var usuario: SpriteDino = _pantalla.sprite_jugador if del_jugador else _pantalla.sprite_rival
				var objetivo: SpriteDino = _pantalla.sprite_rival if del_jugador else _pantalla.sprite_jugador
				usuario.mostrar_especie(catalogo.obtener_especie(&"lavasuchus"))
				objetivo.mostrar_especie(catalogo.obtener_especie(&"trice"))
				if not await _termina(id, usuario, objetivo):
					comprobar(false, "%s se queda pegado (%s, tiempo ×%d)" % [id, "jugador" if del_jugador else "rival", escala])
					await _abrir()
	comprobar(total > 100, "Se probaron las animaciones de los ataques (%d)" % total)
	Engine.time_scale = 1.0
	_pantalla.queue_free()


func _abrir() -> void:
	if _pantalla != null:
		_pantalla.queue_free()
	_pantalla = load(ESCENA).instantiate()
	root.add_child(_pantalla)
	await process_frame


func _termina(id: StringName, usuario: SpriteDino, objetivo: SpriteDino) -> bool:
	var fin: Array[bool] = [false]
	var animar: Callable = func() -> void:
		if id == &"emboscada_de_magma":
			await _pantalla._animacion.sumergirse(usuario)
		await _pantalla._animacion.animar(id, usuario, objetivo)
		fin[0] = true
	animar.call()
	var segundos: float = 0.0
	while not fin[0] and segundos < MAX_SEGUNDOS:
		await process_frame
		segundos += root.get_process_delta_time()
	return fin[0]
