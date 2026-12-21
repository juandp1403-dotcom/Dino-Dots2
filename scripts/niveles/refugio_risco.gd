extends NivelLadera
## Refugio del Risco (mundo.md 9, mapa 2; historia.md, escena 4): el pueblo de la tribu del Cielo, en la pared
## de la montaña. Cuevas con cortinas de lana, puentes de cuerda y, arriba, las repisas de los nidos tapadas por
## los huertos de las Terrazas. Rufina y Harry (versión ladera) en sus tiendas de lana. A la derecha se ve por
## primera vez la montaña de la cima helada. La escalera de la pared sube a lo alto del Risco (Terrón y Aira);
## la de la derecha baja hacia el Bosque Hondo (se abre al vencer a Aira).

const PUNTO_JUNTO_RUFINA: StringName = &"JuntoRufina"

const PRESENTACION_RUFINA: String = "Aquí arriba el aire es finito, {mi chino|mi china}. Siéntate, que tus dinos respiren."
const TEXTO_RUFINA_PREGUNTA: String = "¿Qué necesitas, {mijo|mija}?"
const TEXTOS_RUFINA_CURA: Array[String] = [
	"Lana caliente, un caldo de hierbas…",
	"¡Listo! Con el viento de aquí, se recuperan volando.",
]
const TEXTO_RUFINA_ADIOS: String = "Cuidado con el borde, que aquí sopla fuerte."
const PRESENTACION_HARRY: String = "¡Hasta aquí subí la mercancía! A lomos de Brontopress, eso sí."
const TEXTO_HARRY_PREGUNTA: String = "¿Qué te llevas?"
const TEXTO_HARRY_ADIOS: String = "¡Que el viento te empuje cuesta arriba!"
## objetos.md, la tienda de Harry antes del 3.er líder (lo que ya existe en el juego).
const ARTICULOS_HARRY: Array[Dictionary] = [
	{"id": Objetos.POCION, "precio": Balance.PRECIO_POCION},
	{"id": Objetos.RED, "precio": Balance.PRECIO_RED},
	{"id": Objetos.HIERBA, "precio": Balance.PRECIO_HIERBA},
	{"id": Objetos.HOJA_CALMANTE, "precio": Balance.PRECIO_HOJA_CALMANTE},
	{"id": Objetos.UNGUENTO, "precio": Balance.PRECIO_UNGUENTO},
	{"id": Objetos.ANTIDOTO, "precio": Balance.PRECIO_ANTIDOTO},
	{"id": Objetos.AMBAR, "precio": Balance.PRECIO_AMBAR},
]

## Bandera de risco_cima.gd: las Terrazas y las Raíces ya plantan la Semilla juntas y los nidos están libres.
const BANDERA_SEMILLA_JUNTOS: StringName = &"semilla_juntos"
const TEXTO_NINO_NIDOS: String = "Los Pterocatcher no pueden aterrizar. ¡Plantaron coles en su nido!"
const TEXTO_NINO_LIBRES: String = "¡Quitaron las coles! ¡Los Pterocatcher ya vuelven a sus nidos!"
const TEXTOS_TEJEDORA: Array[String] = [
	"Los puentes de cuerda los tejo yo. Aguantan hasta a un Mamuthus… creo.",
	"Aira dice que para volar primero hay que saber caer. Yo prefiero mis cuerdas.",
]

@onready var rufina: Npc = $Entidades/Rufina
@onready var harry: Npc = $Entidades/Harry


const TEXTO_HONDO_CERRADO: String = "Una liana baja por el barranco hacia un bosque muy oscuro. Primero, la tribu del Cielo: Aira espera arriba."
## La liana del borde (dibujada en el mapa): baja al Bosque Hondo y, al volver, se sube por ella.
const PUNTO_LIANA: StringName = &"Este"
const LIANA_X: float = 438.0         # x del jugador agarrado a la liana (píxeles del mapa)
const LIANA_ARRIBA: float = 13.0     # casilla de la repisa
const LIANA_ABAJO: float = 21.0      # ya fuera del mapa, bajo el borde
const SEGUNDOS_POR_TRAMO: float = 0.16   # cada media casilla de liana
const CASILLA_REPISA: Vector2i = Vector2i(25, 13)

