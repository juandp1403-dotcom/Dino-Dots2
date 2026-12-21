extends NivelDD2
## Mapa 1 · Pueblo Velecium, la ladera nevada (mundo.md 8.1; historia.md, escenas 1 y 5).
## El tipo raro espera al jugador a la salida de su cueva. El vecino no deja bajar a la tundra sin un
## dino. La hoguera del pueblo está casi apagada: los Tizones se llevaron la leña.
## Historia.md, capítulo 5, escena 7: tras vencer a Lumbre, la madre llama con señales de humo. Aviva la
## hoguera y la tapa y destapa con una piel mojada. Si el jugador llega con el vuelo de la cinemática (de noche,
## junto a la hoguera), ella quita la piel y habla sola; si llega andando, espera a que le hablen. Cuenta lo de
## Sekita, marca Pueblo Espejismo en el Mapa y vuelve a la cueva (amanece).

const TEXTOS_TIPO_RARO_CHICO: Array[String] = [
	"¡Quiubo, tonto! ¿Hasta ahora sales?",
	"Jajajaja, yo ya tengo 3 dinos. Ponte las pilas.",
	"Ve a buscar al profesor Farmsworth, él te enseñará lo que necesitas.",
]
const TEXTOS_TIPO_RARO_CHICA: Array[String] = [
	"¡Quiubo, tonta! ¿Hasta ahora sales?",
	"Jajajaja, yo ya tengo 3 dinos. Ponte las pilas.",
	"Ve a buscar al profesor Farmsworth, él te enseñará lo que necesitas.",
]
## personajes.md, NPC de la tundra. La vecina cambia de frase cuando el jugador ya tiene su dino
## (historia.md, escena 5: "Velecium sin fuego").
const TEXTO_VECINA_ANTES: String = "La hoguera apenas da calor. Ve a ver al profesor, {pelaíto|pelaíta}, que te espera."
const TEXTO_VECINA: String = "Se llevaron la leña otra vez. Esta noche toca frío."
const TEXTO_NINO: String = "¡Cuando sea grande voy a tener cien dinos!"
const TEXTO_VECINO_BLOQUEA: String = "¡No bajes sin un dino, la tundra es peligrosa!"
const TEXTO_VECINO_DESPUES: String = "Ya tienes dino. Abajo está el Deshielo: cuidado con el pasto alto."
const TEXTO_SALIDA_BLOQUEADA: String = "El vecino no te deja pasar: \"¡No bajes sin un dino, la tundra es peligrosa!\""
## La tienda del profesor tiene la puerta en (20-21,12); el tipo raro se va por el camino del sur.
const RUTA_TIPO_RARO: Array[Vector2i] = [Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN,
		Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN, Vector2i.DOWN]
const CASILLA_HOGUERA: Vector2 = Vector2(15, 11)
const CASILLA_VECINO_APARTADO: Vector2i = Vector2i(16, 18)

## Postgame (historia.md, capítulo 6, escena 5): el tipo raro vuelve, frente a la cueva, donde se conocieron.
const TEXTOS_TIPO_RARO_POSTGAME: Array[String] = [
	"¡Ey! Me faltan cinco. ¡Solo cinco! Elasmosdraco y los legendarios. Con esos, mi Dinorecorder estará completa.",
	"Y después… pues no sé. ¿Qué se hace después?",
	"Bueno, me vuelvo con el profesor. Si quieres que tus dinos aprendan algo, ya sabes dónde encontrarme.",
]
## Delante de la puerta de la tienda del profesor, adonde se va después.
const CASILLA_FRENTE_TIENDA: Vector2i = Vector2i(20, 12)
## Lo que se le ve correr al llegar (fuera de la pantalla ya venía corriendo).
const PASOS_LLEGADA: int = 10
## Postgame (el autor): si el jugador vuelve con un legendario que el rival no ha visto, el rival llega y lo reta.
const RUTA_NPC: String = "res://scenes/entidades/npc.tscn"
const TEXTOS_RIVAL_LEGENDARIO: Array[String] = [
	"¡Ey, ey, ey! ¡Espera!",
	"¿Eso que llevas ahí es un… LEGENDARIO? ¿¡%s!?",
	"¡Lo sabía! ¡Existen de verdad!",
	"Tengo que verlo en acción. ¡Combate! Todos a nivel 30, como en el pueblo.",
]
const TEXTO_RIVAL_LEGENDARIO_PIERDE: String = "¡Qué loco! Es todavía más impresionante de lo que contaba la leyenda."
const TEXTO_RIVAL_LEGENDARIO_GANA: String = "¡Ja! Ni con un legendario. …Pero qué bonito es, ¿eh?"
const TEXTOS_RIVAL_LEGENDARIO_ADIOS: Array[String] = [
	"Bueeeeeno. Me vuelvo a Pueblo Espejismo.",
	"¡Si atrapas otro, tráemelo allá! Quiero verlos todos.",
]
const BANDERA_HUMO: StringName = &"senales_de_humo_vistas"
const BANDERA_VUELTA: StringName = &"vuelta_a_casa"
## Donde baja la cinemática del vuelo a casa (VueloACasa.PUNTO_LLEGADA).
const PUNTO_HOGUERA: StringName = &"Hoguera"
const NOCHE: Color = Color(0.42, 0.45, 0.7)
const ATARDECER: Color = Color(1.0, 0.8, 0.7)
## Historia.md, capítulo 6, escenas 4a y 4b: al volver del final, mamá espera junto a la hoguera.
const TEXTOS_MADRE_VUELTA: Array[String] = ["Volviste. Y con más dinos de los que caben en la cueva.",
		"Cuéntamelo todo. Despacio. Tenemos toda la noche."]
