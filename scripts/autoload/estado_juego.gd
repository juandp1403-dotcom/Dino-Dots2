extends Node
## Autoload `EstadoJuego`: el estado de la partida y su guardado en user://save.json (GDD 12.1).

signal monedas_cambiadas(monedas: int)
signal mochila_cambiada()

const RUTA_GUARDADO_POR_DEFECTO: String = "user://save.json"
## Versión 3 (Dino-dots 2, GDD 12.2): cada dino guarda su nivel y su experiencia.
## Versión 4 (Hito 6): el corral de Rufina, la Dinorecorder (vistos y capturados) y los motes.
const VERSION_GUARDADO: int = 4
## Guardados anteriores que todavía se pueden leer (sus dinos quedan a nivel 5).
const VERSIONES_COMPATIBLES: Array[int] = [1, 3, 4]
## En el navegador, la partida también se guarda en la base de datos (despliegue/servidor.mjs).
const RUTA_SERVIDOR: String = "/api/partida"
const ESPERA_SERVIDOR: float = 10.0
## Columna `escenario` de la base de datos: el nivel y con quién se encuentra el jugador.
const ESCENARIOS: Dictionary[String, String] = {
	"nivel_0_prado": "0 Prado",
	"nivel_1_guanaco": "1 Steller",
	"nivel_2_tesos": "2 Jefe Rosendo",
	"nivel_3_ladera": "3 Kelvin",
	"nivel_4_cueva": "4 Albeiro",
	"nivel_5_cima": "5 Profesor Sekita",
	"final": "6 Final",
	"postgame": "7 Postgame",
	"nivel_5_postgame": "7 Arctodus",
	# Dino-dots 2: "zona · lugar"; en Continuar se muestra el lugar.
	"velecium_cueva": "Tundra · Velecium",
	"velecium_tienda": "Tundra · Velecium",
	"velecium": "Tundra · Velecium",
	"deshielo": "Tundra · Deshielo",
	"barranco": "Tundra · Barranco Humeante",
	"colmillo_blanco": "Tundra · Colmillo Blanco",
	"glaciar_1": "Tundra · Paso del Glaciar",
	"glaciar_2": "Tundra · Paso del Glaciar",
	"glaciar_3": "Tundra · Paso del Glaciar",
	"raiz_afueras": "Bosque · Afueras de Aldea Raíz",
	"aldea_raiz": "Bosque · Aldea Raíz",
	"gran_arbol_copa": "Bosque · El Gran Árbol",
	"risco_sendero": "Ladera · Sendero del Risco",
	"bosque_hondo_1": "Bosque Hondo · La entrada",
	"bosque_hondo_2": "Bosque Hondo · La niebla",
	"refugio_risco": "Ladera · Refugio del Risco",
	"risco_cima": "Ladera · Lo alto del Risco",
	"aldea_carpa_rufina": "Bosque · Carpa de Rufina",
	"aldea_carpa_harry": "Bosque · Carpa de Harry",
	"refugio_carpa_rufina": "Ladera · Carpa de Rufina",
	"refugio_carpa_harry": "Ladera · Carpa de Harry",
	"refugio_cueva_1": "Ladera · Cueva del refugio",
	"refugio_cueva_2": "Ladera · Cueva de la plumera",
	"refugio_cueva_3": "Ladera · Cueva del refugio",
}

const ULTIMO_NIVEL: int = 5

const PERSONAJE_HOMBRE: String = "hombre"
const PERSONAJE_MUJER: String = "mujer"
const NOMBRE_POR_DEFECTO: Dictionary[String, String] = {PERSONAJE_HOMBRE: "Finn", PERSONAJE_MUJER: "Luz"}
const LARGO_MAX_NOMBRE: int = 8

## Banderas de progreso (GDD 12.1).
const BANDERA_BOLSA_ABIERTA: StringName = &"bolsa_abierta"
const BANDERA_TUTORIAL_HECHO: StringName = &"tutorial_hecho"
const BANDERA_STELLER_VENCIDO: StringName = &"steller_vencido"
const BANDERA_REGALO_NIVEL_2: StringName = &"regalo_nivel_2"
const BANDERA_SUBORDINADO_VENCIDO: StringName = &"subordinado_vencido"
const BANDERA_ROSENDO_VENCIDO: StringName = &"rosendo_vencido"
const BANDERA_REGALO_NIVEL_3: StringName = &"regalo_nivel_3"
const BANDERA_AMIGOS_VENCIDOS: StringName = &"amigos_vencidos"
const BANDERA_KELVIN_VENCIDO: StringName = &"kelvin_vencido"
const BANDERA_ALBEIRO_CUEVA: StringName = &"albeiro_cueva"
const BANDERA_FINAL_BUENO: StringName = &"final_bueno"
const BANDERA_FINAL_MALO: StringName = &"final_malo"
## Postgame (GDD 15.1): empieza al terminar la historia, distinto según el final.
const BANDERA_REGALO_POSTGAME: StringName = &"regalo_postgame"
const BANDERA_ALBEIRO_POSTGAME: StringName = &"albeiro_postgame"
const BANDERA_ARCTODUS: StringName = &"arctodus"
const BANDERA_POSTGAME_GANADO: StringName = &"postgame_ganado"
const BANDERA_REVANCHA_PERDIDA: StringName = &"revancha_perdida"
# Dino-dots 2 · Capítulo 1 (historia.md).
const BANDERA_TIPO_RARO_VELECIUM: StringName = &"tipo_raro_velecium"
const BANDERA_MAPA_DE_MADRE: StringName = &"mapa_de_madre"
const BANDERA_REDES_TIPO_RARO: StringName = &"redes_tipo_raro"
const BANDERA_RUFINA_CONOCIDA: StringName = &"rufina_conocida"
const BANDERA_HARRY_CONOCIDO: StringName = &"harry_conocido"
## Dónde se cura el equipo tras perder si aún no curó en ningún sitio: junto a la madre (personajes.md).
const CURACION_INICIAL: Array = ["res://scenes/niveles/velecium_cueva.tscn", "JuntoMadre"]
## Donde empieza Dino-dots 2 (la cueva de la madre, en Velecium).
const ESCENA_INICIO: String = "res://scenes/niveles/velecium_cueva.tscn"
## Escenas de Dino-dots 1 que siguen en el proyecto solo como referencia (y para sus pruebas): el
## juego nunca entra en ellas. Una partida guardada en una de ellas sigue donde se curó por última vez.
const ESCENAS_DD1: PackedStringArray = [
	"nivel_0_prado", "nivel_1_guanaco", "nivel_2_tesos", "nivel_3_ladera", "nivel_4_cueva",
	"nivel_5_cima", "nivel_5_postgame", "final", "postgame",
]
## En el orden de la historia.
const LIDERES: Dictionary[StringName, String] = {
	BANDERA_STELLER_VENCIDO: "Steller",
	BANDERA_ROSENDO_VENCIDO: "El Jefe Rosendo",
	BANDERA_KELVIN_VENCIDO: "Kelvin",
	BANDERA_FINAL_BUENO: "Profesor Sekita",
}
const ESCENA_POSTGAME: String = "res://scenes/cinematicas/postgame.tscn"
const ESCENA_CIMA_POSTGAME: String = "res://scenes/niveles/nivel_5_postgame.tscn"

