extends SceneTree
## Herramienta: crea o actualiza los .tres de res://data/ con los documentos del autor (Hito 3):
## DiseñoDinos.md, Diseñoataques.md y aprendizaje.md, leídos con LectorDiseno.
##
## - Ataques: tipo, categoría, PA, potencia, precisión y emblema salen del documento. Los efectos de los
##   ataques nuevos están en EFECTOS (el documento los cuenta en palabras); los de Dino-dots 1 se conservan.
## - Especies: tipos, total, perfil, 4 ataques, evolución y aprendizaje salen de los documentos. Las de
##   Dino-dots 1 conservan su número, nombre, color, sprite y si son iniciales.
## Se puede volver a ejecutar cuando cambien los documentos; `prueba_catalogo.gd` avisa si hace falta.
## Uso: godot --headless --path . -s res://tests/herramientas/generar_datos_dd2.gd

const RUTA_MOVIMIENTOS: String = "res://data/movimientos/%s.tres"
const RUTA_ESPECIES: String = "res://data/especies/%s.tres"
## Las especies nuevas se numeran a partir de aquí, en el orden de DiseñoDinos.md.
const PRIMER_NUMERO_NUEVO: int = 64   # los 63 ya tienen su número de la Dinorecorder

## Color de las cajas provisionales hasta que llegue el arte (Hito 4), según la descripción de cada dino.
const COLORES: Dictionary[String, String] = {
	"t_doom": "#7A7F8C", "uthabite": "#3A3F45", "carnopress": "#6B4A2E", "pyrobeast": "#1C2238",
	"deprax": "#1F3F66", "shastatitan": "#2B4A5E", "xiphaudax": "#5F6B73", "gigactopus": "#5A3F78",
	"styleaf": "#4F6E3A", "lambeaurorus": "#8FC8E0", "diploquake": "#3B4A2A", "mirambique": "#B08850",
	"meganflow": "#B8963A", "tundruthus": "#7A5A40", "angusurus": "#6E6A66", "pterocatcher": "#4FA040",
	"quetzalodon": "#2F7FA8", "phorusrhacos": "#8A6A4A", "titanis": "#5E4A38", "hieratorei": "#7A5530",
	"argelenken": "#202020", "voltardilla": "#4A4A50", "fulgopetauro": "#55555C", "criolophus": "#9FD6F0",
	"glacitaurus": "#C8E4F0", "pachydomo": "#8A5A3A", "stygiferro": "#5A4A44", "minmetal": "#A8AAB0",
	"ankylomaza": "#8C8478", "elasmodraco": "#1E4F7A", "truenolobo": "#6A6A70", "aenoborus": "#E8F0F8",
	"manglespino": "#2E5A3A", "deltaspino": "#A08060", "ferroboa": "#3F7A4A", "tormentoboa": "#5A6068",
	"komodo": "#5E5A3C", "megalania": "#4A5A34", "beipiaosaurus": "#8A6A48",
	"therizinosaurus": "#5A4E44", "jabalodon": "#4A3226", "entherror": "#8A6A4A", "wakaleo": "#A07A2A",
	"thylacoleo": "#C09A48", "yutyrano": "#E8EEF2", "lavasuchus": "#2A2020", "silvatherium": "#4A6A30", "gigantopitlan": "#C0602A",
}


