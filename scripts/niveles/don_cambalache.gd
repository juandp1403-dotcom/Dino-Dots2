class_name DonCambalache
extends RefCounted
## Don Cambalache (mundo.md 10.1): cambia una forma base de 330 o menos por otra del mismo nivel que le gana.
## Está en Puerto Junco (su balsa de conchas) y en la Forja de Obsidiana; cada sitio le pone su presentación y su
## despedida.

const CAMBIOS: Dictionary[StringName, StringName] = {
	&"t_rey": &"ictiorey", &"veloraz": &"dunkletipus", &"carnivex": &"ictiorey",
	&"mozza": &"manglespino", &"dunkletipus": &"ferroboa", &"ictiorey": &"parasiphon",
	&"trice": &"pterocatcher", &"parasiphon": &"veloraz", &"brontopress": &"carnivex",
	&"manglespino": &"pterocatcher", &"ferroboa": &"carnivex",
	&"voltardilla": &"mamuthus", &"truenolobo": &"saberbeast", &"criolophus": &"minmetal",
	&"pachydomo": &"phorusrhacos", &"pterocatcher": &"voltardilla", &"phorusrhacos": &"voltardilla",
	&"mamuthus": &"brontopress", &"saberbeast": &"manglespino", &"minmetal": &"veloraz",
}
const TEXTO_PREGUNTA: String = "¿Hacemos un cambio?"
const TEXTO_ELEGIR: String = "¿Qué dino me ofreces?"
const TEXTO_OFERTA: String = "Por tu %s te doy un %s de nivel %d. Es de %s: le gana al tuyo. ¿Trato?"
const TEXTO_NO_ACEPTA: String = "Ese es demasiado fuerte para mí."
const TEXTO_HECHO: String = "¡Trato hecho! Las conchas no mienten."
const SI_NO: PackedStringArray = ["SÍ", "NO"]


## Pregunta, deja elegir un dino del equipo y ofrece el cambio, hasta que el jugador diga que no.
static func atender(nivel: Node, npc: Npc, adios: String) -> void:
	await npc.presentarse()
	while true:
		if await npc.preguntar(TEXTO_PREGUNTA, SI_NO) != 0:
			break
		var indice: int = await elegir_dino_del_equipo(nivel)
		if indice < 0:
			continue
		await ofrecer(npc, indice)
	await npc.decir(adios)


static func elegir_dino_del_equipo(nivel: Node, ayuda: String = TEXTO_ELEGIR) -> int:
	var pantalla: PantallaEquipo = PantallaEquipo.new()
	var capa: CanvasLayer = CanvasLayer.new()
	capa.layer = 12
	nivel.add_child(capa)
	capa.add_child(pantalla)
	pantalla.configurar(EstadoJuego.equipo)
	var indice: int = await pantalla.elegir(ayuda)
	capa.queue_free()
	return indice


## Lo que daría por el dino `indice` del equipo; si el jugador acepta, se cambian (mismo nivel, vida llena).
## Devuelve true si se cambió.
static func ofrecer(npc: Npc, indice: int) -> bool:
	var dino: DinoInstancia = EstadoJuego.equipo[indice]
	var nuevo_id: StringName = que_da_por(dino.especie.id)
	if nuevo_id == &"":
		await npc.decir(TEXTO_NO_ACEPTA)
		return false
	var especie: DinoEspecie = Catalogo.obtener_especie(nuevo_id)
	var oferta: String = TEXTO_OFERTA % [dino.nombre_mayusculas(), especie.nombre.to_upper(), dino.nivel, especie.tipo]
	if await npc.preguntar(oferta, SI_NO) != 0:
		return false
	cambiar_dino(indice, nuevo_id)
	Sonido.efecto(&"se_une")
	await npc.decir(TEXTO_HECHO)
	return true


## El dino que da por una especie (vacío si no la acepta: evoluciones, formas base de 360, legendarios…).
static func que_da_por(especie: StringName) -> StringName:
	return CAMBIOS.get(especie, &"")


## Cambia el dino del equipo por uno nuevo del mismo nivel (sus últimos ataques de ese nivel y la vida llena).
static func cambiar_dino(indice: int, nuevo_id: StringName) -> void:
	var nivel: int = EstadoJuego.equipo[indice].nivel
	var nuevo: DinoInstancia = EstadoJuego.crear_dino(nuevo_id, nivel)
	EstadoJuego.equipo[indice] = nuevo
	EstadoJuego.anotar_capturado(nuevo_id)