## La contraparte (el rival): el personaje que el jugador no eligió, con su nombre de siempre (Finn o Luz).
const NOMBRES_CONTRAPARTE: Dictionary[String, String] = {PERSONAJE_HOMBRE: NOMBRE_POR_DEFECTO[PERSONAJE_MUJER], PERSONAJE_MUJER: NOMBRE_POR_DEFECTO[PERSONAJE_HOMBRE]}
## El rival se queda con el inicial débil contra el del jugador (historia.md, escena 3).
const INICIAL_RIVAL: Dictionary[StringName, StringName] = {&"t_rey": &"trice", &"mozza": &"t_rey", &"trice": &"mozza"}
const INICIALES_DD2: Array[StringName] = [&"t_rey", &"mozza", &"trice"]
const ESPECIE_ARCTODUS: StringName = &"arctodus"
const BESTIAS: Array[StringName] = [&"saberbeast", &"mamuthus"]
## Los más fuertes de Fuego, Planta y Agua según la historia.
const MAS_FUERTES: Array[StringName] = [&"dracobeast", &"brontopress", &"spirokraken"]

## Candidatos al equipo de Steller (GDD 7.2): 1 de tipo Planta (decisión del autor, 15.1).
const CANDIDATOS_STELLER: Array[StringName] = [&"trice", &"parasiphon", &"brontopress", &"estegostrius"]
const TAMANO_EQUIPO_STELLER: int = 1
## Rosendo: 2 de tipo Agua, sin repetir. Su subordinado: 1 de estos tipos (GDD 7.4).
const TAMANO_EQUIPO_ROSENDO: int = 2
const ESPECIE_KELVIN: StringName = &"dracobeast"
const TIPOS_SUBORDINADO: Array[String] = [Movimiento.TIPO_FUEGO, Movimiento.TIPO_AGUA, Movimiento.TIPO_PLANTA]
## Cuántos dinos puede repetir cada líder respecto a la partida anterior (Dracobeast es fijo en Kelvin).
const MAX_REPETIDOS: Dictionary[String, int] = {"equipo_steller": 0, "equipo_rosendo": 1, "equipo_kelvin": 1, "equipo_sekita": 1}
const MAX_SORTEOS: int = 100

## Dos partidas guardadas, una por ranura (el autor, 2026-12-12). La 1 es el save.json de siempre.
const RUTAS_RANURAS: PackedStringArray = [RUTA_GUARDADO_POR_DEFECTO, "user://save_2.json"]

## Donde se guarda y se carga ahora (la de la ranura en uso). Se puede cambiar en las pruebas para no tocar la
## partida real.
var ruta_guardado: String = RUTA_GUARDADO_POR_DEFECTO
## Los archivos de cada ranura (las pruebas los cambian) y la ranura en uso.
var rutas_ranuras: PackedStringArray = RUTAS_RANURAS
var ranura: int = 0

## Distinto en cada partida nueva: dos jugadores con el mismo nombre nunca se mezclan.
var id_partida: String = ""
var personaje: String = PERSONAJE_HOMBRE
var nombre_jugador: String = ""
var monedas: int = 0
var mochila: Dictionary[StringName, int] = {}
var equipo: Array[DinoInstancia] = []
## Corral de Rufina (objetos.md, Redes): los dinos que no caben en el equipo. Siempre mide
## Balance.ESPACIOS_CORRAL: el espacio `i` es el `i % 15` del corral `i / 15`; null = vacío.
var corral: Array[DinoInstancia] = corral_vacio()
## Dinorecorder (GDD 6.3.3): especies vistas (boceto) y capturadas (todos los datos), en el orden
## en que se anotaron.
var dinos_vistos: Array[StringName] = []
var dinos_capturados: Array[StringName] = []
## Última curación [escena, punto]: al perder, el jugador vuelve allí con el equipo curado (GDD 6.3.2).
var lugar_curacion: Array = CURACION_INICIAL.duplicate()
## El jugador acaba de llegar derrotado al lugar de curación (no se guarda): quien cura lo dice.
var vuelve_derrotado: bool = false
## {id_especie (String): {stat: valor}}, generado al empezar la partida.
var stats_especies: Dictionary = {}
var equipo_steller: Array[StringName] = []
var equipo_rosendo: Array[StringName] = []
var equipo_kelvin: Array[StringName] = []
## Los 3 primeros dinos de Sekita; el cuarto es la bestia que no eligió el jugador.
var equipo_sekita: Array[StringName] = []
## Cartas que ya ofreció la contraparte en esta partida: {bandera del regalo: [ids]}.
var regalos_ofrecidos: Dictionary = {}
## Lo mismo, en la partida anterior (para que la nueva sea distinta).
var regalos_anteriores: Dictionary = {}
var banderas: Dictionary[StringName, bool] = {}
var escena_actual: String = ""
var posicion_jugador: Vector2i = Vector2i.ZERO
var direccion_jugador: Vector2i = Vector2i.DOWN
## El último al que venció el jugador (se lee al continuar la partida).
var ultimo_rival: String = ""
var partida_iniciada: bool = false
## Marcador (Marker2D en Puntos) donde aparece el jugador al entrar a un nivel por una salida.
## No se guarda: vacío = usar la posición guardada (o el punto Inicio).
var punto_entrada: StringName = &""