var _llega_por_liana: bool = false


func _ready() -> void:
	_llega_por_liana = EstadoJuego.punto_entrada == PUNTO_LIANA
	super()
	if _llega_por_liana:
		_subir_liana.call_deferred()
	rufina.presentacion = PRESENTACION_RUFINA
	rufina.accion = func(_j: Node) -> void:
		await atender_rufina(rufina, TEXTO_RUFINA_PREGUNTA, TEXTOS_RUFINA_CURA, TEXTO_RUFINA_ADIOS, PUNTO_JUNTO_RUFINA)
	harry.presentacion = PRESENTACION_HARRY
	harry.accion = func(_j: Node) -> void:
		await atender_harry(harry, TEXTO_HARRY_PREGUNTA, TEXTO_HARRY_ADIOS, ARTICULOS_HARRY)
	var libres: bool = EstadoJuego.bandera(BANDERA_SEMILLA_JUNTOS)
	($Entidades/Nino as Npc).textos = PackedStringArray([TEXTO_NINO_LIBRES if libres else TEXTO_NINO_NIDOS])
	($Entidades/Tejedora as Npc).textos = PackedStringArray(TEXTOS_TEJEDORA)
	# Al Bosque Hondo se baja después de vencer a Aira (ella misma lo señala al dar la Pluma de viento).
	var hondo: Salida = $Salidas/SalidaEste
	hondo.activa = EstadoJuego.bandera(&"lider_aira_vencida")
	hondo.mensaje_bloqueada = TEXTO_HONDO_CERRADO
	recibir_derrotado(rufina)


# ------------------------------------------------------------------ LA LIANA

## La salida del este es la liana: en vez de cambiar de mapa sin más, el jugador se agarra y baja por ella.
func _al_pisar_salida(salida: Node) -> void:
	if salida.name != &"SalidaEste" or not salida.activa:
		await super(salida)
		return
	jugador.bloqueado = true
	await _bajar_liana()
	EstadoJuego.punto_entrada = salida.punto_destino
	await Transicion.cambiar_escena(salida.destino)


func _bajar_liana() -> void:
	jugador.direccion = Vector2i.RIGHT
	await _deslizar(Vector2(LIANA_X, _y(LIANA_ARRIBA)), 0.18, 1)
	await _trepar(LIANA_ARRIBA, LIANA_ABAJO)


## Al volver del Bosque Hondo se sube por la liana hasta la repisa.
func _subir_liana() -> void:
	jugador.bloqueado = true
	jugador.position = Vector2(LIANA_X, _y(LIANA_ABAJO))
	await _trepar(LIANA_ABAJO, LIANA_ARRIBA)
	jugador.direccion = Vector2i.LEFT
	await _deslizar(Jugador.a_posicion(CASILLA_REPISA), 0.18, 1)
	jugador.colocar(CASILLA_REPISA, Vector2i.LEFT)
	_guardar_posicion()
	jugador.bloqueado = false


## De espaldas, mano tras mano, de media casilla en media casilla.
func _trepar(desde: float, hasta: float) -> void:
	jugador.direccion = Vector2i.UP
	var paso: float = 0.5 * signf(hasta - desde)
	var y: float = desde
	var tramo: int = 0
	while not is_equal_approx(y, hasta):
		y = move_toward(y, hasta, absf(paso))
		tramo += 1
		if tramo % 2 == 0:
			Sonido.efecto(&"paso")
		await _deslizar(Vector2(LIANA_X, _y(y)), SEGUNDOS_POR_TRAMO, 1 + tramo % 2)


func _deslizar(destino: Vector2, segundos: float, cuadro: int) -> void:
	jugador._mostrar_cuadro(cuadro)
	var tween: Tween = create_tween()
	tween.tween_property(jugador, "position", destino, segundos)
	await tween.finished
	jugador._mostrar_cuadro(0)


func _y(casilla_y: float) -> float:
	return casilla_y * Jugador.TAM_CASILLA + Jugador.TAM_CASILLA / 2.0
