extends PruebaBase
## Hito 3 (Dino-dots 2): el catálogo coincide con los documentos del autor, leídos con LectorDiseno:
##   DiseñoDinos.md   → las 63 especies (tipos, total, perfil, 4 ataques, nivel de evolución, legendarios).
##   Diseñoataques.md → los ataques (tipo, categoría, PA, potencia, precisión, emblema y efectos).
##   aprendizaje.md   → las evoluciones y los ataques por nivel, con sus reglas.
## Si el autor cambia un documento, esta prueba falla hasta que se regeneren los datos
## (tests/herramientas/generar_datos_dd2.gd).

## Palabras del texto del efecto que exige cada efecto de los datos ("a|b": cualquiera de las dos).
const PALABRAS_EFECTO: Dictionary[String, String] = {
	"quemar": "quem", "paralizar": "paraliz", "congelar": "congel", "envenenar": "envenen",
	"atrapar": "atrapado", "aturdir": "aturd", "retroceso": "retroced", "prioridad": "prioridad",
	"robo_vida": "roba", "ignora_defensa": "ignora", "carga": "primer turno", "siempre_ultimo": "al último",
	"critico_alto": "crítico", "recarga": "descansa", "autodano": "1/4", "abrazo": "no le deja moverse",
	"no_consecutivo": "seguid", "potencia_si": "potencia sube a", "devolver_dano": "doble del daño",
	"manada": "un golpe por cada dino", "nunca_poco_eficaz": "nunca es poco eficaz",
	"criticos_si_aturdido": "son críticos", "retroceso_al_fallar": "si falla", "potencia_por_vida": "por la vida", "curar": "cura|recupera",
}
const TOTAL_ESPECIES: int = 63
const TOTAL_LEGENDARIOS: int = 4

var catalogo: Node


func ejecutar() -> void:
	catalogo = autoload("Catalogo")
	if not comprobar(catalogo != null, "El autoload Catalogo no está cargado"):
		return
	var ataques: Array[Dictionary] = LectorDiseno.leer_ataques()
	var dinos: Array[Dictionary] = LectorDiseno.leer_dinos()
	var lectura: Dictionary = LectorDiseno.leer_aprendizaje()
	comprobar(dinos.size() == TOTAL_ESPECIES, "DiseñoDinos.md tiene %d especies (se esperaban %d)" % [dinos.size(), TOTAL_ESPECIES])
	_prueba_ataques(ataques)
	_prueba_especies(dinos, ataques)
	_prueba_aprendizaje(dinos, ataques, lectura)
	_prueba_base_de_datos()
	_prueba_craneos()
	_imprimir()


# --- Ataques ---

func _prueba_ataques(ataques: Array[Dictionary]) -> void:
	var ids_doc: Array[String] = []
	for datos: Dictionary in ataques:
		ids_doc.append(datos["id"])
		var id: String = datos["id"]
		if not comprobar(catalogo.existe_movimiento(StringName(id)), "Falta el ataque '%s'" % id):
			continue
		var mov: Movimiento = catalogo.obtener_movimiento(StringName(id))
		comprobar(mov.nombre == datos["nombre"], "%s: nombre '%s' != '%s'" % [id, mov.nombre, datos["nombre"]])
		comprobar(mov.tipo == datos["tipo"], "%s: tipo %s != %s" % [id, mov.tipo, datos["tipo"]])
		comprobar(mov.categoria == datos["categoria"], "%s: categoría %s != %s" % [id, mov.categoria, datos["categoria"]])
		comprobar(mov.pa_max == datos["pa"], "%s: PA %d != %d" % [id, mov.pa_max, datos["pa"]])
		comprobar(mov.precision == datos["precision"], "%s: precisión %d != %d" % [id, mov.precision, datos["precision"]])
		comprobar(mov.emblema == datos["emblema"], "%s: emblema %s != %s" % [id, mov.emblema, datos["emblema"]])
		comprobar(mov.tiene_efecto(Movimiento.EFECTO_INFALIBLE) == datos["infalible"], "%s: 'nunca falla' no coincide" % id)
		if mov.categoria == Movimiento.CATEGORIA_CURACION:
			# Las curas llevan su porcentaje en el efecto "curar" (Fotosíntesis: "50 (de curación)").
			comprobar(mov.potencia == 0, "%s: una cura no tiene potencia" % id)
			if datos["potencia"] > 0:
				comprobar(int(mov.obtener_efecto(Movimiento.EFECTO_CURAR).get("porcentaje", 0)) == datos["potencia"], "%s: cura %d %%" % [id, datos["potencia"]])
		else:
			comprobar(mov.potencia == datos["potencia"], "%s: potencia %d != %d" % [id, mov.potencia, datos["potencia"]])
		_prueba_efectos(mov, datos["efecto"])
		comprobar(not mov.describir().is_empty() or mov.categoria != Movimiento.CATEGORIA_DANO, "%s: sin descripción" % id)
	# El catálogo tiene los del documento y Forcejeo (reglas generales), nada más.
	var sobran: Array = catalogo.ids_movimientos().filter(func(id: StringName) -> bool: return String(id) not in ids_doc and id != catalogo.ID_FORCEJEO)
	comprobar(sobran.is_empty(), "Ataques que no están en Diseñoataques.md: %s" % [sobran])
	var forcejeo: Movimiento = catalogo.movimiento_forcejeo()
	if comprobar(forcejeo != null, "Forcejeo debe existir"):
		comprobar(forcejeo.tipo == "Normal" and forcejeo.potencia == 20 and forcejeo.pa_max == 0, "Forcejeo: Normal, potencia 20, PA infinitos")
		comprobar(is_equal_approx(float(forcejeo.obtener_efecto(Movimiento.EFECTO_AUTODANO).get("fraccion", 0.0)), 0.25), "Forcejeo: 1/4 del daño")


