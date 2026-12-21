class_name MapaMundo
extends RefCounted
## El Mapa que da la madre (historia.md, capítulo 1, escena 5; mundo.md 7): todo el territorio visto desde lo
## alto, como el mapa de la región de Rojo Fuego. Cada lugar tiene su tipo (los pueblos se ven más grandes que
## las rutas; los santuarios de los legendarios, con una estrella), su región, su sitio en el dibujo
## (`assets/sprites/ui/mapa_mundo.png`, 240×160), los mapas del juego que abarca y lo que cuenta la madre de él.
## Al volar (Vuelo) se llega al primero de sus mapas, en su punto `Inicio` (o en "aterrizaje" si ese punto
## está en el agua); los de "sin_aterrizaje" (una cueva, un río sin orilla) no se pueden elegir.
## `GUIA` dice por dónde seguir según las banderas de la historia.
## Pueblo Espejismo no sale hasta que la madre lo marca (`BANDERA_ESPEJISMO`, tras vencer a Lumbre).

enum Tipo { PUEBLO, RUTA, SANTUARIO }

const BANDERA_ESPEJISMO: StringName = &"mapa_espejismo_marcado"

## id → datos. "escenas": los nombres de archivo de los niveles (sin .tscn) que cuentan como ese lugar.
const LUGARES: Dictionary[StringName, Dictionary] = {
	# --- Tundra
	&"velecium": {"nombre": "Pueblo Velecium", "tipo": Tipo.PUEBLO, "region": "Tundra", "pos": Vector2i(20, 22),
		"escenas": ["velecium", "velecium_cueva", "velecium_tienda"],
		"texto": "Tu pueblo, entre pinos nevados. Aquí vive mamá, en la cueva junto al fuego."},
	&"deshielo": {"nombre": "Campamento del Deshielo", "tipo": Tipo.RUTA, "region": "Tundra", "pos": Vector2i(25, 43),
		"escenas": ["deshielo"],
		"texto": "Tiendas junto al hielo que se derrite. Hierba nevada con dinos del frío."},
	&"barranco": {"nombre": "Barranco Humeante", "tipo": Tipo.RUTA, "region": "Tundra", "pos": Vector2i(43, 60),
		"escenas": ["barranco"],
		"texto": "Grietas que echan humo caliente. Ahí acampan los Tizones de Brasa."},
	&"colmillo": {"nombre": "Colmillo Blanco", "tipo": Tipo.PUEBLO, "region": "Tundra", "pos": Vector2i(58, 42),
		"escenas": ["colmillo_blanco"],
		"texto": "El campamento de la tribu del hielo, alrededor de su hoguera. Lo cuida Nevra."},
	&"glaciar": {"nombre": "Paso del Glaciar", "tipo": Tipo.RUTA, "region": "Tundra", "pos": Vector2i(82, 34),
		"escenas": ["glaciar_1", "glaciar_2", "glaciar_3"], "sin_aterrizaje": true,
		"texto": "Una cueva de hielo azul que cruza la montaña. Al otro lado empieza el bosque."},
	# --- Bosque y ladera
	&"raiz_afueras": {"nombre": "Afueras de Aldea Raíz", "tipo": Tipo.RUTA, "region": "Bosque", "pos": Vector2i(98, 52),
		"escenas": ["raiz_afueras"],
		"texto": "Senderos entre helechos altos. Ya huele a tierra mojada."},
	&"aldea_raiz": {"nombre": "Aldea Raíz", "tipo": Tipo.PUEBLO, "region": "Bosque", "pos": Vector2i(112, 62),
		"escenas": ["aldea_raiz", "aldea_carpa_rufina", "aldea_carpa_harry"],
		"texto": "Casas entre las raíces de árboles enormes. Rufina y Harry tienen carpa aquí."},
	&"gran_arbol": {"nombre": "El Gran Árbol", "tipo": Tipo.RUTA, "region": "Bosque", "pos": Vector2i(128, 46),
		"escenas": ["gran_arbol_copa"],
		"texto": "El árbol más alto del bosque. En su copa espera Olmo."},
	&"risco_sendero": {"nombre": "Sendero del Risco", "tipo": Tipo.RUTA, "region": "Ladera", "pos": Vector2i(147, 40),
		"escenas": ["risco_sendero"],
		"texto": "Un camino de piedra que sube por la ladera. Sopla el viento."},
	&"refugio": {"nombre": "Refugio del Risco", "tipo": Tipo.PUEBLO, "region": "Ladera", "pos": Vector2i(167, 33),
		"escenas": ["refugio_risco", "refugio_carpa_rufina", "refugio_carpa_harry", "refugio_cueva_1", "refugio_cueva_2", "refugio_cueva_3"],
		"texto": "Un pueblo colgado de la roca, con cuevas detrás. Una liana baja al bosque hondo."},
	&"risco_cima": {"nombre": "Lo alto del Risco", "tipo": Tipo.RUTA, "region": "Ladera", "pos": Vector2i(196, 20),
		"escenas": ["risco_cima"],
		"texto": "La cima, donde vuelan las plumas. Allí pelea Aira."},
	&"bosque_hondo": {"nombre": "Bosque Hondo", "tipo": Tipo.RUTA, "region": "Bosque", "pos": Vector2i(181, 78),
		"escenas": ["bosque_hondo_1", "bosque_hondo_2"],
		"texto": "Selva cerrada y niebla. Al fondo, el río baja hacia el puerto."},
	# --- Ríos
	&"puerto_junco": {"nombre": "Puerto Junco", "tipo": Tipo.PUEBLO, "region": "Ríos", "pos": Vector2i(150, 90),
		"escenas": ["puerto_junco", "puerto_carpa_rufina", "puerto_carpa_harry", "puerto_cabana_remo"],
		"texto": "Muelles de juncos sobre el río. Don Cambalache cambia dinos y el Abuelo Remo regala uno."},
	&"tres_rios": {"nombre": "Aldea Tres Ríos", "tipo": Tipo.PUEBLO, "region": "Ríos", "pos": Vector2i(140, 104),
		"escenas": ["aldea_tres_rios", "tres_rios_carpa_rufina", "tres_rios_carpa_harry"],
		"texto": "Donde se juntan tres ríos. Caudal enseña a montar un dino de Agua."},
	&"rio_grande": {"nombre": "Río Grande", "tipo": Tipo.RUTA, "region": "Ríos", "pos": Vector2i(135, 115),
		"escenas": ["rio_grande", "boca_gran_lago"], "sin_aterrizaje": true,
		"texto": "Un río ancho con balsas e islas. Solo se cruza montado en un dino de Agua."},
	&"pantano": {"nombre": "Pantano Relámpago", "tipo": Tipo.PUEBLO, "region": "Ríos", "pos": Vector2i(127, 127),
		"escenas": ["pantano_relampago", "pantano_carpa_rufina", "pantano_carpa_harry"], "aterrizaje": &"JuntoRufina",
		"texto": "Cabañas sobre las raíces del manglar, con tormenta. Se llega solo por agua. Centella."},
	# --- Desierto
	&"dunas": {"nombre": "Dunas Blancas", "tipo": Tipo.RUTA, "region": "Desierto", "pos": Vector2i(97, 121),
		"escenas": ["dunas_blancas"],
		"texto": "Dunas con viento que no para. La gente mira de reojo a los de fuera."},
	&"oasis": {"nombre": "Oasis Hueso", "tipo": Tipo.PUEBLO, "region": "Desierto", "pos": Vector2i(42, 106),
		"escenas": ["oasis_hueso", "oasis_carpa_rufina", "oasis_carpa_harry"], "aterrizaje": &"JuntoRufina",
		"texto": "Tiendas color arena bajo las costillas de un esqueleto gigante. Ocre guarda el agua."},
	&"canon": {"nombre": "Cañón de los Huesos", "tipo": Tipo.RUTA, "region": "Desierto", "pos": Vector2i(60, 136),
		"escenas": ["canon_huesos"],
		"texto": "Roca roja llena de huesos antiguos. Dicen que ahí se esconden los Buitres."},
	&"forja": {"nombre": "Forja de Obsidiana", "tipo": Tipo.PUEBLO, "region": "Desierto", "pos": Vector2i(103, 145),
		"escenas": ["forja_obsidiana", "forja_carpa_rufina", "forja_carpa_harry"], "aterrizaje": &"JuntoRufina",
		"texto": "Un pueblo excavado en roca negra, con hornos enormes. Óxido trabaja el metal."},
	# --- Volcanes
	&"campos_ceniza": {"nombre": "Campos de Ceniza", "tipo": Tipo.RUTA, "region": "Volcanes", "pos": Vector2i(129, 148),
		"escenas": ["campos_de_ceniza"],
		"texto": "Llanura gris donde llueve ceniza. Todos van camino de las termas."},
	&"termas": {"nombre": "Termas del Vapor", "tipo": Tipo.PUEBLO, "region": "Volcanes", "pos": Vector2i(155, 139),
		"escenas": ["termas_del_vapor"], "aterrizaje": &"JuntoRufina",
		"texto": "Pozas calientes escalonadas, con toldos y hamacas en vez de tiendas."},
	&"fumarolas": {"nombre": "Risco de las Fumarolas", "tipo": Tipo.RUTA, "region": "Volcanes", "pos": Vector2i(175, 120),
		"escenas": ["risco_fumarolas"],
		"texto": "Columnas de vapor que empujan hacia arriba. Desde lo alto se ve Tova."},
	&"ciudad_ceniza": {"nombre": "Ciudad Ceniza", "tipo": Tipo.PUEBLO, "region": "Volcanes", "pos": Vector2i(189, 141),
		"escenas": ["ciudad_ceniza"], "aterrizaje": &"JuntoRufina",
		"texto": "La ciudad más grande del viaje, de piedra volcánica. Lumbre, junto al río de lava."},
	&"tova": {"nombre": "Subida a Tova", "tipo": Tipo.SANTUARIO, "region": "Volcanes", "pos": Vector2i(199, 127),
		"escenas": ["subida_tova", "crater_tova"],
		"texto": "El camino entre lava hasta el cráter del volcán Tova. Algo enorme duerme dentro."},
	&"espejismo": {"nombre": "Pueblo Espejismo", "tipo": Tipo.PUEBLO, "region": "Volcanes", "pos": Vector2i(213, 149),
		"escenas": ["pueblo_espejismo", "camino_alto", "cima_de_las_gemas"], "oculto": true, "sin_aterrizaje": true,
		"texto": "Un pueblo dentro de una cueva de rocas brillantes. Hay que llevar ahí los premios de los líderes."},
	# --- Santuarios de los legendarios
	&"lago_cumbre": {"nombre": "Lago de la Cumbre", "tipo": Tipo.SANTUARIO, "region": "Cumbre", "pos": Vector2i(114, 29),
		"escenas": ["lago_cumbre"], "aterrizaje": &"Aterrizaje", "solo_volando": true, "corona": &"yutyrano",
		"texto": "Un lago helado en la montaña. Solo se llega volando."},
	&"cima_helada": {"nombre": "Cima helada", "tipo": Tipo.SANTUARIO, "region": "Cumbre", "pos": Vector2i(117, 18),
		"escenas": ["cima_helada"],
		"texto": "La montaña que se ve desde todas partes. Nadie ha subido nunca."},
	&"piramide": {"nombre": "Pirámide del Gran Lago", "tipo": Tipo.SANTUARIO, "region": "Ríos", "pos": Vector2i(79, 97),
		"escenas": ["piramide_lago"], "aterrizaje": &"Aterrizaje",
		"texto": "Una pirámide en una isla del Gran Lago. Sus guardianes no dejan pasar."},
	&"bosque_encantado": {"nombre": "Bosque encantado", "tipo": Tipo.SANTUARIO, "region": "Bosque", "pos": Vector2i(220, 106),
		"escenas": ["bosque_encantado"], "aterrizaje": &"Aterrizaje",
		"texto": "Un bosque siempre cubierto de niebla. Su entrada está río arriba."},
}

