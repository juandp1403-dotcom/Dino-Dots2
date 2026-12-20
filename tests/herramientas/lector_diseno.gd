class_name LectorDiseno
extends RefCounted
## Lee los documentos de diseño del autor (la fuente de verdad, GDD 0.1):
##   DiseñoDinos.md   → especies: tipos, ataques, total, perfil y nivel de evolución.
##   Diseñoataques.md → ataques: tipo, categoría, PA, potencia, precisión, efecto (texto) y quién los usa.
##   aprendizaje.md   → evoluciones y ataques por nivel.
##   tipos.md         → la tabla de efectividad.
## Lo usan `generar_datos_dd2.gd` (crea los .tres) y las pruebas (comparan los .tres con los documentos),
## así que si el autor cambia un documento, la prueba lo avisa.

const RUTA_DINOS: String = "res://docs/diseno/DiseñoDinos.md"
const RUTA_ATAQUES: String = "res://docs/diseno/Diseñoataques.md"
const RUTA_APRENDIZAJE: String = "res://docs/diseno/aprendizaje.md"
const RUTA_TIPOS: String = "res://docs/diseno/tipos.md"

const TIPOS: Dictionary[String, String] = {
	"normal": "Normal", "fuego": "Fuego", "agua": "Agua", "planta": "Planta", "tierra": "Tierra",
	"hielo": "Hielo", "electrico": "Eléctrico", "volador": "Volador", "lucha": "Lucha", "hierro": "Hierro",
	"dragon": "Dragón",
}
const CATEGORIAS: Dictionary[String, String] = {"dano": "Dano", "estado": "Estado", "curacion": "Curacion"}
## Palabras de cada estadística en los perfiles ("ataque especial" antes que "ataque").
const PALABRAS_STAT: Array = [["ataque especial", "atqe"], ["defensa especial", "defe"], ["ataque", "atq"],
		["defensa", "def"], ["vida", "ps"], ["velocidad", "vel"]]
const NO_SON_DINOS: Array[String] = ["Tipo", "Ataques", "Dinos"]


## "Explosión de almas" → "explosion_de_almas"; "T-Rey" → "t_rey".
static func id_de(nombre: String) -> String:
	var texto: String = nombre.strip_edges().to_lower()
	for par: Array in [["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ü", "u"], ["ñ", "n"]]:
		texto = texto.replace(par[0], par[1])
	return texto.replace("-", "_").replace(" ", "_")


## "hierro" / "Eléctrico" → "Hierro" / "Eléctrico". "" si no es un tipo.
static func tipo_de(texto: String) -> String:
	return TIPOS.get(id_de(texto), "")


static func _leer(ruta: String) -> PackedStringArray:
	var texto: String = FileAccess.get_file_as_string(ruta)
	if texto.is_empty():
		push_error("LectorDiseno: no se pudo leer %s" % ruta)
	return texto.replace("\r", "").split("\n")


## Especies de DiseñoDinos.md, en el orden del documento:
## [{nombre, id, tipos:[...], ataques:[ids], total, perfil:{stat: categoria}, nivel_evolucion, legendario}]
static func leer_dinos() -> Array[Dictionary]:
	var dinos: Array[Dictionary] = []
	var inicio: RegEx = RegEx.create_from_string("^([A-Za-zÁÉÍÓÚáéíóúÑñ\\-]+): \\S")
	var perfil: RegEx = RegEx.create_from_string(
			"destacar\\S* (.*?),? en normal estar\\S* (.*?),? (?:y )?en bajo estar\\S* (.*?),? estos datos")
	var legendarios: bool = false
	var actual: Dictionary = {}
	for linea: String in _leer(RUTA_DINOS):
		linea = linea.strip_edges()
		if linea == "### Legendarios":
			legendarios = true
		var encontrado: RegExMatch = inicio.search(linea)
		if encontrado != null and encontrado.get_string(1) not in NO_SON_DINOS:
			actual = {"nombre": encontrado.get_string(1), "id": id_de(encontrado.get_string(1)), "tipos": [],
					"ataques": [], "total": 0, "perfil": {}, "nivel_evolucion": 0, "legendario": legendarios}
			dinos.append(actual)
		elif actual.is_empty():
			continue
		elif linea.begins_with("Tipo:"):
			for parte: String in linea.trim_prefix("Tipo:").split(" y "):
				actual["tipos"].append(tipo_de(parte))
		elif linea.begins_with("Ataques:"):
			var lista: String = linea.trim_prefix("Ataques:").strip_edges().trim_suffix(".")
			lista = lista.replace(" y por último ", ", ").replace(" y ", ", ")
			for nombre: String in lista.split(","):
				actual["ataques"].append(id_de(nombre))
		elif linea.begins_with("Sus estadísticas"):
			actual["total"] = RegEx.create_from_string("en total (\\d+)").search(linea).get_string(1).to_int()
			var partes: RegExMatch = perfil.search(linea.to_lower())
			if partes == null:
				push_error("LectorDiseno: no se entiende el perfil de %s" % actual["nombre"])
				continue
			for i: int in 3:
				for stat: String in _stats_en(partes.get_string(i + 1)):
					actual["perfil"][stat] = ["alta", "normal", "baja"][i]
		elif linea.begins_with("Evoluciona al"):
			actual["nivel_evolucion"] = RegEx.create_from_string("(\\d+)").search(linea).get_string(1).to_int()
	return dinos