## Cada efecto de los datos se nombra en el texto del documento, cada "N %" del texto está en
## algún efecto, y los cambios de estadística ("sube"/"baja") coinciden con los efectos de etapa.
func _prueba_efectos(mov: Movimiento, texto: String) -> void:
	var minusculas: String = texto.to_lower()
	for efecto: Dictionary in mov.efectos:
		var nombre: String = efecto.get("efecto", "")
		if nombre == Movimiento.EFECTO_INFALIBLE or nombre == Movimiento.EFECTO_MULTIGOLPE or nombre == Movimiento.EFECTO_ETAPA:
			continue
		if not comprobar(PALABRAS_EFECTO.has(nombre), "%s: efecto desconocido '%s'" % [mov.id, nombre]):
			continue
		comprobar(Array(PALABRAS_EFECTO[nombre].split("|")).any(func(p: String) -> bool: return p in minusculas), "%s: el efecto '%s' no está en el texto del documento" % [mov.id, nombre])
		if nombre == Movimiento.EFECTO_POTENCIA_SI:
			comprobar(("sube a %d" % int(efecto["potencia"])) in minusculas, "%s: potencia condicional %d" % [mov.id, int(efecto["potencia"])])
	var numeros: Array[int] = []
	for efecto: Dictionary in mov.efectos:
		for clave: String in ["prob", "porcentaje"]:
			if efecto.has(clave):
				numeros.append(int(efecto[clave]))
	for encontrado: RegExMatch in RegEx.create_from_string("(?<![\\d.])(\\d+) %").search_all(texto):
		var n: int = encontrado.get_string(1).to_int()
		comprobar(n in numeros, "%s: el %d %% del documento no está en sus efectos %s" % [mov.id, n, mov.efectos])
	var cambia_stats: bool = RegEx.create_from_string("\\b(sube|subir|baja|bajar|bajarle)\\b(?! a \\d)").search(minusculas) != null
	comprobar(cambia_stats == mov.tiene_efecto(Movimiento.EFECTO_ETAPA), "%s: 'sube/baja' del documento y efectos de etapa no coinciden" % mov.id)
	var golpes: Dictionary = mov.obtener_efecto(Movimiento.EFECTO_MULTIGOLPE)
	if not golpes.is_empty() and int(golpes["min"]) != int(golpes["max"]):
		comprobar(("entre %d y %d" % [int(golpes["min"]), int(golpes["max"])]) in minusculas, "%s: golpes %d–%d" % [mov.id, int(golpes["min"]), int(golpes["max"])])


# --- Especies ---