const TEXTOS_MADRE_LLEVAME: Array[String] = ["…¿Ya no está? ¿Lo venciste de verdad?",
		"Entonces llévame allí. Quiero ver con mis ojos dónde acabó todo."]
## El fuego en el dibujo (casillas 13-16 × 10-11), en píxeles del mapa; la piel levantada, junto a la madre, y
## después tirada sobre la leña de al lado.
const FUEGO: Vector2 = Vector2(240, 172)
const PIEL_ARRIBA: Vector2 = Vector2(262, 160)
const PIEL_EN_EL_SUELO: Vector2 = Vector2(264, 151)
const TEXTOS_MADRE_INICIO: Dictionary[String, Array] = {
	"hombre": ["Vaya, ya tienes los premios de cada líder.", "¡Me impresionas, hijo!", "¡Estoy orgullosa de ti!",
			"Bien, te contaré algo…"],
	"mujer": ["Vaya, ya tienes los premios de cada líder.", "¡Me impresionas, hija!", "¡Estoy orgullosa de ti!",
			"Bien, te contaré algo…"],
}
const TEXTOS_MADRE_SEKITA: Array[String] = [
	"Hace miles de años vivió un hombre al que llamaban el profesor Sekita. Estudiaba a los dinos… pero no los quería. Los quería para él.",
	"Primero quiso un dino. Luego todos. Luego las bestias. Y cuanto más tenía, más le faltaba.",
	"En la cima de un volcán le quitó su bestia a un muchacho, y con ella rompió el mundo. Lo que él guardaba para sí lo pagaron todos: la lava, la ceniza, el invierno.",
	"Hasta que Arctodus se levantó, solo. No quería su poder ni su trono. Solo quería que los suyos vivieran libres.",
	"Ese día se acabó su reinado. Pero Sekita no supo soltar ni eso: escondió parte de su energía en unos cristales.",
	"Mientras esa energía duerma, nunca se irá. Por eso los premios de las tribus llevan una piedra de esos cristales. Cada tribu guarda una.",
	"Si se juntan todos y se llevan a Pueblo Espejismo, la energía despierta… y se le puede vencer de una vez.",
	"Mi madre me lo contó junto a esta misma hoguera. Creí que nunca tendría que contártelo a ti.",
]
const TEXTO_SACA_MAPA: String = "(Mamá saca tu MAPA y marca un punto entre los volcanes.)"
const TEXTO_AQUI: String = "Aquí. Ve con cuidado."
const TEXTO_MARCADO: String = "¡PUEBLO ESPEJISMO quedó marcado en tu MAPA!"
const TEXTO_MADRE_FINAL: Dictionary[String, String] = {
	"hombre": "Ve, hijo, y libera por fin a este mundo…",
	"mujer": "Ve, hija, y libera por fin a este mundo…",
}

@onready var tipo_raro: Npc = $Entidades/TipoRaro
@onready var vecina: Npc = $Entidades/VecinaTejedora
@onready var nino: Npc = $Entidades/NinoConMocos
@onready var vecino: Npc = $Entidades/VecinoSalida
@onready var madre: Npc = $Entidades/Madre

