class_name Vuelo
extends RefCounted
## VOLAR (GDD 6.3.8, como el Vuelo de Rojo Fuego): con la habilidad (la enseña la tribu de la Arena al vencer a
## Ocre) y un dino Volador que de verdad vuele, desde la pantalla del equipo se abre el Mapa de mamá y se elige
## un lugar ya visitado. Un pterosaurio genérico (el mismo para todos los dinos Voladores) baja, recoge al
## jugador y se lo lleva; en el destino entra desde arriba, lo deja en el punto donde se llega a ese mapa
## (`Inicio`; en el Pantano, junto a Rufina) y se va. No se vuela desde interiores, cuevas ni el agua.
## Hojas: `vuelo_jugador.png` / `vuelo_jugadora.png` (tests/herramientas/vuelo_dd2.py), 4 cuadros de 64×64:
## abajo, arriba, izquierda, derecha, con los pies del jugador en (32, 60).

const BANDERA: StringName = &"habilidad_volar"
## Voladores que no vuelan: las aves del terror corren (el autor) y Fulgopetauro solo planea.
const NO_VUELAN: Array[StringName] = [&"phorusrhacos", &"titanis", &"fulgopetauro"]
## Mapas a cubierto que no son CasaDD2 ni cuevas del glaciar.
const ESCENAS_A_CUBIERTO: PackedStringArray = ["velecium_cueva", "velecium_tienda"]
const HOJAS: Dictionary[String, String] = {
	"hombre": "res://assets/sprites/personajes/vuelo_jugador.png",
	"mujer": "res://assets/sprites/personajes/vuelo_jugadora.png",
}
const LADO: int = 64
## Desde los pies del jugador (que van a 7 px bajo el centro de su casilla) a la esquina del cuadro.
const OFFSET: Vector2 = Vector2(-32, -53)
## Alto del cuadro que es solo el dino (sin el jugador colgado): para bajar a recogerlo y para irse.
const ALTO_DINO: int = 31
const ALTURA: float = 190.0
const TEXTO_SIN_HABILIDAD: String = "Todavía no sabes volar con tus dinos. La tribu de la Arena enseña a hacerlo."
const TEXTO_INTERIOR: Dictionary[String, String] = {
	"hombre": "¿Volar en interiores? No seas loco.",
	"mujer": "¿Volar en interiores? No seas loca.",
}
const TEXTO_AGUA: String = "Desde el agua no se puede volar. Pisa tierra primero."
const TEXTO_FUERA: String = "Aquí no se puede volar."
const TEXTO_DESPEGA: String = "¡%s, a volar!"


static func puede_volar(dino: DinoInstancia) -> bool:
	return (dino.especie.tipo == "Volador" or dino.especie.tipo_secundario == "Volador") and dino.especie.id not in NO_VUELAN


static func dino_volador() -> DinoInstancia:
	for dino: DinoInstancia in EstadoJuego.equipo:
		if puede_volar(dino) and not dino.esta_debilitado():
			return dino
	return null


static func es_interior(nivel: Node) -> bool:
	return _es_de_clase(nivel, &"CasaDD2") or _es_de_clase(nivel, &"PasoGlaciar") \
		or nivel.scene_file_path.get_file().get_basename() in ESCENAS_A_CUBIERTO


## Sin nombrar las clases de nivel: Nivel carga el menú de pausa, que usa Vuelo (evita la dependencia circular).
static func _es_de_clase(nodo: Node, clase: StringName) -> bool:
	var guion: Script = nodo.get_script()
	while guion != null:
		if guion.get_global_name() == clase:
			return true
		guion = guion.get_base_script()
	return false


## Por qué no se puede volar desde aquí ("" si se puede).
static func impedimento(nivel: Node) -> String:
	if not EstadoJuego.bandera(BANDERA):
		return TEXTO_SIN_HABILIDAD
	if not _es_de_clase(nivel, &"NivelDD2"):
		return TEXTO_FUERA
	if es_interior(nivel):
		return TEXTO_INTERIOR.get(EstadoJuego.personaje_visible(), TEXTO_INTERIOR["hombre"])
	if nivel.jugador.montado:
		return TEXTO_AGUA
	return ""


static func hoja() -> Texture2D:
	var ruta: String = HOJAS.get(EstadoJuego.personaje_visible(), HOJAS["hombre"])
	var espejismo: String = ruta.replace(".png", "_espejismo.png")
	if EstadoJuego.traje_espejismo() and ResourceLoader.exists(espejismo):
		ruta = espejismo
	return TexturaHD.cargar(ruta)