func _prueba_especies(dinos: Array[Dictionary], ataques: Array[Dictionary]) -> void:
	var usuarios: Dictionary = {}
	for datos: Dictionary in ataques:
		usuarios[datos["id"]] = datos["usuarios"]
	var ids_doc: Array[String] = []
	var legendarios: int = 0
	for datos: Dictionary in dinos:
		var id: String = datos["id"]
		ids_doc.append(id)
		if not comprobar(catalogo.existe_especie(StringName(id)), "Falta la especie '%s'" % id):
			continue
		var esp: DinoEspecie = catalogo.obtener_especie(StringName(id))
		comprobar(esp.nombre.to_lower() == datos["nombre"].to_lower(), "%s: nombre '%s' != '%s'" % [id, esp.nombre, datos["nombre"]])
		if not datos["tipos"].is_empty():
			comprobar(esp.tipos() == Array(datos["tipos"], TYPE_STRING, "", null), "%s: tipos %s != %s" % [id, esp.tipos(), datos["tipos"]])
		comprobar(esp.tipo != Movimiento.TIPO_NORMAL and esp.tipo_secundario != Movimiento.TIPO_NORMAL, "%s: ningún dino es de tipo Normal" % id)
		comprobar(esp.tipo != esp.tipo_secundario, "%s: sus dos tipos son iguales" % id)
		comprobar(esp.total_stats == datos["total"], "%s: total %d != %d" % [id, esp.total_stats, datos["total"]])
		comprobar(esp.perfil.size() == 6 and esp.perfil == Dictionary(datos["perfil"], TYPE_STRING, "", null, TYPE_STRING, "", null), "%s: perfil %s != %s" % [id, esp.perfil, datos["perfil"]])
		for categoria: String in ["alta", "baja"]:
			comprobar(not esp.stats_de_categoria(categoria).is_empty(), "%s: no tiene ninguna stat %s" % [id, categoria])
		var movs: Array = esp.movimientos.map(func(m: Movimiento) -> String: return String(m.id) if m else "<null>")
		comprobar(movs == datos["ataques"], "%s: ataques %s != %s" % [id, movs, datos["ataques"]])
		for mov: String in movs:
			comprobar(id in usuarios.get(mov, []), "%s usa %s, pero no está en su columna 'Lo usan'" % [id, mov])
		comprobar(esp.es_legendario == datos["legendario"], "%s: legendario %s" % [id, esp.es_legendario])
		comprobar(esp.nivel_evolucion == datos["nivel_evolucion"], "%s: evoluciona al %d (DiseñoDinos.md dice %d)" % [id, esp.nivel_evolucion, datos["nivel_evolucion"]])
		comprobar(esp.sprite_frente != null or not catalogo.es_de_dino_dots_1(esp), "%s: los de Dino-dots 1 conservan su sprite" % id)
		if esp.es_legendario:
			legendarios += 1
			comprobar(not esp.evoluciona() and esp.aprendizaje.is_empty(), "%s: los legendarios no evolucionan ni aprenden ataques" % id)
			comprobar(esp.total_stats == 600, "%s: un legendario suma 600" % id)
	comprobar(legendarios == TOTAL_LEGENDARIOS, "Hay %d legendarios" % legendarios)
	var sobran: Array = catalogo.ids_especies().filter(func(id: StringName) -> bool: return String(id) not in ids_doc)
	comprobar(sobran.is_empty(), "Especies que no están en DiseñoDinos.md: %s" % [sobran])
	comprobar(catalogo.ids_especies().size() == TOTAL_ESPECIES, "El catálogo tiene %d especies" % catalogo.ids_especies().size())
	# Cada ataque del documento lo usa de verdad cada dino de su columna "Lo usan".
	for mov_id: String in usuarios:
		for usuario: String in usuarios[mov_id]:
			if comprobar(catalogo.existe_especie(StringName(usuario)), "%s: 'Lo usan' nombra a '%s', que no existe" % [mov_id, usuario]):
				var suyos: Array = catalogo.obtener_especie(StringName(usuario)).movimientos.map(func(m: Movimiento) -> String: return String(m.id))
				comprobar(mov_id in suyos, "%s está en la columna 'Lo usan' de %s, pero no entre sus ataques" % [usuario, mov_id])
	# Números únicos del 1 al 63 (la Dinorecorder): cada evolución detrás de su dino, los iniciales
	# primero, luego los legendarios y Elasmodraco el último.
	var numeros: Array[int] = []
	for id: StringName in catalogo.ids_especies():
		numeros.append(catalogo.obtener_especie(id).numero)
	numeros.sort()
	comprobar(numeros == Array(range(1, TOTAL_ESPECIES + 1), TYPE_INT, "", null), "Los números de las especies van del 1 al %d sin repetir" % TOTAL_ESPECIES)
	for id: StringName in catalogo.ids_especies():
		var esp: DinoEspecie = catalogo.obtener_especie(id)
		if catalogo.existe_especie(esp.evoluciona_a):
			comprobar(catalogo.obtener_especie(esp.evoluciona_a).numero == esp.numero + 1, "%s: su evolución va justo detrás en la Dinorecorder" % id)
	comprobar(catalogo.obtener_especie(&"t_rey").numero == 1 and catalogo.obtener_especie(&"elasmodraco").numero == TOTAL_ESPECIES, "Empieza T-Rey y termina Elasmodraco")
	for id: StringName in catalogo.ids_especies():
		if catalogo.obtener_especie(id).es_legendario:
			comprobar(catalogo.obtener_especie(id).numero >= TOTAL_ESPECIES - 4, "%s: los legendarios van al final" % id)
	# El contenido heredado sigue viendo las 15 de Dino-dots 1 (4 Fuego, 4 Agua, 4 Planta, 3 Tierra).
	var por_tipo: Dictionary = {"Fuego": 4, "Agua": 4, "Planta": 4, "Tierra": 3}
	for tipo: String in por_tipo:
		comprobar(catalogo.especies_de_tipo(tipo, true).size() == por_tipo[tipo], "Dino-dots 1 tiene %d de tipo %s" % [por_tipo[tipo], tipo])
	comprobar(catalogo.especies_de_tipo("Fuego").size() > 4, "Con los dinos nuevos hay más de tipo Fuego")