## Los caminos que unen los lugares, en orden de viaje. Los de agua se dibujan azules; los que solo se hacen
## volando, a trazos.
const CAMINOS: Array[Array] = [
	[&"velecium", &"deshielo"], [&"deshielo", &"barranco"], [&"barranco", &"colmillo"], [&"colmillo", &"glaciar"],
	[&"glaciar", &"raiz_afueras"], [&"raiz_afueras", &"aldea_raiz"], [&"aldea_raiz", &"gran_arbol"],
	[&"gran_arbol", &"risco_sendero"], [&"risco_sendero", &"refugio"], [&"refugio", &"risco_cima"],
	[&"refugio", &"bosque_hondo"], [&"bosque_hondo", &"puerto_junco"], [&"puerto_junco", &"tres_rios"],
	[&"tres_rios", &"rio_grande", "agua"], [&"rio_grande", &"pantano", "agua"], [&"rio_grande", &"piramide", "agua"],
	[&"pantano", &"dunas"], [&"dunas", &"oasis"], [&"oasis", &"canon"], [&"canon", &"forja"],
	[&"forja", &"campos_ceniza"], [&"campos_ceniza", &"termas"], [&"termas", &"fumarolas"],
	[&"fumarolas", &"ciudad_ceniza"], [&"ciudad_ceniza", &"tova"], [&"ciudad_ceniza", &"espejismo"],
	[&"bosque_hondo", &"bosque_encantado", "agua"], [&"lago_cumbre", &"cima_helada", "vuelo"],
]

