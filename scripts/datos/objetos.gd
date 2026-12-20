class_name Objetos
extends RefCounted
## Objetos de la mochila (GDD 11.2).

const POCION: StringName = &"pocion"
const SUPERPOCION: StringName = &"superpocion"
## Cura todos los PS (objetos.md). La regala la Aguadora de Oasis Hueso.
const MEGAPOCION: StringName = &"megapocion"
## Restaura los PA de un ataque.
const HIERBA: StringName = &"hierba_med"
## Restaura los PA de todos los ataques (objetos.md). La regala Céfira en el Risco de las Fumarolas y
## Harry la vende desde la quinta medalla.
const RAIZ_VIGOROSA: StringName = &"raiz_vigorosa"
## Curas de estado (objetos.md): cada una quita un estado. Paralizado y envenenado duran hasta curarlos;
## congelado solo existe en combate (allí se usa el Ungüento caliente).
const HOJA_CALMANTE: StringName = &"hoja_calmante"
const UNGUENTO: StringName = &"unguento_caliente"
const ANTIDOTO: StringName = &"antidoto"
## Hace evolucionar a un dino que ya tiene el nivel (objetos.md, GDD 6.2). Solo fuera de combate.
const AMBAR: StringName = &"ambar"
## Redes (objetos.md, Redes; GDD 6.3.1): atrapan dinos salvajes. Cada una más potente que la anterior
## (imagen de referencia del autor, arte/ui/referencias/3.png). Los id son los de antes, por las partidas
## guardadas: red = Red básica (cuero), red_cuero = Red resistente (madera), red_hueso = Red potente
## (piedra), red_metalica = Red de hierro.
const RED: StringName = &"red"
const RED_CUERO: StringName = &"red_cuero"
const RED_HUESO: StringName = &"red_hueso"
const RED_METALICA: StringName = &"red_metalica"
const REDES: Array[StringName] = [RED, RED_CUERO, RED_HUESO, RED_METALICA]
## La Red de hierro no asegura la captura, pero ningún dino (ni un legendario) aguanta más: la
## décima que se le lanza en el mismo combate lo atrapa seguro.
const MAXIMO_REDES_HIERRO: int = 10
## Objetos clave (objetos.md): no se venden ni se gastan; se llevan a alguien. La Leña de la tribu
## la dan los Tizones en el Barranco Humeante y se entrega en Colmillo Blanco.
const LENA_TRIBU: StringName = &"lena_tribu"
## Trofeos de tribu (objetos.md): uno por líder, como las medallas. El del Hielo lo da Nevra.
const COLMILLO_HIELO: StringName = &"colmillo_hielo"
const HOJA_ROBLE: StringName = &"hoja_roble"
const PLUMA_VIENTO: StringName = &"pluma_viento"
const ESCAMA_RIO: StringName = &"escama_rio"
const RAYO_AMBAR: StringName = &"rayo_ambar"
const SOL_ARENA: StringName = &"sol_arena"
const MARTILLO_OBSIDIANA: StringName = &"martillo_obsidiana"
const BRASA_ETERNA: StringName = &"brasa_eterna"
const MAPA: StringName = &"mapa"

## Orden en que se muestran en la mochila.
const ORDEN: Array[StringName] = [POCION, SUPERPOCION, MEGAPOCION, HIERBA, RAIZ_VIGOROSA, HOJA_CALMANTE, UNGUENTO, ANTIDOTO, RED, RED_CUERO, RED_HUESO, RED_METALICA, AMBAR, LENA_TRIBU, COLMILLO_HIELO, HOJA_ROBLE, PLUMA_VIENTO, ESCAMA_RIO, RAYO_AMBAR, SOL_ARENA, MARTILLO_OBSIDIANA, BRASA_ETERNA, MAPA]
## Los que se pueden usar en combate, en el orden de la mochila de combate.
const EN_COMBATE: Array[StringName] = [POCION, SUPERPOCION, MEGAPOCION, HIERBA, RAIZ_VIGOROSA, HOJA_CALMANTE, UNGUENTO, ANTIDOTO, RED, RED_CUERO, RED_HUESO, RED_METALICA]