## Efectos de los ataques de Dino-dots 2 (y RompeHuesos, que ahora aturde como dice el documento).
static func efectos() -> Dictionary:
	var rival: String = Movimiento.OBJETIVO_RIVAL
	var usuario: String = Movimiento.OBJETIVO_USUARIO
	return {
		# Normal
		"rugido_titanico": [_etapa(rival, "atq", -1), _etapa(rival, "atqe", -1), _e("prioridad")],
		"enredo": [_e("atrapar", {"turnos": 3, "ps": 3})],
		"ecorracido": [_etapa(usuario, "atq", 1)],
		"aullido_boreal": [_etapa(rival, "atq", -1)],
		"bramido_ancestral": [_etapa(rival, "atq", -1), _etapa(rival, "vel", -1)],
		# Fuego
		"quemador_de_almas": [_prob("quemar", 100), _si("rival_quemado", 120)],
		"embite_solar": [_e("carga", {"sumergido": false}), _prob("quemar", 30)],
		"mandibula_volcanica": [_prob("quemar", 30)],
		"giro_de_lava": [_prob("quemar", 50), _e("no_consecutivo")],
		# Agua
		"zambullida": [_prob("retroceso", 20)],
		"giro_torpedo": [_e("prioridad")],
		"pesca_submarina": [_si("rival_de_tipo", 100, {"tipo": "Agua"})],
		# Planta
		"escudo_hoja": [_etapa(usuario, "def", 2)],
		"puas_vitales": [_e("robo_vida", {"porcentaje": 50})],
		"parallamado": [_prob("paralizar", 30)],
		"cola_latigo": [_e("multigolpe", {"min": 2, "max": 5})],
		"latigo_de_lianas": [_etapa(rival, "vel", -1, 30)],
		"ramoneo": [_e("curar", {"porcentaje": 30})],
		"savia_letal": [_prob("envenenar", 40)],
		# Tierra
		"rompehuesos": [_prob("aturdir", 15), _e("robo_vida", {"porcentaje": 10})],
		"cornada_subterranea": [_e("ignora_defensa"), _etapa(rival, "def", -1, 30)],
		"sismo": [_e("infalible")],
		"grito_de_la_montana": [_etapa(rival, "atq", -1)],
		"patadon_terrestre": [_etapa(rival, "vel", -1, 20)],
		"marea_de_lodo": [_etapa(rival, "prec", -1)],
		"emboscada_de_magma": [_e("carga", {"sumergido": true})],
		"escamas_de_obsidiana": [_etapa(usuario, "def", 1), _etapa(usuario, "defe", 1)],
		"pisoton_colosal": [_prob("aturdir", 20)],
		"bloque_de_piramide": [_prob("retroceso", 20)],
		# Hielo
		"criocontrol": [_prob("congelar", 15)],
		"marfil_helado": [_prob("congelar", 15)],
		"aurora_boreal": [_prob("congelar", 10)],
		"serenata": [_etapa(usuario, "vel", 1), _e("curar", {"porcentaje": 20})],
		"cresta_helada": [_prob("congelar", 10)],
		"aliento_gelido": [_etapa(rival, "vel", -1, 30)],
		"avalancha": [_e("siempre_ultimo"), _si("golpeado_este_turno", 120)],
		"colmillo_de_escarcha": [_prob("congelar", 10), _prob("retroceso", 10), _si("rival_paralizado", 120)],
		"ventisca": [_prob("congelar", 20)],
		"garra_helada": [_prob("congelar", 30)],
		# Eléctrico
		"choque_estatico": [_prob("paralizar", 20)],
		"desgarro_electrico": [_e("multigolpe", {"min": 2, "max": 4}), _prob("paralizar", 10)],
		"sables_relampago": [_e("robo_vida", {"porcentaje": 25}), _prob("paralizar", 20)],
		"octopunzada": [_prob("paralizar", 30)],
		"carga_aleta": [_prob("paralizar", 20)],
		"chispazo": [_e("prioridad"), _prob("paralizar", 10)],
		"rayo_de_tormenta": [_prob("paralizar", 30)],
		"abrazo_voltaico": [_prob("paralizar", 30)],
		"constriccion_de_corriente": [_e("prioridad"), _e("abrazo"), _e("no_consecutivo"), _prob("paralizar", 10)],
		# Volador
		"ventarron": [_etapa(rival, "prec", -1, 20)],
		"aleteo": [],
		"vuelo_bajo": [_e("prioridad")],
		"vuelo_veloz": [_etapa(usuario, "vel", 1)],
		"picotazo": [],
		"emboscada_voladora": [_si("ataca_primero", 100)],
		"ciclon": [_prob("aturdir", 20)],
		"hacha_pico": [_prob("critico_alto", 25)],
		"perforadora": [_e("ignora_defensa")],
		"planeo": [_e("infalible")],
		# Lucha
		"prensa_marina": [_e("ignora_defensa"), _prob("aturdir", 30)],
		"cornada": [_prob("retroceso", 10)],
		"impulso_cerox": [_si("mas_ps_que_rival", 100)],
		"azote_osuno": [_e("multigolpe", {"min": 2, "max": 2}), _e("criticos_si_aturdido")],
		"patada_aviar": [_prob("aturdir", 30)],
		"llave_polar": [_etapa(rival, "vel", -1, 30)],
		"cabezazo": [_prob("aturdir", 30), _e("autodano", {"fraccion": 0.25})],
		"ataque_en_manada": [_e("manada", {"max": 6})],
		"puno_colosal": [],
		"golpes_de_pecho": [_etapa(usuario, "atq", 1), _etapa(usuario, "def", 1)],
		"gran_aplastamiento": [_prob("aturdir", 30), _etapa(usuario, "vel", -1)],
		# Hierro
		"cola_ferroza": [_etapa(rival, "def", -1, 30)],
		"contraplaca": [_e("siempre_ultimo"), _e("devolver_dano", {"multiplicador": 2})],
		"hachazo": [_prob("critico_alto", 25)],
		"garras_de_oro": [_e("robo_vida", {"porcentaje": 25})],
		"cupula_de_hierro": [_prob("aturdir", 30), _e("autodano", {"fraccion": 0.25})],
		"blindaje": [_etapa(usuario, "def", 1)],
		"maza_de_hierro": [_prob("aturdir", 30)],
		"constrictor_de_acero": [_e("atrapar", {"turnos": 3, "ps": 5})],
		# Dragón
		"tornado_dragon": [_prob("retroceso", 20)],
		"furia_abisal": [_si("menos_mitad_ps", 120)],
		"aliento_ancestral": [_etapa(rival, "atq", -1, 20)],
		"despertar_ancestral": [_etapa(usuario, "vel", 1), _etapa(usuario, "def", 1)],
		"alquitran": [_etapa(rival, "vel", -1)],
		# Dinos de las rutas legendarias (2026-12-16)
		"mordida_toxica": [_prob("envenenar", 30)],
		"escarbar": [_e("curar", {"porcentaje": 35})],
		"fauces_de_dragon": [_prob("envenenar", 30)],
		"guadanas_de_dragon": [_e("recarga")],
		"emboscada": [_e("potencia_por_vida", {"porcentaje": 15})],
		"dentellada_draconica": [_e("robo_vida", {"porcentaje": 45}), _etapa(rival, "def", -1, 20)],
		"descarga_de_plumas": [_etapa(usuario, "vel", 1, 30)],
		"garras_de_tormenta": [_prob("paralizar", 20)],
		"embite_porcino": [_prob("quemar", 20), _etapa(usuario, "atqe", 1)],
		"mordida_del_infierno": [_e("robo_vida", {"porcentaje": 60}), _etapa(rival, "def", -1)],
		"llave_de_garras": [_prob("aturdir", 20)],
		"grito_terrible": [_etapa(rival, "atq", -1), _etapa(rival, "atqe", -1), _etapa(rival, "vel", -1)],
		"ira_del_rey": [_e("nunca_poco_eficaz")],
	}