## Empieza una partida nueva: genera las stats de todas las especies y los equipos de los líderes.
func nueva_partida(p_personaje: String, p_nombre: String, rng: RandomNumberGenerator = null) -> void:
	if rng == null:
		rng = _rng_nuevo()
	# La última que se jugó, aunque no se guardara.
	var anterior: Dictionary = a_diccionario() if partida_iniciada else _leer_guardado()
	reiniciar()
	id_partida = _id_nuevo()
	personaje = p_personaje
	nombre_jugador = limpiar_nombre(p_nombre, p_personaje)
	monedas = Balance.MONEDAS_INICIALES
	mochila = {Objetos.POCION: Balance.POCIONES_INICIALES, Objetos.SUPERPOCION: 0}
	var especies: Array[DinoEspecie] = []
	for id: StringName in Catalogo.ids_especies():
		especies.append(Catalogo.obtener_especie(id))
	stats_especies = GeneradorStats.generar_todas(especies, rng)
	equipo_steller = _sortear_distinto(_sortear.bind(CANDIDATOS_STELLER, TAMANO_EQUIPO_STELLER, rng), "equipo_steller", anterior)
	equipo_rosendo = _sortear_distinto(
			_sortear.bind(_ids_de_tipo(Movimiento.TIPO_AGUA), TAMANO_EQUIPO_ROSENDO, rng), "equipo_rosendo", anterior)
	equipo_kelvin = _sortear_distinto(_sortear_kelvin.bind(rng), "equipo_kelvin", anterior)
	equipo_sekita = _sortear_distinto(_sortear_sekita.bind(rng), "equipo_sekita", anterior)
	regalos_anteriores = anterior.get("regalos_ofrecidos", {})
	partida_iniciada = true
	monedas_cambiadas.emit(monedas)
	mochila_cambiada.emit()


## Deja el estado vacío (como al abrir el juego).
func reiniciar() -> void:
	id_partida = ""
	personaje = PERSONAJE_HOMBRE
	nombre_jugador = ""
	monedas = 0
	mochila = {}
	equipo = []
	corral = corral_vacio()
	dinos_vistos = []
	dinos_capturados = []
	lugar_curacion = CURACION_INICIAL.duplicate()
	vuelve_derrotado = false
	stats_especies = {}
	equipo_steller = []
	equipo_rosendo = []
	equipo_kelvin = []
	equipo_sekita = []
	regalos_ofrecidos = {}
	regalos_anteriores = {}
	banderas = {}
	escena_actual = ""
	posicion_jugador = Vector2i.ZERO
	direccion_jugador = Vector2i.DOWN
	ultimo_rival = ""
	partida_iniciada = false
	punto_entrada = &""


static func limpiar_nombre(texto: String, p_personaje: String) -> String:
	var limpio: String = texto.strip_edges().left(LARGO_MAX_NOMBRE)
	return limpio if not limpio.is_empty() else NOMBRE_POR_DEFECTO.get(p_personaje, "Finn")


# --- Contraparte ---

func personaje_contraparte() -> String:
	return PERSONAJE_HOMBRE if personaje == PERSONAJE_MUJER else PERSONAJE_MUJER


func nombre_contraparte() -> String:
	return NOMBRES_CONTRAPARTE.get(personaje, NOMBRES_CONTRAPARTE[PERSONAJE_HOMBRE])


## Con quién se juega: después del final malo, la contraparte toma el relevo.
func personaje_visible() -> String:
	return personaje_contraparte() if bandera(BANDERA_FINAL_MALO) else personaje


func nombre_visible() -> String:
	return nombre_contraparte() if bandera(BANDERA_FINAL_MALO) else nombre_jugador


# --- Dinos ---

## Crea un dino de una especie con las stats generadas en esta partida (PS y PA al máximo),
## a nivel 5 si no se dice otro (GDD 6.1).
func crear_dino(id_especie: StringName, nivel: int = Balance.NIVEL_MINIMO) -> DinoInstancia:
	var especie: DinoEspecie = Catalogo.obtener_especie(id_especie)
	if especie == null or not stats_especies.has(String(id_especie)):
		push_error("EstadoJuego: no se puede crear el dino '%s'" % id_especie)
		return null
	var stats: Dictionary[String, int] = {}
	for stat: String in DinoEspecie.STATS:
		stats[stat] = int(stats_especies[String(id_especie)][stat])
	return DinoInstancia.crear(especie, stats, nivel, Catalogo.ataques_por_nivel(especie, nivel))