## El pterosaurio con el jugador colgado (o sin él, con `solo_dino`), en el cuadro `cuadro`.
static func _sprite(nivel: Node, cuadro: int, solo_dino: bool) -> Sprite2D:
	var ave: Sprite2D = Sprite2D.new()
	ave.name = "Pterosaurio"
	ave.texture = hoja()
	TexturaHD.filtrar(ave)
	ave.centered = false
	ave.offset = OFFSET
	ave.region_enabled = true
	_cuadro(ave, cuadro, solo_dino)
	ave.z_index = 20
	nivel.add_child(ave)
	return ave


static func _cuadro(ave: Sprite2D, cuadro: int, solo_dino: bool) -> void:
	ave.region_rect = Rect2(cuadro * LADO, 0, LADO, ALTO_DINO if solo_dino else LADO)


## Las alas: el dino se estira y se encoge de lado, como si aletease.
static func _aletear(ave: Sprite2D, segundos: float) -> Tween:
	var tween: Tween = ave.create_tween().set_loops(maxi(1, int(segundos / 0.24)))
	tween.tween_property(ave, "scale:y", 0.9, 0.12).set_trans(Tween.TRANS_SINE)
	tween.tween_property(ave, "scale:y", 1.0, 0.12).set_trans(Tween.TRANS_SINE)
	return tween


## Baja a recoger al jugador y se lo lleva hacia arriba; luego, la cinemática del vuelo sobre las regiones que
## cruza (VueloACasa con `viaje`), que deja al jugador en el punto de llegada del lugar.
static func despegar(nivel: Node2D, lugar: StringName) -> void:
	await recoger(nivel)
	var mapa: String = nivel.scene_file_path.get_file().get_basename()
	VueloACasa.viaje = {"origen": MapaMundo.lugar_de_escena(nivel.scene_file_path), "mapa_origen": mapa, "destino": lugar}
	await Transicion.cambiar_escena(VueloACasa.ESCENA)


## El pterosaurio baja, agarra al jugador y sube con él hasta salir de la pantalla (también lo usa la vuelta a casa).
static func recoger(nivel: Node2D) -> void:
	var jugador: Jugador = nivel.jugador
	jugador.bloqueado = true
	jugador.colocar(jugador.casilla, Vector2i.DOWN)
	var dino: DinoInstancia = dino_volador()
	if dino != null:
		await Dialogo.decir(TEXTO_DESPEGA % dino.nombre_mayusculas())
		Sonido.grito(dino.especie.id)
	var pies: Vector2 = jugador.position
	var ave: Sprite2D = _sprite(nivel, 0, true)
	ave.position = pies - Vector2(0, ALTURA)
	Sonido.efecto(&"ataque_aleteo")
	var aleteo: Tween = _aletear(ave, 1.0)
	var bajada: Tween = nivel.create_tween()
	bajada.tween_property(ave, "position", pies, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await bajada.finished
	# Lo agarra: el jugador pasa a colgar de sus patas.
	_cuadro(ave, 0, false)
	jugador.sprite.visible = false
	var sombra: Node2D = jugador.get_node_or_null("Sombra") as Node2D
	if sombra != null:
		sombra.visible = false
	await nivel.get_tree().create_timer(0.25).timeout
	Sonido.efecto(&"ataque_vuelo_veloz")
	var subida: Tween = nivel.create_tween()
	subida.tween_property(ave, "position", pies - Vector2(0, ALTURA * 1.4), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await subida.finished
	aleteo.kill()


## En el mapa de llegada: el dino entra desde arriba con el jugador colgado, lo deja en su sitio y se va.
static func aterrizar(nivel: Node2D) -> void:
	var jugador: Jugador = nivel.jugador
	jugador.bloqueado = true
	jugador.colocar(jugador.casilla, Vector2i.DOWN)
	jugador.sprite.visible = false
	var sombra: Node2D = jugador.get_node_or_null("Sombra") as Node2D
	if sombra != null:
		sombra.visible = false
	var pies: Vector2 = jugador.position
	var ave: Sprite2D = _sprite(nivel, 0, false)
	ave.position = pies - Vector2(0, ALTURA)
	var aleteo: Tween = _aletear(ave, 2.0)
	while Transicion.ocupada:
		await nivel.get_tree().process_frame
	Sonido.efecto(&"ataque_aleteo")
	var bajada: Tween = nivel.create_tween()
	bajada.tween_property(ave, "position", pies, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await bajada.finished
	# Lo suelta: el jugador queda de pie, mirando hacia abajo.
	jugador.sprite.visible = true
	if sombra != null:
		sombra.visible = true
	_cuadro(ave, 1, true)
	await nivel.get_tree().create_timer(0.2).timeout
	Sonido.efecto(&"ataque_vuelo_veloz")
	var ida: Tween = nivel.create_tween()
	ida.tween_property(ave, "position", pies - Vector2(0, ALTURA * 1.3), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	ida.parallel().tween_property(ave, "modulate:a", 0.0, 0.3).set_delay(0.5)
	await ida.finished
	aleteo.kill()
	ave.queue_free()
	jugador.bloqueado = false