# --- Evoluciones y aprendizaje ---

func _prueba_aprendizaje(dinos: Array[Dictionary], ataques: Array[Dictionary], lectura: Dictionary) -> void:
	var por_id: Dictionary = {}
	for datos: Dictionary in ataques:
		por_id[datos["id"]] = datos
	# Ataques de los legendarios: nunca son extra.
	var de_legendarios: Array[String] = []
	for datos: Dictionary in dinos:
		if datos["legendario"]:
			de_legendarios.append_array(datos["ataques"])
	var evoluciones: Dictionary = lectura["evoluciones"]
	var preevolucion: Dictionary = {}
	for desde: String in evoluciones:
		preevolucion[evoluciones[desde][0]] = desde

	for datos: Dictionary in dinos:
		var id: String = datos["id"]
		if not catalogo.existe_especie(StringName(id)):
			continue
		var esp: DinoEspecie = catalogo.obtener_especie(StringName(id))
		# Evolución: la de aprendizaje.md, al nivel de DiseñoDinos.md.
		if evoluciones.has(id):
			comprobar(esp.evoluciona_a == StringName(evoluciones[id][0]), "%s evoluciona en %s" % [id, evoluciones[id][0]])
			comprobar(esp.nivel_evolucion == evoluciones[id][1], "%s: aprendizaje.md dice nivel %d" % [id, evoluciones[id][1]])
			comprobar(catalogo.existe_especie(esp.evoluciona_a), "%s: su evolución existe" % id)
			comprobar(esp.nivel_evolucion > Balance.NIVEL_MINIMO and esp.nivel_evolucion < Balance.NIVEL_MAXIMO, "%s: nivel de evolución válido" % id)
		else:
			comprobar(not esp.evoluciona(), "%s no evoluciona" % id)
		if datos["legendario"]:
			comprobar(not lectura["aprendizaje"].has(id), "%s: los legendarios no tienen lista de aprendizaje" % id)
			continue
		var lista: Array = lectura["aprendizaje"].get(id, [])
		if not comprobar(not lista.is_empty(), "%s no tiene lista en aprendizaje.md" % id):
			continue
		# Los datos coinciden con el documento.
		var esperado: Array = lista.map(func(e: Dictionary) -> Array: return [e["nivel"], e["id"]])
		var obtenido: Array = esp.aprendizaje.map(func(e: Dictionary) -> Array: return [int(e["nivel"]), String(e["movimiento"])])
		comprobar(obtenido == esperado, "%s: aprendizaje %s != %s" % [id, obtenido, esperado])
		# Reglas de aprendizaje.md.
		var anterior: String = preevolucion.get(id, "")
		var desde_nivel: int = catalogo.obtener_especie(StringName(anterior)).nivel_evolucion if not anterior.is_empty() else Balance.NIVEL_MINIMO
		var niveles: Array = lista.map(func(e: Dictionary) -> int: return e["nivel"])
		var ordenados: Array = niveles.duplicate()
		ordenados.sort()
		comprobar(niveles == ordenados, "%s: los niveles van en orden" % id)
		comprobar(niveles[0] == desde_nivel and niveles.max() <= Balance.NIVEL_MAXIMO, "%s: aprende desde el nivel %d hasta el 30" % [id, desde_nivel])
		if anterior.is_empty():
			comprobar(niveles.count(Balance.NIVEL_MINIMO) == 2, "%s: empieza sabiendo dos ataques" % id)
		if esp.evoluciona():
			comprobar(niveles.max() < esp.nivel_evolucion, "%s: lo aprende todo antes de evolucionar" % id)
		var propios: Array = datos["ataques"]
		var de_antes: Array = catalogo.obtener_especie(StringName(anterior)).aprendizaje.map(func(e: Dictionary) -> String: return String(e["movimiento"])) if not anterior.is_empty() else []
		var extras: int = 0
		for entrada: Dictionary in lista:
			var mov: Dictionary = por_id.get(entrada["id"], {})
			if not comprobar(not mov.is_empty(), "%s aprende '%s', que no está en Diseñoataques.md" % [id, entrada["id"]]):
				continue
			if entrada["extra"]:
				extras += 1
				comprobar(entrada["id"] not in propios, "%s: %s es suyo, no extra" % [id, entrada["id"]])
				comprobar(not mov["emblema"], "%s: el extra %s es un emblema" % [id, entrada["id"]])
				comprobar(mov["potencia"] <= 75, "%s: el extra %s es de los fuertes (%d)" % [id, entrada["id"], mov["potencia"]])
				comprobar(entrada["id"] not in de_legendarios, "%s: el extra %s es de un legendario" % [id, entrada["id"]])
			else:
				comprobar(entrada["id"] in propios, "%s: %s no es suyo y no está marcado como extra" % [id, entrada["id"]])
			if entrada["emblema"]:
				comprobar(mov["emblema"] and not entrada["extra"], "%s: %s lleva ★ en aprendizaje.md pero no es un emblema suyo" % [id, entrada["id"]])
		comprobar(extras == 4, "%s: 4 ataques extra (tiene %d)" % [id, extras])
		# Sabe todos los suyos: los aprende aquí o ya los trae de su forma anterior.
		var aprende: Array = lista.map(func(e: Dictionary) -> String: return e["id"])
		for propio: String in propios:
			comprobar(propio in aprende or propio in de_antes, "%s nunca aprende su ataque %s" % [id, propio])