var _piel: Sprite2D
var _tapando: Tween
var _humo: Node2D


func _ready() -> void:
	var con_cinematica: bool = EstadoJuego.llega_volando and EstadoJuego.punto_entrada == PUNTO_HOGUERA
	super()
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.TUNDRA, Rect2(Vector2.ZERO, Vector2(480, 320)))
	# La hoguera casi apagada: una luz pequeña y débil. Cuando mamá llama con humo, la aviva.
	var final: bool = con_cinematica and PantallaFinal.pendiente != &""
	var llama: bool = madre_llama()
	atmosfera.agregar_luz_fuego(CASILLA_HOGUERA * Jugador.TAM_CASILLA, 30.0 if llama else 14.0)
	if final:
		var tarde: CanvasModulate = CanvasModulate.new()
		tarde.color = ATARDECER
		add_child(tarde)
		_madre_final()
	elif llama:
		_hacer_humo()
		madre.accion = func(_j: Node) -> void: await _escena_madre(false)
		if con_cinematica:
			var noche: CanvasModulate = CanvasModulate.new()
			noche.name = "Noche"
			noche.color = NOCHE
			add_child(noche)
			_madre_al_aterrizar()
	else:
		_quitar(madre)
	nino.textos = PackedStringArray([TEXTO_NINO])
	vecina.accion = _hablar_vecina
	vecino.accion = _hablar_vecino
	tipo_raro.accion = func(_j: Node) -> void: await tipo_raro.decir(_textos_tipo_raro().slice(1))
	_actualizar()
	if not EstadoJuego.bandera(EstadoJuego.BANDERA_TIPO_RARO_VELECIUM):
		_escena_tipo_raro()
	elif EstadoJuego.traje_espejismo() and not EstadoJuego.bandera(EstadoJuego.BANDERA_TIPO_RARO_POSTGAME) \
			and not final:
		_aviso_tipo_raro_postgame()
	else:
		_quitar(tipo_raro)
	if EstadoJuego.traje_espejismo() and EstadoJuego.bandera(EstadoJuego.BANDERA_TIPO_RARO_POSTGAME) and not final \
			and not Legendario.alguno_visto_por_el_rival() and not Legendario.sin_ver_por_el_rival(true).is_empty():
		rival_quiere_ver()


func _actualizar() -> void:
	var con_dino: bool = EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO)
	for nombre: String in ["SalidaSur", "SalidaSur2"]:
		var salida: Salida = $Salidas.get_node(nombre) as Salida
		salida.activa = con_dino
		salida.mensaje_bloqueada = TEXTO_SALIDA_BLOQUEADA
	if con_dino:
		vecino.colocar(CASILLA_VECINO_APARTADO, Vector2i.LEFT)


## Escena 1: el jugador sale de su cueva y el tipo raro se burla de él.
func _escena_tipo_raro() -> void:
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await tipo_raro.mostrar_emote(&"!", 0.7)
	await tipo_raro.decir(_textos_tipo_raro())
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_TIPO_RARO_VELECIUM)
	await tipo_raro.seguir_ruta(RUTA_TIPO_RARO, true)
	_quitar(tipo_raro)
	jugador.bloqueado = false


## Al empezar el postgame el tipo raro sale a contar lo que le falta y se va a la tienda del profesor.
func _aviso_tipo_raro_postgame() -> void:
	while Transicion.ocupada:
		await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	# Si se llega volando, espera a que el dino deje al jugador en el suelo.
	while jugador.bloqueado or Dialogo.activo:
		await get_tree().process_frame
	jugador.bloqueado = true
	await _tipo_raro_llega()
	await tipo_raro.mostrar_emote(&"!", 0.7)
	await tipo_raro.decir(TEXTOS_TIPO_RARO_POSTGAME)
	EstadoJuego.poner_bandera(EstadoJuego.BANDERA_TIPO_RARO_POSTGAME)
	jugador.bloqueado = false
	await tipo_raro.seguir_ruta(ruta_a_pie(tipo_raro.casilla, CASILLA_FRENTE_TIENDA), true)
	_quitar(tipo_raro)


