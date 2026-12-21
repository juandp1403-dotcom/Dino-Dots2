class_name CasaDD2
extends NivelDD2
## Interiores de las casas abiertas: las carpas de Rufina y Harry en la Aldea Raíz y en el Refugio del
## Risco y las tres cuevas del refugio. Solo se entra en las casas abiertas (las de puerta cerrada no tienen
## interior). Cada una tiene su regalo (una vasija o un paquete con algo dentro, una sola vez) y cosas del dibujo
## que se miran: camas de su zona, estantes, el caldero, el telar…
## Una escena por puerta; varias comparten dibujo (generar_niveles.gd, "fondo").

const TEXTO_VASIJA: String = "Hay algo dentro de la vasija…"
const TEXTO_VASIJA_VACIA: String = "Una vasija de barro. Ya está vacía."
const TEXTO_PAQUETE: String = "Un paquete envuelto en piel, atado con una pluma. Es para quien lo encuentre."
const TEXTO_PAQUETE_VACIO: String = "Solo queda la piel que lo envolvía."
## Cosas de cada dibujo: [casilla, texto]. Se miran desde la casilla de al lado.
const COSAS_CARPA_BOSQUE: Array = [
	[Vector2i(4, 5), "Una cama de hojas y musgo. Huele a bosque."],
	[Vector2i(11, 5), "Frascos de hierbas y semillas, cada uno con su dibujito para no confundirlos."],
	[Vector2i(10, 6), "El caldero de Rufina. Huele a sopa de raíces."],
	[Vector2i(9, 3), "Una canasta de bayas y hongos recién recogidos."],
]
const COSAS_ALMACEN: Array = [
	[Vector2i(4, 5), "Una hamaca de lianas. Harry dice que colgado duerme mejor."],
	[Vector2i(10, 5), "Ámbar y frascos de Harry. Mejor no tocar la mercancía."],
	[Vector2i(9, 3), "Una canasta de fruta del bosque."],
	[Vector2i(10, 4), "Una vasija llena de semillas para vender."],
]
const COSAS_CARPA_RISCO: Array = [
	[Vector2i(4, 4), "Una cama de pieles gruesas. Aquí arriba las noches son frías."],
	[Vector2i(10, 4), "Cuencos de barro y un mortero con hierbas machacadas."],
	[Vector2i(12, 6), "Pieles secándose al viento de la montaña."],
	[Vector2i(3, 3), "Una vasija pintada con zigzags rojos."],
]
const COSAS_CUEVA: Array = [
	[Vector2i(4, 4), "Una cama de pieles sobre la roca. Se ve calientita."],
	[Vector2i(10, 4), "Algo hierve en la olla. Huele a raíces y a humo."],
	[Vector2i(12, 6), "Un telar de cuerdas a medio tejer."],
]
const COSAS_CUEVA_PLUMERA: Array = [
	[Vector2i(4, 4), "Una cama grande y dos chiquitas. Hay un pajarito de madera."],
	[Vector2i(10, 5), "Plumas, flechas y un canasto lleno de plumas de colores."],
	[Vector2i(9, 3), "Un nido con huevos. Mejor no tocarlos."],
]
const COSAS_CARPA_RIO: Array = [
	[Vector2i(5, 5), "Esteras de juncos con mantas rojas. Se oye el río por debajo del piso."],
	[Vector2i(10, 4), "Un mortero, hierbas secas y conchas llenas de ungüento."],
	[Vector2i(7, 2), "Una ventana redonda. Por ella se ve pasar el río, despacito."],
	[Vector2i(12, 6), "Canastas de raíces y hierbas de la orilla."],
]
const COSAS_CABANA_REMO: Array = [
	[Vector2i(10, 5), "Una canoa a medio tallar. Huele a madera fresca."],
	[Vector2i(6, 5), "Un fogón de piedras, apagado. Las cenizas aún están tibias."],
	[Vector2i(8, 3), "Remos de hueso con rayitas talladas: una por cada crecida. Hay muchísimas."],
]
const COSAS_TIENDA_DESIERTO: Array = [
	[Vector2i(3, 4), "Esteras de palma con mantas rojas. A la sombra de la lona se duerme fresco."],
	[Vector2i(10, 4), "Un mortero, cuencos y hierbas secas del desierto. Huelen a sol."],
	[Vector2i(5, 2), "Plumas y huesos colgados de los postes. Suenan cuando sopla el viento."],
	[Vector2i(12, 6), "Cántaros de barro. Casi vacíos: el agua no llega."],
]
const COSAS_ALMACEN_DESIERTO: Array = [
	[Vector2i(7, 4), "Frascos de colores, calabazas y redes. Harry lo tiene todo contado."],
	[Vector2i(2, 3), "Cajas de madera con el sello de Harry. Pesan como si dentro hubiera piedras."],
	[Vector2i(11, 6), "Una canasta de dátiles secos. Mejor no tocar la mercancía."],
]
## Por escena: [cosas, casilla del regalo, objeto, bandera, es paquete, luz del fuego (px, o ZERO)].
const CASAS: Dictionary = {
	"aldea_carpa_rufina": [COSAS_CARPA_BOSQUE, Vector2i(5, 3), Objetos.HOJA_CALMANTE, &"casa_aldea_rufina", false, Vector2(176, 100)],
	"aldea_carpa_harry": [COSAS_ALMACEN, Vector2i(5, 3), Objetos.AMBAR, &"casa_aldea_harry", false, Vector2.ZERO],
	"refugio_carpa_rufina": [COSAS_CARPA_RISCO, Vector2i(13, 7), Objetos.UNGUENTO, &"casa_refugio_rufina", false, Vector2.ZERO],
	"refugio_carpa_harry": [COSAS_ALMACEN, Vector2i(5, 3), Objetos.ANTIDOTO, &"casa_refugio_harry", false, Vector2.ZERO],
	"refugio_cueva_1": [COSAS_CUEVA, Vector2i(9, 3), Objetos.SUPERPOCION, &"casa_refugio_cueva_1", true, Vector2(175, 70)],
	"refugio_cueva_2": [COSAS_CUEVA_PLUMERA, Vector2i(12, 6), Objetos.RED_CUERO, &"casa_refugio_cueva_2", true, Vector2.ZERO],
	"refugio_cueva_3": [COSAS_CUEVA, Vector2i(9, 3), Objetos.HIERBA, &"casa_refugio_cueva_3", true, Vector2(175, 70)],
	"puerto_carpa_rufina": [COSAS_CARPA_RIO, Vector2i(5, 3), Objetos.HIERBA, &"casa_puerto_rufina", false, Vector2.ZERO],
	"puerto_carpa_harry": [COSAS_ALMACEN, Vector2i(5, 3), Objetos.SUPERPOCION, &"casa_puerto_harry", false, Vector2.ZERO],
	"puerto_cabana_remo": [COSAS_CABANA_REMO, Vector2i(5, 4), Objetos.RED_CUERO, &"casa_puerto_remo", false, Vector2.ZERO],
	"tres_rios_carpa_rufina": [COSAS_CARPA_RIO, Vector2i(5, 3), Objetos.POCION, &"casa_tres_rios_rufina", false, Vector2.ZERO],
	"tres_rios_carpa_harry": [COSAS_ALMACEN, Vector2i(5, 3), Objetos.RED_CUERO, &"casa_tres_rios_harry", false, Vector2.ZERO],
	"pantano_carpa_rufina": [COSAS_CARPA_RIO, Vector2i(5, 3), Objetos.SUPERPOCION, &"casa_pantano_rufina", false, Vector2.ZERO],
	"pantano_carpa_harry": [COSAS_ALMACEN, Vector2i(5, 3), Objetos.ANTIDOTO, &"casa_pantano_harry", false, Vector2.ZERO],
	"oasis_carpa_rufina": [COSAS_TIENDA_DESIERTO, Vector2i(1, 3), Objetos.SUPERPOCION, &"casa_oasis_rufina", false, Vector2.ZERO],
	"oasis_carpa_harry": [COSAS_ALMACEN_DESIERTO, Vector2i(3, 3), Objetos.AMBAR, &"casa_oasis_harry", false, Vector2.ZERO],
	"forja_carpa_rufina": [COSAS_TIENDA_DESIERTO, Vector2i(1, 3), Objetos.UNGUENTO, &"casa_forja_rufina", false, Vector2.ZERO],
	"forja_carpa_harry": [COSAS_ALMACEN_DESIERTO, Vector2i(3, 3), Objetos.RED_HUESO, &"casa_forja_harry", false, Vector2.ZERO],
}