# --- Base de datos ---

func _prueba_base_de_datos() -> void:
	var sql: String = FileAccess.get_file_as_string("res://despliegue/base_de_datos.sql")
	for id: StringName in catalogo.ids_especies():
		var esp: DinoEspecie = catalogo.obtener_especie(id)
		var segundo: String = "'%s'" % esp.tipo_secundario if not esp.tipo_secundario.is_empty() else "NULL"
		comprobar("(%d, '%s', '%s', %s)" % [esp.numero, esp.nombre, esp.tipo, segundo] in sql, "%s: no está en la base de datos con su número (%d)" % [id, esp.numero])


func _imprimir() -> void:
	print("")
	var ids: Array[StringName] = catalogo.ids_especies()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return catalogo.obtener_especie(a).numero < catalogo.obtener_especie(b).numero)
	for id: StringName in ids:
		var esp: DinoEspecie = catalogo.obtener_especie(id)
		var extra: String = "  → %s (Nv%d)" % [esp.evoluciona_a, esp.nivel_evolucion] if esp.evoluciona() else ("  [legendario]" if esp.es_legendario else "")
		print("%2d %-13s %-17s total %d%s" % [esp.numero, esp.nombre, esp.texto_tipos(), esp.total_stats, extra])
	print("%d especies y %d ataques" % [ids.size(), catalogo.ids_movimientos().size()])
	print("")


## Cada especie tiene el cráneo de su familia para el recuadro del rival (Craneos).
func _prueba_craneos() -> void:
	var sin_craneo: Array[StringName] = []
	for id: StringName in catalogo.ids_especies():
		if not Craneos.FAMILIA.has(id) or Craneos.de(id) == null:
			sin_craneo.append(id)
	comprobar(sin_craneo.is_empty(), "Todas las especies tienen su cráneo de capturado (faltan: %s)" % [sin_craneo])