static func _stats_en(texto: String) -> Array[String]:
	var stats: Array[String] = []
	for par: Array in PALABRAS_STAT:
		if par[0] in texto:
			stats.append(par[1])
			texto = texto.replace(par[0], "")
	return stats


## Ataques de Diseñoataques.md (las tablas por tipo), en el orden del documento:
## [{nombre, id, tipo, categoria, pa, potencia, precision, infalible, emblema, efecto (texto), usuarios:[ids]}]
static func leer_ataques() -> Array[Dictionary]:
	var ataques: Array[Dictionary] = []
	var tipo: String = ""
	var numero: RegEx = RegEx.create_from_string("(\\d+)")
	for linea: String in _leer(RUTA_ATAQUES):
		if linea.begins_with("## "):
			tipo = tipo_de(linea.trim_prefix("## "))
			continue
		if tipo.is_empty() or not linea.begins_with("| **"):
			continue
		var celdas: PackedStringArray = linea.split("|")
		var nombre: String = celdas[1].strip_edges().replace("**", "")
		var pa: RegExMatch = numero.search(celdas[3])
		var potencia: RegExMatch = numero.search(celdas[4])
		var precision: RegExMatch = numero.search(celdas[5])
		var usuarios: Array[String] = []
		for usuario: String in celdas[7].split(","):
			if usuario.strip_edges() not in ["", "—"]:  # "—": solo se aprende por nivel
				usuarios.append(id_de(usuario))
		ataques.append({
			"nombre": nombre, "id": id_de(nombre), "tipo": tipo,
			"categoria": CATEGORIAS.get(id_de(celdas[2]), ""),
			"pa": pa.get_string(1).to_int() if pa else 0,
			"potencia": potencia.get_string(1).to_int() if potencia else 0,
			"precision": precision.get_string(1).to_int() if precision else 100,
			"infalible": "nunca falla" in celdas[5].to_lower(),
			"emblema": "★" in celdas[6],
			"efecto": celdas[6].strip_edges(),
			"usuarios": usuarios,
		})
	return ataques


## aprendizaje.md: {"evoluciones": {id: [id_evolucion, nivel]},
##                  "aprendizaje": {id: [{nivel, id, extra, emblema}]}}
static func leer_aprendizaje() -> Dictionary:
	var evoluciones: Dictionary = {}
	var listas: Dictionary = {}
	var titulo: RegEx = RegEx.create_from_string("^### (.+?) → (.+?) \\(al nivel (\\d+)\\)")
	var fila: RegEx = RegEx.create_from_string("^- \\*\\*(.+?):\\*\\* (.+)$")
	var entrada: RegEx = RegEx.create_from_string("^(\\d+) (.+)$")
	for linea: String in _leer(RUTA_APRENDIZAJE):
		var t: RegExMatch = titulo.search(linea)
		if t != null:
			evoluciones[id_de(t.get_string(1))] = [id_de(t.get_string(2)), t.get_string(3).to_int()]
			continue
		var f: RegExMatch = fila.search(linea)
		if f == null:
			continue
		var texto: String = f.get_string(2)
		var parentesis: int = texto.find("(ya trae")
		if parentesis >= 0:
			texto = texto.substr(0, parentesis)
		var lista: Array[Dictionary] = []
		for parte: String in texto.split("·"):
			var e: RegExMatch = entrada.search(parte.strip_edges())
			if e == null:
				continue
			var nombre: String = e.get_string(2).strip_edges()
			var extra: bool = nombre.begins_with("*")
			nombre = nombre.replace("*", "").strip_edges()
			var emblema: bool = nombre.begins_with("★")
			nombre = nombre.trim_prefix("★").strip_edges()
			lista.append({"nivel": e.get_string(1).to_int(), "id": id_de(nombre), "extra": extra, "emblema": emblema})
		listas[id_de(f.get_string(1))] = lista
	return {"evoluciones": evoluciones, "aprendizaje": listas}


## La tabla de efectividad de tipos.md: {tipo_ataque: {tipo_defensor: multiplicador}} (solo lo distinto de ×1).
static func leer_tabla_tipos() -> Dictionary:
	var tabla: Dictionary = {}
	var columnas: Array[String] = []
	for linea: String in _leer(RUTA_TIPOS):
		if not linea.begins_with("|"):
			columnas.clear()
			continue
		var celdas: PackedStringArray = linea.split("|")
		if "Ataque" in celdas[1] and "Recibe" in celdas[1]:
			columnas.clear()
			for i: int in range(2, celdas.size() - 1):
				columnas.append(tipo_de(celdas[i].replace("*", "")))
			continue
		if columnas.is_empty():
			continue
		var atacante: String = tipo_de(celdas[1].replace("*", ""))
		if atacante.is_empty():
			continue
		var fila: Dictionary = {}
		for i: int in columnas.size():
			var valor: String = celdas[i + 2].replace("*", "").strip_edges()
			match valor:
				"2", "×2":
					fila[columnas[i]] = 2.0
				"½", "×½", "0.5":
					fila[columnas[i]] = 0.5
				"0", "×0":
					fila[columnas[i]] = 0.0
		tabla[atacante] = fila
	return tabla
