class_name Greda
extends RefCounted
## Greda (mundo.md 12.1; personajes.md): en su poza de barro de las Termas del Vapor cambia uno de tus dinos por
## uno de TIERRA al azar. No dice cuál: "eso lo decide el barro". El grupo del que sale depende del dino que se
## ofrece (forma base o evolución y su fuerza total); el nuevo sale con el mismo nivel y la vida llena. No acepta
## legendarios, nunca da la misma especie y nunca da una evolución por debajo de su nivel de evolución.

const NOMBRE: String = "Greda"
const PRESENTACION: Array = [
	"Barro, ¿eh? Rejuvenece. Y los dinos de Tierra son los que más lo disfrutan.",
	"Dame uno de los tuyos y te doy uno de Tierra. Cuál… eso lo decide el barro.",
]
const TEXTO_PREGUNTA: String = "¿Cambiamos un dino por uno de Tierra?"
const TEXTO_SEGURO: String = "¿Seguro? No sabrás cuál te toca hasta que salga del barro."
const TEXTO_NO_ACEPTA: String = "Ese es demasiado grande para mi poza."
const TEXTO_SALE: String = "El barro burbujea… ¡y sale un %s!"
const TEXTO_ADIOS: String = "Vuelve cuando quieras. El barro no tiene prisa."
const SI_NO: PackedStringArray = ["SÍ", "NO"]
const BANDERA_PRESENTADA: StringName = &"presentado_greda"

## Los grupos de mundo.md 12.1.
const BASE_DEBILES: Array[StringName] = [&"mamuthus", &"saberbeast"]   # forma base de 330 o menos
const BASE_360: Array[StringName] = [&"arctodus"]
const EVOLUCION_480: Array[StringName] = [&"meganflow", &"diploquake"]   # evolución de 400 a 480
const EVOLUCION_500: Array[StringName] = [&"carnopress", &"tundruthus", &"titanis", &"deltaspino"]   # o Elasmodraco
const EVOLUCION_540: Array[StringName] = [&"ankylomaza", &"angusurus"]   # evolución de 520 a 540


## El grupo del que sale el dino de Tierra por `especie` (vacío si no la acepta: los legendarios).
static func grupo_para(especie: DinoEspecie) -> Array[StringName]:
	if especie.es_legendario:
		return []
	if especie.id == &"elasmodraco":
		return EVOLUCION_500
	var es_evolucion: bool = Catalogo.preevolucion(especie) != null
	if not es_evolucion and especie.total_stats <= 330:
		return BASE_DEBILES
	if not es_evolucion and especie.total_stats <= 360:
		return BASE_360
	if especie.total_stats <= 480:
		return EVOLUCION_480
	if especie.total_stats <= 500:
		return EVOLUCION_500
	return EVOLUCION_540


## Los que pueden salir por un dino de `especie` a `nivel`: sin repetir la especie y sin evoluciones por debajo de
## su nivel de evolución. Si no queda ninguno, Mamuthus o SaberBeast.
static func candidatos(especie: DinoEspecie, nivel: int) -> Array[StringName]:
	var lista: Array[StringName] = []
	for id: StringName in grupo_para(especie):
		if id != especie.id and _se_puede_dar(id, nivel):
			lista.append(id)
	if lista.is_empty() and not especie.es_legendario:
		for id: StringName in BASE_DEBILES:
			if id != especie.id:
				lista.append(id)
	return lista


static func _se_puede_dar(id: StringName, nivel: int) -> bool:
	var previa: DinoEspecie = Catalogo.preevolucion(Catalogo.obtener_especie(id))
	return previa == null or nivel >= previa.nivel_evolucion


## Pregunta, deja elegir un dino del equipo y, si el jugador confirma, lo cambia; hasta que diga que no.
static func atender(nivel: Node) -> void:
	if not EstadoJuego.bandera(BANDERA_PRESENTADA):
		EstadoJuego.poner_bandera(BANDERA_PRESENTADA)
		await Dialogo.decir(PRESENTACION, NOMBRE)
	while true:
		if await Dialogo.preguntar(TEXTO_PREGUNTA, SI_NO, true, NOMBRE) != 0:
			break
		var indice: int = await DonCambalache.elegir_dino_del_equipo(nivel)
		if indice < 0:
			continue
		await ofrecer(indice)
	await Dialogo.decir(TEXTO_ADIOS, NOMBRE)


## Ofrece el cambio del dino `indice` del equipo. Devuelve la especie que salió del barro (vacía si no hubo cambio).
static func ofrecer(indice: int) -> StringName:
	var dino: DinoInstancia = EstadoJuego.equipo[indice]
	var lista: Array[StringName] = candidatos(dino.especie, dino.nivel)
	if lista.is_empty():
		await Dialogo.decir(TEXTO_NO_ACEPTA, NOMBRE)
		return &""
	if await Dialogo.preguntar(TEXTO_SEGURO, SI_NO, true, NOMBRE) != 0:
		return &""
	var nuevo_id: StringName = lista.pick_random()
	DonCambalache.cambiar_dino(indice, nuevo_id)
	Sonido.efecto(&"se_une")
	await Dialogo.decir(TEXTO_SALE % Catalogo.obtener_especie(nuevo_id).nombre.to_upper(), NOMBRE)
	return nuevo_id