## Se puede volver al pueblo por cualquier lado (volando, por el sur…): el tipo raro llega corriendo hasta el jugador
## y se queda a su lado (mejor a la izquierda, a la derecha o arriba que abajo, junto a la caja de texto).
func _tipo_raro_llega() -> void:
	var mejor: Array[Vector2i] = []
	var lados: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	if tipo_raro.casilla - jugador.casilla in lados:
		lados.clear()
	for lado: Vector2i in lados:
		var ruta: Array[Vector2i] = ruta_a_pie(tipo_raro.casilla, jugador.casilla + lado)
		if not ruta.is_empty():
			mejor = ruta
			break
	if mejor.size() > PASOS_LLEGADA:
		# De lejos solo se ve el final de la carrera.
		for paso: Vector2i in mejor.slice(0, mejor.size() - PASOS_LLEGADA):
			tipo_raro.colocar(tipo_raro.casilla + paso, paso)
		mejor = mejor.slice(mejor.size() - PASOS_LLEGADA)
	await tipo_raro.seguir_ruta(mejor, true)
	var hacia: Vector2i = jugador.casilla - tipo_raro.casilla
	tipo_raro.mirar(hacia)
	jugador.colocar(jugador.casilla, -hacia)


## El rival llega corriendo a ver el legendario del jugador y lo reta (una vez por legendario).
func rival_quiere_ver() -> void:
	while Transicion.ocupada:
		await get_tree().process_frame
	await get_tree().create_timer(0.6).timeout
	while jugador.bloqueado or Dialogo.activo:
		await get_tree().process_frame
	jugador.bloqueado = true
	var ids: Array[StringName] = Legendario.sin_ver_por_el_rival(true)
	var rival: Npc = _crear_rival()
	rival.modulate.a = 0.0
	rival.create_tween().tween_property(rival, "modulate:a", 1.0, 0.3)
	await rival.mostrar_emote(&"!", 0.7)
	jugador.colocar(jugador.casilla, _hacia(jugador.casilla, rival.casilla))
	var textos: Array[String] = TEXTOS_RIVAL_LEGENDARIO.duplicate()
	textos[1] = textos[1] % Catalogo.obtener_especie(ids[0]).nombre.to_upper()
	await rival.decir(textos)
	var resultado: int = await _combate_rival_legendario(rival)
	for id: StringName in ids:
		EstadoJuego.poner_bandera(Legendario.bandera_rival_vio(id))
	if resultado != MotorCombate.Resultado.VICTORIA:
		EstadoJuego.curar_equipo()
	await rival.decir(TEXTOS_RIVAL_LEGENDARIO_ADIOS)
	var se_va: Tween = rival.create_tween()
	se_va.tween_property(rival, "modulate:a", 0.0, 0.5)
	await se_va.finished
	rival.queue_free()
	jugador.bloqueado = false


## El rival, puesto a dos casillas del jugador (o a una) donde haya sitio, mirándolo.
func _crear_rival() -> Npc:
	var rival: Npc = (load(RUTA_NPC) as PackedScene).instantiate()
	rival.name = "Rival"
	var hoja: String = "rival_chica" if EstadoJuego.personaje == EstadoJuego.PERSONAJE_HOMBRE else "rival_chico"
	rival.textura = load("res://assets/sprites/personajes/%s.png" % hoja)
	rival.nombre = EstadoJuego.nombre_contraparte()
	$Entidades.add_child(rival)
	rival.sprite.texture = rival.textura
	var sitio: Vector2i = jugador.casilla + Vector2i.DOWN
	for paso: Vector2i in [Vector2i(0, 2), Vector2i(0, -2), Vector2i(2, 0), Vector2i(-2, 0), Vector2i.DOWN, Vector2i.UP,
			Vector2i.LEFT, Vector2i.RIGHT]:
		if jugador.casilla_libre(jugador.casilla + paso):
			sitio = jugador.casilla + paso
			break
	rival.colocar(sitio, _hacia(sitio, jugador.casilla))
	return rival