## Hace evolucionar al dino a su especie siguiente, con las stats de esa especie en esta partida
## (GDD 6.2). Devuelve false si no puede (sin evolución o la especie no está en el catálogo).
func evolucionar(dino: DinoInstancia) -> bool:
	if dino == null or not dino.especie.evoluciona():
		return false
	var nueva: DinoEspecie = Catalogo.obtener_especie(dino.especie.evoluciona_a) if Catalogo.existe_especie(dino.especie.evoluciona_a) else null
	if nueva == null:
		push_warning("EstadoJuego: %s evoluciona a '%s', que no está en el catálogo" % [dino.especie.id, dino.especie.evoluciona_a])
		return false
	var clave: String = String(nueva.id)
	if not stats_especies.has(clave):
		# Guardado anterior a la especie: se le sortean sus stats una vez y se guardan.
		stats_especies[clave] = GeneradorStats.generar(nueva, _rng_nuevo())
	var stats: Dictionary[String, int] = {}
	for stat: String in DinoEspecie.STATS:
		stats[stat] = int(stats_especies[clave][stat])
	dino.evolucionar(nueva, stats)
	anotar_capturado(nueva.id)
	return true


func dar_dino_inicial(id_especie: StringName) -> void:
	var dino: DinoInstancia = crear_dino(id_especie)
	if dino != null:
		equipo = [dino]
		anotar_capturado(id_especie)


## El inicial que eligió el jugador: el primero de los iniciales que anotó como capturado (lo anota al
## elegirlo, antes que ningún otro dino). T-Rey si no hay ninguno (partidas de prueba).
func inicial_del_jugador() -> StringName:
	for id: StringName in dinos_capturados:
		if id in INICIALES_DD2:
			return id
	return INICIALES_DD2[0]


## El inicial del rival: el débil contra el del jugador.
func inicial_del_rival() -> StringName:
	return INICIAL_RIVAL[inicial_del_jugador()]


func dino_principal() -> DinoInstancia:
	return equipo[0] if not equipo.is_empty() else null


## Agrega un dino al final del equipo (regalos, bestia). Devuelve false si el equipo
## ya tiene Balance.MAX_EQUIPO dinos (GDD 8.5).
func agregar_dino(id_especie: StringName) -> bool:
	if equipo_lleno():
		return false
	var dino: DinoInstancia = crear_dino(id_especie)
	if dino == null:
		return false
	equipo.append(dino)
	anotar_capturado(id_especie)
	return true


# --- Dinorecorder y corral (Hito 6) ---

## Anota un dino visto (en combate): la Dinorecorder dibuja su boceto.
func anotar_visto(id_especie: StringName) -> void:
	if id_especie not in dinos_vistos:
		dinos_vistos.append(id_especie)


## Anota un dino que el jugador tiene (atrapado, inicial, regalo o evolución): todos sus datos.
func anotar_capturado(id_especie: StringName) -> void:
	anotar_visto(id_especie)
	if id_especie not in dinos_capturados:
		dinos_capturados.append(id_especie)


func dino_visto(id_especie: StringName) -> bool:
	return id_especie in dinos_vistos


func dino_capturado(id_especie: StringName) -> bool:
	return id_especie in dinos_capturados


## Guarda un dino atrapado: al equipo si cabe; si no, al primer espacio libre del corral de Rufina.
## Devuelve true si fue al equipo. (Con todo lleno no se puede lanzar una red: `hay_sitio_para_atrapar`.)
func guardar_capturado(dino: DinoInstancia) -> bool:
	anotar_capturado(dino.especie.id)
	if equipo_lleno():
		guardar_en_corral(dino)
		return false
	equipo.append(dino)
	return true


func hay_sitio_para_atrapar() -> bool:
	return not equipo_lleno() or not corral_lleno()


static func corral_vacio() -> Array[DinoInstancia]:
	var espacios: Array[DinoInstancia] = []
	espacios.resize(Balance.ESPACIOS_CORRAL)
	return espacios


## Cuántos dinos hay en el corral (en uno solo, si se da `numero_corral`).
func dinos_en_corral(numero_corral: int = -1) -> int:
	var total: int = 0
	for i: int in corral.size():
		if corral[i] != null and (numero_corral < 0 or i / Balance.ESPACIOS_POR_CORRAL == numero_corral):
			total += 1
	return total


func corral_lleno() -> bool:
	return dinos_en_corral() >= Balance.ESPACIOS_CORRAL


## El primer espacio libre del corral (-1 si está lleno), empezando a buscar en `desde`.
func espacio_libre(desde: int = 0) -> int:
	for k: int in corral.size():
		var i: int = (desde + k) % corral.size()
		if corral[i] == null:
			return i
	return -1


## Pone un dino en el primer espacio libre del corral. Devuelve el espacio (-1 si no cabía).
func guardar_en_corral(dino: DinoInstancia, desde: int = 0) -> int:
	var espacio: int = espacio_libre(desde)
	if espacio >= 0:
		corral[espacio] = dino
	return espacio


## En la tienda de Rufina: el dino `indice` del equipo pasa al corral, al `espacio` dado (libre) o al
## primero libre. Siempre queda uno en el equipo.
func dejar_en_corral(indice: int, espacio: int = -1) -> bool:
	if indice < 0 or indice >= equipo.size() or equipo.size() <= 1:
		return false
	if espacio < 0:
		espacio = espacio_libre()
	if espacio < 0 or espacio >= corral.size() or corral[espacio] != null:
		return false
	corral[espacio] = equipo.pop_at(indice)
	return true


## En la tienda de Rufina: el dino del `espacio` del corral pasa al final del equipo, si cabe.
func sacar_del_corral(espacio: int) -> bool:
	if espacio < 0 or espacio >= corral.size() or corral[espacio] == null or equipo_lleno():
		return false
	equipo.append(corral[espacio])
	corral[espacio] = null
	return true


## Cambia de sitio dos espacios del corral (uno puede estar vacío).
func mover_en_corral(desde: int, hasta: int) -> bool:
	if desde < 0 or hasta < 0 or desde >= corral.size() or hasta >= corral.size() or corral[desde] == null:
		return false
	var otro: DinoInstancia = corral[hasta]
	corral[hasta] = corral[desde]
	corral[desde] = otro
	return true