func _ready() -> void:
	super()
	Sonido.ambiente(&"")   # dentro no se oye el viento
	var casa: Array = CASAS.get(scene_file_path.get_file().get_basename(), [])
	if casa.is_empty():
		return
	for cosa: Array in casa[0]:
		poner_examinable(cosa[0], cosa[1])
	var paquete: bool = casa[4]
	poner_regalo(casa[1], casa[2], casa[3], TEXTO_PAQUETE if paquete else TEXTO_VASIJA,
		TEXTO_PAQUETE_VACIO if paquete else TEXTO_VASIJA_VACIA)
	var atmosfera: AtmosferaNivel = AtmosferaNivel.new()
	atmosfera.sombras_nubes = false
	atmosfera.particulas_activas = false
	add_child(atmosfera)
	atmosfera.configurar(AtmosferaNivel.Bioma.CUEVA, Rect2(Vector2.ZERO, Vector2(240, 160)))
	if casa[5] != Vector2.ZERO:
		atmosfera.agregar_luz_fuego(casa[5], 18.0)


func _zona() -> String:
	var archivo: String = scene_file_path.get_file()
	if archivo.begins_with("oasis_") or archivo.begins_with("forja_"):
		return "desierto"
	if archivo.begins_with("puerto_") or archivo.begins_with("tres_rios_") or archivo.begins_with("pantano_"):
		return "rios"
	return "bosque"


## Las casas del Refugio están en la ladera.
func _escenario_combate() -> String:
	var archivo: String = scene_file_path.get_file()
	if archivo.begins_with("oasis_"):
		return "dunas"
	if archivo.begins_with("forja_"):
		return "oxido"
	if archivo.begins_with("puerto_") or archivo.begins_with("tres_rios_"):
		return "rio"
	if archivo.begins_with("pantano_"):
		return "pantano"
	return "risco" if archivo.begins_with("refugio_") else "bosque"