const DATOS: Dictionary = {
	POCION: {"nombre": "Poción", "cura": Balance.CURA_POCION, "descripcion": "Cura 20 PS."},
	SUPERPOCION: {"nombre": "Superpoción", "cura": Balance.CURA_SUPERPOCION, "descripcion": "Cura 40 PS."},
	MEGAPOCION: {"nombre": "Megapoción", "cura": Balance.CURA_MEGAPOCION, "descripcion": "Agua del oasis en un ánfora sellada. Cura todos los PS."},
	HIERBA: {"nombre": "Hierba Med.", "cura": 0, "descripcion": "Restaura los PA de un ataque."},
	RAIZ_VIGOROSA: {"nombre": "Raíz vigorosa", "cura": 0,
			"descripcion": "Raíz roja y amarga del volcán. Restaura los PA de todos los ataques."},
	HOJA_CALMANTE: {"nombre": "Hoja calmante", "cura": 0, "estado": "paralizado", "articulo": "una",
			"descripcion": "Hoja fresca que relaja los músculos. Cura la parálisis."},
	UNGUENTO: {"nombre": "Ungüento caliente", "cura": 0, "estado": "congelado", "articulo": "un",
			"descripcion": "Grasa tibia con especias. Descongela a un dino en combate."},
	ANTIDOTO: {"nombre": "Antídoto", "cura": 0, "estado": "envenenado", "articulo": "un",
			"descripcion": "Raíces amargas machacadas. Cura el veneno."},
	AMBAR: {"nombre": "Ámbar", "cura": 0, "descripcion": "Hace evolucionar a un dino que ya tiene el nivel."},
	RED: {"nombre": "Red básica", "cura": 0, "red": 1.0, "descripcion": "Red simple de cuero. Atrapa dinos salvajes."},
	RED_CUERO: {"nombre": "Red resistente", "cura": 0, "red": 1.75, "descripcion": "Reforzada con palos. Atrapa mejor que la básica."},
	RED_HUESO: {"nombre": "Red potente", "cura": 0, "red": 2.5, "descripcion": "Con acabados de piedra. Atrapa mucho mejor."},
	RED_METALICA: {"nombre": "Red de hierro", "cura": 0, "red": 4.0, "descripcion": "La más potente. Ningún dino aguanta diez."},
	LENA_TRIBU: {"nombre": "Leña de la tribu", "cura": 0, "clave": true,
			"descripcion": "Leña seca de los Tizones. Para el fuego del campamento de Colmillo Blanco.",
			"al_usar": "Hay que llevarla al campamento de Colmillo Blanco. Allí la esperan."},
	COLMILLO_HIELO: {"nombre": "Colmillo de hielo", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu del Hielo. Nevra lo da a quien la vence en el círculo de hielo. En la base lleva una piedrita roja.",
			"al_usar": "Frío como el lago y duro como Nevra. Lo llevas con orgullo."},
	HOJA_ROBLE: {"nombre": "Hoja de roble", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu del Bosque. Olmo la da a quien lo vence en lo alto del Gran Árbol. En el tallo lleva una piedrita roja.",
			"al_usar": "Huele a tierra mojada. Sin prisa, pero sin parar."},
	PLUMA_VIENTO: {"nombre": "Pluma de viento", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu del Cielo. Aira la da a quien la vence en la repisa más alta del Risco. En el cañón lleva una piedrita roja.",
			"al_usar": "Se mueve sola, como si siempre soplara el viento. Caes bien."},
	ESCAMA_RIO: {"nombre": "Escama de río", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu del Río. Caudal la da a quien lo vence en la plataforma de balsas. En el centro lleva una piedrita roja.",
			"al_usar": "Siempre está mojada, aunque no llueva. Brilla como el agua al sol."},
	RAYO_AMBAR: {"nombre": "Rayo de ámbar", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu de la Tormenta. Centella lo da a quien la vence en el Pantano Relámpago. En el centro lleva una piedrita roja.",
			"al_usar": "Zumba bajito, como una tormenta lejana. Con las otras piedritas, zumba más."},
	SOL_ARENA: {"nombre": "Sol de arena", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu de la Arena. Ocre lo da a quien la vence en Oasis Hueso. En el centro lleva una piedrita roja.",
			"al_usar": "Está tibio, como la arena al atardecer. La piedrita roja late."},
	MARTILLO_OBSIDIANA: {"nombre": "Martillo de obsidiana", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu de la Forja. Óxido lo da a quien lo vence en la Forja de Obsidiana. La piedrita roja va en el mango.",
			"al_usar": "Pesa más de lo que parece. La piedrita roja del mango está caliente, como recién salida del horno."},
	BRASA_ETERNA: {"nombre": "Brasa eterna", "cura": 0, "clave": true,
			"descripcion": "Trofeo de la tribu de la Lava, el último. Lumbre lo da a quien la vence en su terraza sobre el río de lava. La piedrita roja arde dentro.",
			"al_usar": "Nunca se apaga y nunca quema. Con las otras siete piedritas cerca, brilla un poco más."},
	MAPA: {"nombre": "Mapa", "cura": 0, "clave": true,
			"descripcion": "El mapa que te dio mamá, en piel curtida: todo el territorio, sus pueblos y sus rutas. Úsalo para ver dónde estás y por dónde seguir."},
}