## El dino `indice` del equipo y el del `espacio` (ocupado) del corral se cambian el sitio.
func cambiar_con_corral(indice: int, espacio: int) -> bool:
	if indice < 0 or indice >= equipo.size() or espacio < 0 or espacio >= corral.size() or corral[espacio] == null:
		return false
	var del_corral: DinoInstancia = corral[espacio]
	corral[espacio] = equipo[indice]
	equipo[indice] = del_corral
	return true


## Cambia el orden de dos dinos del equipo.
func ordenar_equipo(desde: int, hasta: int) -> bool:
	if desde < 0 or hasta < 0 or desde >= equipo.size() or hasta >= equipo.size():
		return false
	var otro: DinoInstancia = equipo[hasta]
	equipo[hasta] = equipo[desde]
	equipo[desde] = otro
	return true


func equipo_lleno() -> bool:
	return equipo.size() >= Balance.MAX_EQUIPO


## Las bestias de Tierra dejan el equipo en los dos finales (GDD 7.8).
func soltar_bestias() -> void:
	equipo.assign(equipo.filter(func(dino: DinoInstancia) -> bool: return dino.tipo() != Movimiento.TIPO_TIERRA))


## MOVER del menú de pausa: cambia de lugar dos dinos del equipo.
func intercambiar_dinos(a: int, b: int) -> void:
	if a < 0 or b < 0 or a >= equipo.size() or b >= equipo.size():
		return
	var dino: DinoInstancia = equipo[a]
	equipo[a] = equipo[b]
	equipo[b] = dino


## True si al menos un dino del equipo puede luchar.
func equipo_puede_luchar() -> bool:
	for dino: DinoInstancia in equipo:
		if not dino.esta_debilitado():
			return true
	return false


func crear_equipo_steller() -> Array[DinoInstancia]:
	return _crear_dinos(equipo_steller.slice(0, TAMANO_EQUIPO_STELLER))  # las partidas viejas tenían 2


func crear_equipo_rosendo() -> Array[DinoInstancia]:
	if equipo_rosendo.is_empty():  # partidas guardadas antes del Nivel 2
		equipo_rosendo = _sortear(_ids_de_tipo(Movimiento.TIPO_AGUA), TAMANO_EQUIPO_ROSENDO, _rng_nuevo())
	return _crear_dinos(equipo_rosendo)


## El subordinado saca un dino distinto en cada combate.
func crear_equipo_subordinado() -> Array[DinoInstancia]:
	var candidatos: Array[StringName] = []
	for tipo: String in TIPOS_SUBORDINADO:
		candidatos.append_array(_ids_de_tipo(tipo))
	return _crear_dinos(_sortear(candidatos, 1, _rng_nuevo()))


## Planta, Fuego y por último Dracobeast, en ese orden (GDD 7.5).
func crear_equipo_kelvin() -> Array[DinoInstancia]:
	if equipo_kelvin.is_empty():  # partidas guardadas antes del Nivel 3
		equipo_kelvin = _sortear_kelvin(_rng_nuevo())
	return _crear_dinos(equipo_kelvin)


func _sortear_kelvin(rng: RandomNumberGenerator) -> Array[StringName]:
	var ids: Array[StringName] = _sortear(_ids_de_tipo(Movimiento.TIPO_PLANTA), 1, rng)
	ids.append_array(_sortear(_ids_de_tipo(Movimiento.TIPO_FUEGO, [ESPECIE_KELVIN]), 1, rng))
	ids.append(ESPECIE_KELVIN)
	return ids


## Un inicial, uno no inicial de otro tipo, otro cualquiera y la bestia, en ese orden (GDD 7.7).
func crear_equipo_sekita(bestia: StringName) -> Array[DinoInstancia]:
	if equipo_sekita.is_empty():  # partidas guardadas antes del Nivel 5
		equipo_sekita = _sortear_sekita(_rng_nuevo())
	var ids: Array[StringName] = equipo_sekita.duplicate()
	ids.append(bestia)
	return _crear_dinos(ids)


## Postgame: los mismos 3 dinos y, al final, las dos bestias en orden al azar.
func crear_equipo_sekita_postgame() -> Array[DinoInstancia]:
	var ultimas: Array[StringName] = _sortear(BESTIAS, BESTIAS.size(), _rng_nuevo())
	var lista: Array[DinoInstancia] = crear_equipo_sekita(ultimas[0])
	lista.append(crear_dino(ultimas[1]))
	return lista


func tiene_dino(id_especie: StringName) -> bool:
	return equipo.any(func(dino: DinoInstancia) -> bool: return dino.especie.id == id_especie)


func _sortear_sekita(rng: RandomNumberGenerator) -> Array[StringName]:
	var iniciales: Array[StringName] = []
	var otros: Array[StringName] = []
	for id: StringName in Catalogo.ids_especies():
		var especie: DinoEspecie = Catalogo.obtener_especie(id)
		if not Catalogo.es_de_dino_dots_1(especie):
			continue
		if especie.es_inicial:
			iniciales.append(id)
		elif especie.tipo != Movimiento.TIPO_TIERRA:
			otros.append(id)
	var ids: Array[StringName] = _sortear(iniciales, 1, rng)
	var tipo: String = Catalogo.obtener_especie(ids[0]).tipo
	var de_otro_tipo: Array[StringName] = otros.filter(func(id: StringName) -> bool: return Catalogo.obtener_especie(id).tipo != tipo)
	ids.append_array(_sortear(de_otro_tipo, 1, rng))
	var resto: Array[StringName] = iniciales + otros
	for id: StringName in ids:
		resto.erase(id)
	ids.append_array(_sortear(resto, 1, rng))
	return ids