func _combate_rival_legendario(rival: Npc) -> int:
	# El mismo equipo de la revancha de Pueblo Espejismo: todo evolucionado y a nivel 30.
	var pueblo: GDScript = load("res://scripts/niveles/pueblo_espejismo.gd")
	var equipo: Array = pueblo.equipo_rival()
	var rivales: Array[DinoInstancia] = []
	for par: Array in equipo:
		rivales.append(EstadoJuego.crear_dino(pueblo.evolucion_a(par[0], Balance.NIVEL_MAXIMO), Balance.NIVEL_MAXIMO))
	var opciones: Dictionary = {
		"modo_ia": IaRival.MODO_ENTRENADOR,
		"nombre_entrenador": rival.nombre,
		"quien": rival.nombre,
		"escenario": _escenario_combate(),
		"monedas_derrota": 0,
		"premios_victoria": [TEXTO_RIVAL_LEGENDARIO_PIERDE,
			{"monedas": Balance.monedas_por_equipo(equipo.map(func(_par: Array) -> int: return Balance.NIVEL_MAXIMO))}],
		"textos_derrota": [TEXTO_RIVAL_LEGENDARIO_GANA],
	}
	var retrato: Texture2D = retrato_de(rival)
	if retrato != null:
		opciones["retrato_entrenador"] = retrato
	var resultado: int = await _combatir(rivales, opciones)
	resultados_entrenadores.append(resultado)
	return resultado


## La dirección (de las cuatro) que más acerca `desde` a `hasta`.
static func _hacia(desde: Vector2i, hasta: Vector2i) -> Vector2i:
	var d: Vector2i = hasta - desde
	if absi(d.x) >= absi(d.y):
		return Vector2i(signi(d.x), 0)
	return Vector2i(0, signi(d.y))


func _textos_tipo_raro() -> Array[String]:
	return TEXTOS_TIPO_RARO_CHICO if EstadoJuego.personaje_visible() == EstadoJuego.PERSONAJE_HOMBRE else TEXTOS_TIPO_RARO_CHICA


func _hablar_vecina(_jugador: Node) -> void:
	await vecina.decir(TEXTO_VECINA if EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO) else TEXTO_VECINA_ANTES)


func _hablar_vecino(_jugador: Node) -> void:
	await vecino.decir(TEXTO_VECINO_DESPUES if EstadoJuego.bandera(EstadoJuego.BANDERA_TUTORIAL_HECHO) else TEXTO_VECINO_BLOQUEA)


## Saca al NPC del mapa (sin colisión ni dibujo).
func _quitar(npc: Npc) -> void:
	npc.visible = false
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	npc.colocar(Vector2i(-4, -4), Vector2i.DOWN)


# ------------------------------------------------------------------ LA VUELTA A CASA

## Mamá llama con humo: se vieron las señales desde Ciudad Ceniza y aún no se ha vuelto a casa.
static func madre_llama() -> bool:
	return EstadoJuego.bandera(BANDERA_HUMO) and not EstadoJuego.bandera(BANDERA_VUELTA)


## La hoguera viva (brasas) y la piel mojada: mamá la levanta tres veces (tres bocanadas) y la vuelve a poner.
func _hacer_humo() -> void:
	_humo = Node2D.new()
	_humo.name = "Humo"
	_humo.z_index = 6
	add_child(_humo)
	var brasas: CPUParticles2D = CPUParticles2D.new()
	brasas.texture = EscenaViva.textura_punto()
	brasas.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	brasas.position = FUEGO + Vector2(0, 4)
	brasas.amount = 14
	brasas.lifetime = 1.2
	brasas.preprocess = 1.2
	brasas.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	brasas.emission_rect_extents = Vector2(8, 2)
	brasas.direction = Vector2.UP
	brasas.spread = 24.0
	brasas.gravity = Vector2(2, -6)
	brasas.initial_velocity_min = 12.0
	brasas.initial_velocity_max = 26.0
	brasas.scale_amount_min = 0.2
	brasas.scale_amount_max = 0.34
	var degradado: Gradient = Gradient.new()
	degradado.set_color(0, Color(1.8, 1.2, 0.5))
	degradado.set_color(1, Color(0.9, 0.25, 0.1, 0.0))
	brasas.color_ramp = degradado
	var aditivo: CanvasItemMaterial = CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	brasas.material = aditivo
	_humo.add_child(brasas)
	_piel = Sprite2D.new()
	_piel.name = "PielMojada"
	_piel.texture = load("res://assets/sprites/mapas/objetos/piel_mojada.png")
	_piel.position = FUEGO
	_piel.scale = Vector2(1.3, 1.3)
	_piel.z_index = 5
	add_child(_piel)
	_tapando = create_tween().set_loops()
	for i: int in 3:
		_tapando.tween_property(_piel, "position", PIEL_ARRIBA, 0.18).set_trans(Tween.TRANS_SINE)
		_tapando.tween_callback(_bocanada)
		_tapando.tween_interval(0.35)
		_tapando.tween_property(_piel, "position", FUEGO, 0.18).set_trans(Tween.TRANS_SINE)
		_tapando.tween_interval(0.3)
	_tapando.tween_interval(1.6)