## Por dónde seguir: la primera bandera que falta dice el objetivo y el lugar que se marca.
const GUIA: Array[Array] = [
	[&"lena_tribu_recibida", "Cruza el Deshielo hasta el Barranco Humeante y para a los Tizones.", &"barranco"],
	[&"lider_nevra_vencida", "Lleva la Leña de la tribu a Colmillo Blanco y vence a Nevra.", &"colmillo"],
	[&"rival_glaciar_hecho", "Atraviesa el Paso del Glaciar hacia el bosque.", &"glaciar"],
	[&"banda_bellota_vencida", "En Aldea Raíz, para a la banda de Bellota.", &"aldea_raiz"],
	[&"lider_olmo_vencido", "Sube a la copa del Gran Árbol y vence a Olmo.", &"gran_arbol"],
	[&"semilla_juntos", "Sube por el Sendero del Risco hasta lo alto y para a Terrón.", &"risco_cima"],
	[&"lider_aira_vencida", "En lo alto del Risco, vence a Aira.", &"risco_cima"],
	[&"semilla_plantada", "Baja por la liana del Refugio al Bosque Hondo y planta la Semilla.", &"bosque_hondo"],
	[&"rival_puerto_hecho", "Sigue el río hasta Puerto Junco.", &"puerto_junco"],
	[&"estruendo_se_fue", "En Aldea Tres Ríos, los Estruendo cierran el río: vence a su banda.", &"tres_rios"],
	[&"lider_caudal_vencido", "Vence a Caudal en la plataforma de Aldea Tres Ríos.", &"tres_rios"],
	[&"pantano_hongos_replantados", "Monta en un dino de Agua y baja por el Río Grande hasta el Pantano Relámpago.", &"pantano"],
	[&"lider_centella_vencida", "Con el pantano iluminado, vence a Centella ante su cabaña.", &"pantano"],
	[&"rival_dunas_hecho", "Sal del pantano por la orilla del sur y cruza las Dunas Blancas.", &"dunas"],
	[&"oasis_alcanzado", "Al sur de las dunas está Oasis Hueso.", &"oasis"],
	[&"oasis_presa_abierta", "Los Buitres cerraron el oasis río arriba: vence a Polvo y Grava en la presa.", &"oasis"],
	[&"lider_ocre_vencida", "Con el agua de vuelta, vence a los guerreros de la Arena y a Ocre.", &"oasis"],
	[&"canon_alcanzado", "Al este del oasis, entre rocas rojas, está el Cañón de los Huesos.", &"canon"],
	[&"buitre_espina_vencida", "Los Buitres guardan los dinos robados al fondo del cañón: vence a Salitre, Cardo y Espina.", &"canon"],
	[&"forja_alcanzada", "Al este del cañón empieza la roca negra: la Forja de Obsidiana.", &"forja"],
	[&"lider_oxido_vencido", "Los hornos de la Forja arden otra vez: vence a los guerreros de la Forja y a Óxido.", &"forja"],
	[&"campos_ceniza_alcanzado", "Más allá de la Forja, el cielo se vuelve gris de ceniza: los Campos de Ceniza.", &"campos_ceniza"],
	[&"termas_alcanzadas", "Todos van a las termas: sigue el camino de ceniza hasta las Termas del Vapor.", &"termas"],
	[&"termas_abiertas", "Los Vapores tapan las pozas de las Termas: vence a Toalla, Rodaja y Bruma en la Gran Terma.", &"termas"],
	[&"risco_alcanzado", "Por la escalera de arriba de las Termas se sube al Risco de las Fumarolas.", &"fumarolas"],
	[&"ciudad_ceniza_alcanzada", "En lo alto del Risco empieza el camino a Ciudad Ceniza.", &"fumarolas"],
	[&"lider_lumbre_vencida", "En Ciudad Ceniza, vence a los guerreros de la Lava y a Lumbre en su terraza.", &"ciudad_ceniza"],
	[&"vuelta_a_casa", "Señales de humo en el norte, sobre la tundra: es mamá. Vuelve a Velecium, a la hoguera.", &"velecium"],
	[&"espejismo_alcanzado", "Lleva los premios de los líderes a Pueblo Espejismo, por la cueva de los cristales de Ciudad Ceniza.", &"espejismo"],
	[&"camino_alto_alcanzado", "En Pueblo Espejismo, el túnel de arriba a la derecha sube al Camino alto.", &"espejismo"],
	[&"cima_gemas_alcanzada", "Sube por el Camino alto, entre los cristales, hasta la cima de las gemas.", &"espejismo"],
	[&"sekita_vencido", "En la cima de las gemas, mira la piedra roja. Algo te espera desde hace miles de años.", &"espejismo"],
]
const GUIA_FIN: String = "Explora a tu ritmo."