## Alfi y Lucía: un dino de cada tipo, sin las especies `excluidas` y en orden al azar.
func crear_equipo_de_tipos(tipos: Array[String], excluidas: Array[StringName]) -> Array[DinoInstancia]:
	var rng: RandomNumberGenerator = _rng_nuevo()
	var ids: Array[StringName] = []
	for tipo: String in tipos:
		ids.append_array(_sortear(_ids_de_tipo(tipo, excluidas), 1, rng))
	return _crear_dinos(_sortear(ids, ids.size(), rng))


func _crear_dinos(ids: Array[StringName]) -> Array[DinoInstancia]:
	var lista: Array[DinoInstancia] = []
	for id: StringName in ids:
		lista.append(crear_dino(id))
	return lista


func _ids_de_tipo(tipo: String, excluidas: Array[StringName] = []) -> Array[StringName]:
	var ids: Array[StringName] = []
	for especie: DinoEspecie in Catalogo.especies_de_tipo(tipo, true):
		if especie.id not in excluidas:
			ids.append(especie.id)
	return ids


## `cantidad` ids al azar, sin repetir.
func _sortear(ids: Array[StringName], cantidad: int, rng: RandomNumberGenerator) -> Array[StringName]:
	var candidatos: Array[StringName] = ids.duplicate()
	var elegidos: Array[StringName] = []
	for i: int in cantidad:
		elegidos.append(candidatos.pop_at(rng.randi_range(0, candidatos.size() - 1)))
	return elegidos


## Repite el sorteo hasta que el equipo se parezca poco al de la partida anterior.
func _sortear_distinto(sorteo: Callable, clave: String, anterior: Dictionary) -> Array[StringName]:
	var antes: Array = anterior.get(clave, [])
	var ids: Array[StringName] = []
	for i: int in MAX_SORTEOS:
		ids = sorteo.call()
		if ids.filter(func(id: StringName) -> bool: return String(id) in antes).size() <= MAX_REPETIDOS[clave]:
			break
	return ids


func _rng_nuevo() -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	return rng


## Restaura PS, PA y estados de todo el equipo (Josefina y derrota).
func curar_equipo() -> void:
	for dino: DinoInstancia in equipo:
		dino.curar_todo()


# --- Monedas y mochila ---

func sumar_monedas(cantidad: int) -> void:
	monedas = maxi(0, monedas + cantidad)
	monedas_cambiadas.emit(monedas)


## Resta monedas sin bajar de 0 (GDD 11.1).
func restar_monedas(cantidad: int) -> void:
	sumar_monedas(-cantidad)


func puede_pagar(precio: int) -> bool:
	return monedas >= precio


func cantidad_objeto(id: StringName) -> int:
	return mochila.get(id, 0)


func agregar_objeto(id: StringName, cantidad: int = 1) -> void:
	mochila[id] = cantidad_objeto(id) + cantidad
	mochila_cambiada.emit()


## Quita una unidad. Devuelve false si no había.
func quitar_objeto(id: StringName) -> bool:
	if cantidad_objeto(id) <= 0:
		return false
	mochila[id] = cantidad_objeto(id) - 1
	mochila_cambiada.emit()
	return true


## Compra objetos si hay monedas suficientes. Devuelve true si se compró.
func comprar(id: StringName, precio: int) -> bool:
	if not puede_pagar(precio):
		return false
	restar_monedas(precio)
	agregar_objeto(id)
	return true


# --- Banderas ---

func bandera(nombre: StringName) -> bool:
	return banderas.get(nombre, false)


func poner_bandera(nombre: StringName, valor: bool = true) -> void:
	banderas[nombre] = valor


# --- Guardado ---

## Si hay partida guardada en `ruta` (por defecto, la de la ranura en uso).
func existe_partida(ruta: String = "") -> bool:
	return FileAccess.file_exists(ruta if not ruta.is_empty() else ruta_guardado)


## Guarda y carga en adelante en la ranura `numero` (0 o 1).
func usar_ranura(numero: int) -> void:
	ranura = clampi(numero, 0, rutas_ranuras.size() - 1)
	ruta_guardado = rutas_ranuras[ranura]


func hay_alguna_partida() -> bool:
	for ruta: String in rutas_ranuras:
		if existe_partida(ruta):
			return true
	return false


func a_diccionario() -> Dictionary:
	var equipo_datos: Array = []
	for dino: DinoInstancia in equipo:
		equipo_datos.append(dino.a_diccionario())
	# Cada dino del corral con su espacio (los vacíos no se guardan).
	var corral_datos: Array = []
	for i: int in corral.size():
		if corral[i] != null:
			var datos_dino: Dictionary = corral[i].a_diccionario()
			datos_dino["espacio"] = i
			corral_datos.append(datos_dino)
	var mochila_datos: Dictionary = {}
	for id: StringName in mochila:
		mochila_datos[String(id)] = mochila[id]
	var banderas_datos: Dictionary = {}
	for nombre: StringName in banderas:
		banderas_datos[String(nombre)] = banderas[nombre]
	return {
		"version": VERSION_GUARDADO,
		"id_partida": id_partida,
		"personaje": personaje,
		"nombre_jugador": nombre_jugador,
		"monedas": monedas,
		"mochila": mochila_datos,
		"equipo": equipo_datos,
		"corral": corral_datos,
		"dinos_vistos": dinos_vistos.map(func(id: StringName) -> String: return String(id)),
		"dinos_capturados": dinos_capturados.map(func(id: StringName) -> String: return String(id)),
		"lugar_curacion": lugar_curacion.duplicate(),
		"stats_especies": stats_especies.duplicate(true),
		"equipo_steller": equipo_steller.map(func(id: StringName) -> String: return String(id)),
		"equipo_rosendo": equipo_rosendo.map(func(id: StringName) -> String: return String(id)),
		"equipo_kelvin": equipo_kelvin.map(func(id: StringName) -> String: return String(id)),
		"equipo_sekita": equipo_sekita.map(func(id: StringName) -> String: return String(id)),
		"regalos_ofrecidos": regalos_ofrecidos.duplicate(true),
		"regalos_anteriores": regalos_anteriores.duplicate(true),
		"banderas": banderas_datos,
		"escena_actual": escena_actual,
		"posicion_jugador": [posicion_jugador.x, posicion_jugador.y],
		"direccion_jugador": [direccion_jugador.x, direccion_jugador.y],
		"ultimo_rival": ultimo_rival,
	}