func _bocanada() -> void:
	var nube: Sprite2D = Sprite2D.new()
	nube.texture = EscenaViva.textura_humo()
	nube.position = FUEGO + Vector2(randf_range(-2, 2), -6)
	nube.scale = Vector2.ONE * 14.0
	nube.modulate = Color(0.92, 0.92, 0.95, 0.0)
	_humo.add_child(nube)
	var sube: Tween = nube.create_tween().set_parallel()
	sube.tween_property(nube, "position:y", nube.position.y - 48.0, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	sube.tween_property(nube, "position:x", nube.position.x + 10.0, 2.4)
	sube.tween_property(nube, "scale", nube.scale * 2.0, 2.4)
	sube.tween_property(nube, "modulate:a", 0.9, 0.3)
	sube.chain().tween_property(nube, "modulate:a", 0.0, 0.7)
	sube.chain().tween_callback(nube.queue_free)


## Tras el combate con Sekita, el vuelo baja aquí; mamá sale a recibirlo y luego, la pantalla final.
func _madre_final() -> void:
	await aterrizado
	jugador.bloqueado = true
	await get_tree().create_timer(0.3).timeout
	await madre.caminar(Vector2i.DOWN)
	madre.mirar(Vector2i.DOWN)
	jugador.colocar(jugador.casilla, Vector2i.UP)
	await madre.mostrar_emote(&"corazon", 0.8)
	await madre.decir(TEXTOS_MADRE_VUELTA)
	if PantallaFinal.pendiente == PantallaFinal.GANAR:
		await madre.decir(TEXTOS_MADRE_LLEVAME)
	await Transicion.cambiar_escena(PantallaFinal.ESCENA)


## Con la cinemática, la escena empieza sola cuando el dino deja al jugador junto a la hoguera.
func _madre_al_aterrizar() -> void:
	await aterrizado
	await _escena_madre(true)


## Historia.md, escena 7: mamá quita la piel, cuenta lo de Sekita y marca Pueblo Espejismo en el Mapa. Luego
## vuelve a la cueva (si era de noche, amanece).
func _escena_madre(sola: bool) -> void:
	jugador.bloqueado = true
	_tapando.kill()
	var quita: Tween = create_tween()
	quita.tween_property(_piel, "position", PIEL_ARRIBA, 0.18)
	quita.tween_property(_piel, "position", PIEL_EN_EL_SUELO, 0.35).set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_IN)
	quita.parallel().tween_property(_piel, "rotation", 0.3, 0.35)
	await quita.finished
	# Sobre la leña, por debajo de la gente.
	_piel.z_index = 0
	move_child(_piel, $Entidades.get_index())
	if sola:
		await get_tree().create_timer(0.3).timeout
		await madre.caminar(Vector2i.DOWN)
		madre.mirar(Vector2i.DOWN)
		jugador.colocar(jugador.casilla, Vector2i.UP)
	var personaje: String = "mujer" if EstadoJuego.personaje_visible() == "mujer" else "hombre"
	await madre.mostrar_emote(&"corazon", 0.8)
	await madre.decir(TEXTOS_MADRE_INICIO[personaje])
	await madre.decir(TEXTOS_MADRE_SEKITA)
	await Dialogo.decir(TEXTO_SACA_MAPA)
	await madre.decir(TEXTO_AQUI)
	EstadoJuego.poner_bandera(MapaMundo.BANDERA_ESPEJISMO)
	Sonido.efecto(&"objeto")
	await Dialogo.decir(TEXTO_MARCADO)
	await madre.decir(TEXTO_MADRE_FINAL[personaje])
	EstadoJuego.poner_bandera(BANDERA_VUELTA)
	await Transicion.a_negro()
	for nombre: String in ["Noche", "Humo", "PielMojada"]:
		var nodo: Node = get_node_or_null(nombre)
		if nodo != null:
			remove_child(nodo)
			nodo.queue_free()
	_quitar(madre)
	await Transicion.desde_negro()
	jugador.bloqueado = false