static func _e(nombre: String, datos: Dictionary = {}) -> Dictionary:
	var efecto: Dictionary = {"efecto": nombre}
	efecto.merge(datos)
	return efecto


static func _prob(nombre: String, prob: int) -> Dictionary:
	return _e(nombre, {"prob": prob})


static func _etapa(objetivo: String, stat: String, cambio: int, prob: int = 100) -> Dictionary:
	return _e("etapa", {"objetivo": objetivo, "stat": stat, "cambio": cambio, "prob": prob})


static func _si(condicion: String, potencia: int, datos: Dictionary = {}) -> Dictionary:
	var efecto: Dictionary = _e("potencia_si", {"condicion": condicion, "potencia": potencia})
	efecto.merge(datos)
	return efecto


func _initialize() -> void:
	var errores: int = 0
	var tabla_efectos: Dictionary = efectos()
	var nuevos_movimientos: int = 0
	for datos: Dictionary in LectorDiseno.leer_ataques():
		var ruta: String = RUTA_MOVIMIENTOS % datos["id"]
		var existe: bool = ResourceLoader.exists(ruta)
		var mov: Movimiento = load(ruta) if existe else Movimiento.new()
		if not existe:
			nuevos_movimientos += 1
			mov.id = StringName(datos["id"])
			mov.nombre = datos["nombre"]
			if not tabla_efectos.has(datos["id"]):
				push_error("Faltan los efectos de %s" % datos["id"])
				errores += 1
		mov.tipo = datos["tipo"]
		mov.categoria = datos["categoria"]
		# Las curas guardan su porcentaje en el efecto "curar", no en la potencia.
		mov.potencia = 0 if datos["categoria"] == Movimiento.CATEGORIA_CURACION else datos["potencia"]
		mov.pa_max = datos["pa"]
		mov.precision = datos["precision"]
		mov.emblema = datos["emblema"]
		if tabla_efectos.has(datos["id"]):
			var lista: Array[Dictionary] = []
			lista.assign(tabla_efectos[datos["id"]])
			mov.efectos = lista
		errores += _guardar(mov, ruta)

	var lectura: Dictionary = LectorDiseno.leer_aprendizaje()
	var dinos: Array[Dictionary] = LectorDiseno.leer_dinos()
	var numero: int = PRIMER_NUMERO_NUEVO
	for datos: Dictionary in dinos:
		var ruta: String = RUTA_ESPECIES % datos["id"]
		var existe: bool = ResourceLoader.exists(ruta)
		var esp: DinoEspecie = load(ruta) if existe else DinoEspecie.new()
		if not existe:
			esp.id = StringName(datos["id"])
			esp.nombre = datos["nombre"]
			esp.numero = numero
			numero += 1
			esp.color_principal = Color(COLORES.get(datos["id"], "#808080"))
		var tipos: Array = datos["tipos"]
		if not tipos.is_empty():  # Dracobeast e Ictiorey no dicen su tipo: conservan el de Dino-dots 1.
			esp.tipo = tipos[0]
			esp.tipo_secundario = tipos[1] if tipos.size() > 1 else ""
		esp.total_stats = datos["total"]
		var perfil: Dictionary[String, String] = {}
		perfil.assign(datos["perfil"])
		esp.perfil = perfil
		var movs: Array[Movimiento] = []
		for id_mov: String in datos["ataques"]:
			movs.append(load(RUTA_MOVIMIENTOS % id_mov) as Movimiento)
		esp.movimientos = movs
		esp.es_legendario = datos["legendario"]
		var evolucion: Array = lectura["evoluciones"].get(datos["id"], [])
		esp.evoluciona_a = StringName(evolucion[0]) if not evolucion.is_empty() else &""
		esp.nivel_evolucion = evolucion[1] if not evolucion.is_empty() else 0
		var aprende: Array[Dictionary] = []
		for entrada: Dictionary in lectura["aprendizaje"].get(datos["id"], []):
			aprende.append({"nivel": entrada["nivel"], "movimiento": StringName(entrada["id"])})
		esp.aprendizaje = aprende
		errores += _guardar(esp, ruta)

	print("Ataques nuevos: %d · especies: %d (errores: %d)" % [nuevos_movimientos, dinos.size(), errores])
	quit(1 if errores > 0 else 0)


func _guardar(recurso: Resource, ruta: String) -> int:
	var err: Error = ResourceSaver.save(recurso, ruta)
	if err != OK:
		push_error("No se pudo guardar %s (%s)" % [ruta, error_string(err)])
		return 1
	return 0