func guardar() -> Error:
	var archivo: FileAccess = FileAccess.open(ruta_guardado, FileAccess.WRITE)
	if archivo == null:
		var err: Error = FileAccess.get_open_error()
		push_error("EstadoJuego: no se pudo guardar en %s (%s)" % [ruta_guardado, error_string(err)])
		return err
	archivo.store_string(JSON.stringify(a_diccionario(), "\t"))
	archivo.close()
	if OS.has_feature("web"):
		_pedir_al_servidor(HTTPClient.METHOD_POST, JSON.stringify(a_ficha()))
	return OK


## Lo que recibe la base de datos: sus columnas y, en `avance`, la partida completa.
func a_ficha() -> Dictionary:
	return {
		"id": id_partida,
		"nombre": nombre_jugador,
		"escenario": _escenario(escena_actual),
		"dinos": equipo.map(func(dino: DinoInstancia) -> int: return dino.especie.numero),
		"pocion": cantidad_objeto(Objetos.POCION),
		"hierba_med": cantidad_objeto(Objetos.HIERBA),
		"superpocion": cantidad_objeto(Objetos.SUPERPOCION),
		"dinero": monedas,
		"avance": a_diccionario(),
	}


## Si el navegador perdió el archivo de su partida, lo trae de la base de datos. True si lo recuperó.
func recuperar_partida() -> bool:
	if not OS.has_feature("web") or existe_partida():
		return false
	var respuesta: Array = await _pedir_al_servidor(HTTPClient.METHOD_GET).request_completed
	# Mientras llegaba, el jugador pudo empezar otra.
	if respuesta[1] != HTTPClient.RESPONSE_OK or partida_iniciada or existe_partida():
		return false
	var archivo: FileAccess = FileAccess.open(ruta_guardado, FileAccess.WRITE)
	if archivo == null:
		return false
	archivo.store_buffer(respuesta[3])
	return true


## Sin esperar: si el servidor no responde, el juego sigue con la partida guardada en el navegador.
func _pedir_al_servidor(metodo: HTTPClient.Method, cuerpo: String = "") -> HTTPRequest:
	var peticion: HTTPRequest = HTTPRequest.new()
	peticion.timeout = ESPERA_SERVIDOR
	add_child(peticion)
	peticion.request_completed.connect(peticion.queue_free.unbind(4))
	var origen: String = JavaScriptBridge.eval("location.origin")
	peticion.request(origen + RUTA_SERVIDOR, ["Content-Type: application/json"], metodo, cuerpo)
	return peticion


func _id_nuevo() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()


## Carga la partida. Devuelve false (sin cambiar el estado) si no existe o está dañada.
func cargar() -> bool:
	if not existe_partida():
		return false
	var datos: Dictionary = _leer_guardado()
	if datos.is_empty():
		push_warning("EstadoJuego: el guardado está dañado (%s)" % ruta_guardado)
		return false
	return desde_diccionario(datos)


## Lo que muestra la lista de "Continuar": {nombre, nivel, dinos (ids), monedas}. Vacío si no hay partida en
## `ruta` (por defecto, la de la ranura en uso) o está dañada.
func partida_guardada(ruta: String = "") -> Dictionary:
	var datos: Dictionary = _leer_guardado(ruta)
	if datos.is_empty():
		return {}
	var escenario: String = _escenario(datos.get("escena_actual", ""))
	return {
		"nombre": datos.get("nombre_jugador", ""),
		"nivel": escenario.get_slice(" · ", 1) if " · " in escenario else ("Nivel " + escenario[0] if int(escenario[0]) <= ULTIMO_NIVEL else "Postgame"),
		"dinos": datos.get("equipo", []).map(func(dino: Dictionary) -> String: return dino.get("especie", "")),
		"monedas": int(datos.get("monedas", 0)),
	}


## Lo que se lee al volver a una partida.
func ultima_visita() -> String:
	if equipo.is_empty():
		return "%s empezó su aventura." % nombre_jugador
	# Con guion que no parte la línea: el letrero no corta "T-" / "Rey".
	var dino: String = equipo.pick_random().especie.nombre.replace("-", "‑")
	if ultimo_rival.is_empty():
		return "%s llegó hasta aquí con ayuda de su %s." % [nombre_jugador, dino]
	var rival: String = "a " + ultimo_rival
	if ultimo_rival.begins_with("El "):
		rival = "al " + ultimo_rival.trim_prefix("El ")
	elif ultimo_rival.begins_with("Profesor "):
		rival = "al " + ultimo_rival
	return "%s derrotó %s con ayuda de su %s." % [nombre_jugador, rival, dino]


static func es_escena_dd1(ruta: String) -> bool:
	return ruta.get_file().get_basename() in ESCENAS_DD1


## La escena con la que sigue la partida cargada. Si se guardó en un mapa de Dino-dots 1 (o en uno que
## ya no existe), sigue en el último sitio donde se curó, con `punto_entrada` apuntando a él.
func escena_para_continuar() -> String:
	if not escena_actual.is_empty() and ResourceLoader.exists(escena_actual) and not es_escena_dd1(escena_actual):
		return escena_actual
	var lugar: Array = lugar_curacion if lugar_curacion.size() == 2 else CURACION_INICIAL
	if es_escena_dd1(lugar[0]) or not ResourceLoader.exists(lugar[0]):
		lugar = CURACION_INICIAL
	punto_entrada = StringName(lugar[1])
	return lugar[0]