static func nombre(id: StringName) -> String:
	return DATOS[id]["nombre"]


## Restaura los PA de un solo ataque (hay que elegir cuál).
static func restaura_pa(id: StringName) -> bool:
	return id == HIERBA


## Restaura los PA de todos los ataques a la vez.
static func restaura_todos_pa(id: StringName) -> bool:
	return id == RAIZ_VIGOROSA


## El estado que cura ("" si no es una cura de estado).
static func cura_estado(id: StringName) -> String:
	return DATOS[id].get("estado", "")


## "un" o "una", para "¡Encontraste un ANTÍDOTO!" (por defecto, "una": poción, red, hierba…).
static func articulo(id: StringName) -> String:
	return DATOS[id].get("articulo", "un" if id == AMBAR else "una")


static func hace_evolucionar(id: StringName) -> bool:
	return id == AMBAR


## Objeto clave: no se usa sobre un dino, no se vende y en la mochila no lleva cantidad.
static func es_clave(id: StringName) -> bool:
	return bool(DATOS[id].get("clave", false))


## Lo que se dice si se intenta usar un objeto clave desde la mochila.
static func texto_al_usar(id: StringName) -> String:
	return DATOS[id].get("al_usar", "Ahora no es momento de usar eso.")


static func es_red(id: StringName) -> bool:
	return id in REDES


## Cuánto multiplica la red la probabilidad de atrapar.
static func multiplicador_red(id: StringName) -> float:
	return float(DATOS[id].get("red", 0.0))


## True si el objeto tendría algún efecto en ese dino.
static func sirve(id: StringName, dino: DinoInstancia) -> bool:
	if dino.esta_debilitado() or es_red(id) or es_clave(id):
		return false
	if hace_evolucionar(id):
		return dino.puede_evolucionar()
	if not cura_estado(id).is_empty():
		return dino.estado == cura_estado(id)   # fuera de combate solo duran parálisis y veneno
	return dino.faltan_pa() if restaura_pa(id) or restaura_todos_pa(id) else dino.ps_actual < dino.ps_max()


static func cura(id: StringName) -> int:
	return DATOS[id]["cura"]


static func descripcion(id: StringName) -> String:
	return DATOS[id]["descripcion"]