static func es_visible(id: StringName) -> bool:
	return not LUGARES[id].get("oculto", false) or EstadoJuego.bandera(BANDERA_ESPEJISMO)


## Los lugares que se ven en el mapa, en orden de viaje.
static func visibles() -> Array[StringName]:
	var salida: Array[StringName] = []
	for id: StringName in LUGARES:
		if es_visible(id):
			salida.append(id)
	return salida


## El lugar al que pertenece un nivel (su ruta o el nombre del archivo), o &"" si no está en el mapa.
static func lugar_de_escena(escena: String) -> StringName:
	var nombre: String = escena.get_file().get_basename()
	for id: StringName in LUGARES:
		if nombre in LUGARES[id]["escenas"]:
			return id
	return &""


## [texto, lugar] del siguiente paso de la historia.
static func objetivo() -> Array:
	for paso: Array in GUIA:
		if not EstadoJuego.bandera(paso[0]):
			return [paso[1], paso[2]]
	return [GUIA_FIN, &""]


## La escena a la que se llega volando: la del primero de sus mapas.
static func escena_de(id: StringName) -> String:
	return "res://scenes/niveles/%s.tscn" % LUGARES[id]["escenas"][0]


static func punto_aterrizaje(id: StringName) -> StringName:
	return LUGARES[id].get("aterrizaje", &"Inicio")


## Si se puede aterrizar ahí: tiene dónde y su mapa ya existe en el juego.
static func se_puede_aterrizar(id: StringName) -> bool:
	return not LUGARES[id].get("sin_aterrizaje", false) and ResourceLoader.exists(escena_de(id))


## Los que solo se alcanzan volando (el Lago de la Cumbre): se puede volar sin haber ido desde que se tiene VOLAR.
static func abierto_por_aire(id: StringName) -> bool:
	return LUGARES[id].get("solo_volando", false) and EstadoJuego.bandera(Vuelo.BANDERA)


## El camino a un legendario (el Yutyrano, por el Lago de la Cumbre) lleva una corona en el Mapa: desde que se
## tiene VOLAR hasta que se atrapa.
static func con_corona(id: StringName) -> bool:
	var legendario: StringName = LUGARES[id].get("corona", &"")
	return legendario != &"" and EstadoJuego.bandera(Vuelo.BANDERA) and not EstadoJuego.bandera(Legendario.bandera_de(legendario))


static func es_pueblo(id: StringName) -> bool:
	return LUGARES[id]["tipo"] == Tipo.PUEBLO