func _escenario(escena: String) -> String:
	return ESCENARIOS.get(escena.get_file().get_basename(), "0 Prado")


## Contenido del archivo guardado, o vacío si no hay o está dañado.
func _leer_guardado(ruta: String = "") -> Dictionary:
	if ruta.is_empty():
		ruta = ruta_guardado
	if not existe_partida(ruta):
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(ruta)) != OK or not json.data is Dictionary:
		return {}
	return json.data


func desde_diccionario(datos: Dictionary) -> bool:
	if int(datos.get("version", 0)) not in VERSIONES_COMPATIBLES:
		push_warning("EstadoJuego: versión de guardado no compatible")
		return false
	var stats_leidas: Dictionary = {}
	var stats_origen: Dictionary = datos.get("stats_especies", {})
	for id: String in stats_origen:
		var stats_especie: Dictionary = {}
		for stat: String in DinoEspecie.STATS:
			stats_especie[stat] = int(stats_origen[id].get(stat, 0))
		stats_leidas[id] = stats_especie
	# Especies que no existían cuando se guardó la partida.
	for id: StringName in Catalogo.ids_especies():
		if not stats_leidas.has(String(id)):
			stats_leidas[String(id)] = GeneradorStats.generar(Catalogo.obtener_especie(id), _rng_nuevo())
	var equipo_leido: Array[DinoInstancia] = []
	var corral_leido: Array[DinoInstancia] = corral_vacio()
	var sin_espacio: Array[DinoInstancia] = []
	var en_equipo: int = datos.get("equipo", []).size()
	var todos: Array = datos.get("equipo", []) + datos.get("corral", [])
	for i: int in todos.size():
		var datos_dino: Dictionary = todos[i]
		var id_especie: StringName = StringName(datos_dino.get("especie", ""))
		if not Catalogo.existe_especie(id_especie):
			push_warning("EstadoJuego: especie desconocida en el guardado")
			return false
		var dino: DinoInstancia = DinoInstancia.desde_diccionario(datos_dino, Catalogo.obtener_especie(id_especie))
		if dino == null:
			push_warning("EstadoJuego: dino dañado en el guardado")
			return false
		# Los que no caben en el equipo pasan al corral.
		if i < en_equipo and equipo_leido.size() < Balance.MAX_EQUIPO:
			equipo_leido.append(dino)
			continue
		var espacio: int = int(datos_dino.get("espacio", -1))
		if espacio >= 0 and espacio < corral_leido.size() and corral_leido[espacio] == null:
			corral_leido[espacio] = dino
		else:
			sin_espacio.append(dino)
	# Guardados de antes de los 5 corrales (una lista sin espacios): por orden, en los primeros libres.
	for dino: DinoInstancia in sin_espacio:
		var libre: int = corral_leido.find(null)
		if libre >= 0:
			corral_leido[libre] = dino

	reiniciar()
	id_partida = datos.get("id_partida", "")
	if id_partida.is_empty():  # partidas guardadas antes de la base de datos
		id_partida = _id_nuevo()
	personaje = datos.get("personaje", PERSONAJE_HOMBRE)
	nombre_jugador = datos.get("nombre_jugador", "")
	monedas = int(datos.get("monedas", 0))
	for id: String in datos.get("mochila", {}):
		mochila[StringName(id)] = int(datos["mochila"][id])
	equipo = equipo_leido
	corral = corral_leido
	stats_especies = stats_leidas
	for id: String in datos.get("dinos_vistos", []):
		if Catalogo.existe_especie(StringName(id)):
			anotar_visto(StringName(id))
	for id: String in datos.get("dinos_capturados", []):
		if Catalogo.existe_especie(StringName(id)):
			anotar_capturado(StringName(id))
	var lugar: Array = datos.get("lugar_curacion", [])
	if lugar.size() == 2 and ResourceLoader.exists(String(lugar[0])):
		lugar_curacion = [String(lugar[0]), String(lugar[1])]
	# Partidas anteriores a la Dinorecorder: lo que ya tenía cuenta como capturado.
	for dino: DinoInstancia in equipo + corral:
		if dino != null:
			anotar_capturado(dino.especie.id)
	for id: String in datos.get("equipo_steller", []):
		equipo_steller.append(StringName(id))
	for id: String in datos.get("equipo_rosendo", []):
		equipo_rosendo.append(StringName(id))
	for id: String in datos.get("equipo_kelvin", []):
		equipo_kelvin.append(StringName(id))
	for id: String in datos.get("equipo_sekita", []):
		equipo_sekita.append(StringName(id))
	regalos_ofrecidos = datos.get("regalos_ofrecidos", {})
	regalos_anteriores = datos.get("regalos_anteriores", {})
	for nombre: String in datos.get("banderas", {}):
		banderas[StringName(nombre)] = bool(datos["banderas"][nombre])
	escena_actual = datos.get("escena_actual", "")
	var pos: Array = datos.get("posicion_jugador", [0, 0])
	posicion_jugador = Vector2i(int(pos[0]), int(pos[1]))
	var dir: Array = datos.get("direccion_jugador", [0, 1])
	direccion_jugador = Vector2i(int(dir[0]), int(dir[1]))
	ultimo_rival = datos.get("ultimo_rival", "")
	if ultimo_rival.is_empty():  # partidas guardadas antes de este dato
		for lider: StringName in LIDERES:
			if bandera(lider):
				ultimo_rival = LIDERES[lider]
	partida_iniciada = true
	monedas_cambiadas.emit(monedas)
	mochila_cambiada.emit()
	return true
