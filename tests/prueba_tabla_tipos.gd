extends PruebaBase
## Dino-dots 2 (Hito 3): la tabla de los 11 tipos es la de tipos.md, se multiplica contra dos tipos,
## ×0 no hace daño, inmunidades a estados, estadística usada por cada tipo (Diseñoataques.md) y etapas (GDD 10.4).


func ejecutar() -> void:
	# --- Efectividad: la de tipos.md, celda por celda ---
	var tabla: Dictionary = LectorDiseno.leer_tabla_tipos()
	comprobar(tabla.size() == Movimiento.TIPOS.size(), "tipos.md tiene las %d filas de ataque" % Movimiento.TIPOS.size())
	for atacante: String in Movimiento.TIPOS:
		for defensor: String in Movimiento.TIPOS:
			if defensor == Movimiento.TIPO_NORMAL:
				continue  # ningún dino es de tipo Normal
			var esperado: float = tabla.get(atacante, {}).get(defensor, 1.0)
			var obtenido: float = TablaTipos.efectividad(atacante, defensor)
			comprobar(is_equal_approx(obtenido, esperado), "%s → %s: ×%s (tipos.md: ×%s)" % [atacante, defensor, obtenido, esperado])

	# --- Tipos combinados ---
	_igual(TablaTipos.efectividad_contra("Hielo", ["Tierra", "Volador"] as Array[String]), 4.0, "Hielo contra Tierra/Volador = ×4")
	_igual(TablaTipos.efectividad_contra("Fuego", ["Agua", "Dragón"] as Array[String]), 0.25, "Fuego contra Agua/Dragón = ×¼")
	_igual(TablaTipos.efectividad_contra("Agua", ["Fuego", "Agua"] as Array[String]), 1.0, "Agua contra Fuego/Agua = ×1")
	_igual(TablaTipos.efectividad_contra("Eléctrico", ["Agua", "Tierra"] as Array[String]), 0.0, "Eléctrico contra Agua/Tierra = ×0")
	_igual(TablaTipos.efectividad_contra("Tierra", ["Fuego"] as Array[String]), 2.0, "Un solo tipo = su casilla")
	comprobar(TablaTipos.no_afecta(0.0) and not TablaTipos.es_poco_eficaz(0.0), "×0 es 'no afecta', no 'poco eficaz'")
	comprobar(TablaTipos.es_poco_eficaz(0.25) and TablaTipos.es_muy_eficaz(4.0), "×¼ poco eficaz y ×4 muy eficaz")
	comprobar(TablaTipos.fuerte_contra("Fuego") == "Planta" and TablaTipos.debil_contra("Fuego") == "Agua", "Fuego: fuerte contra Planta, débil contra Agua")
	comprobar(TablaTipos.fuerte_contra("Normal") == "", "Normal no es fuerte contra nadie")

	# --- Inmunidades (tipos.md) ---
	comprobar(TablaTipos.es_inmune(["Agua", "Fuego"] as Array[String], "quemar"), "Fuego (aunque sea el segundo tipo) no se quema")
	comprobar(TablaTipos.es_inmune(["Hielo"] as Array[String], "congelar"), "Hielo no se congela")
	comprobar(TablaTipos.es_inmune(["Lucha", "Hierro"] as Array[String], "envenenar"), "Hierro no se envenena")
	comprobar(not TablaTipos.es_inmune(["Planta"] as Array[String], "quemar"), "Planta sí se quema")

	# --- Estadística usada por tipo (con NORMALIZAR_ATAQUES) ---
	var catalogo: Node = autoload("Catalogo")
	var stats: Dictionary[String, int] = {"ps": 60, "atq": 50, "def": 40, "atqe": 70, "defe": 30, "vel": 80}
	var luchador: Luchador = Luchador.new(DinoInstancia.crear(catalogo.obtener_especie(&"t_rey"), stats), 0, "PRUEBA")
	comprobar(Balance.NORMALIZAR_ATAQUES, "NORMALIZAR_ATAQUES activo por defecto")
	_igual(TablaTipos.ataque_efectivo("Normal", luchador), (50.0 + 80.0) / 4.0 * 0.02 * 90.0, "Normal usa (Atq + Vel) / 4 × 0.02 de los PS máximos")
	_igual(TablaTipos.defensa_efectiva("Normal", luchador), 40.0, "Normal se defiende con Def")
	_igual(TablaTipos.ataque_efectivo("Fuego", luchador), 70.0, "Fuego usa AtqE")
	_igual(TablaTipos.defensa_efectiva("Fuego", luchador), 30.0, "Fuego se defiende con DefE")
	_igual(TablaTipos.ataque_efectivo("Agua", luchador), (50.0 + 0.25 * 80.0) / 1.25, "Agua usa (Atq + 0.25·Vel) / 1.25")
	_igual(TablaTipos.defensa_efectiva("Agua", luchador), 40.0, "Agua se defiende con Def")
	_igual(TablaTipos.ataque_efectivo("Planta", luchador), (50.0 + 0.5 * 60.0) / 1.5, "Planta usa (Atq + 0.5·PS) / 1.5")
	_igual(TablaTipos.defensa_efectiva("Planta", luchador), 40.0, "Planta se defiende con Def")
	for tipo: String in ["Tierra", "Hielo", "Dragón"]:
		_igual(TablaTipos.ataque_efectivo(tipo, luchador), 60.0, "%s usa (Atq + AtqE) / 2" % tipo)
		_igual(TablaTipos.defensa_efectiva(tipo, luchador), 35.0, "%s se defiende con (Def + DefE) / 2" % tipo)
	_igual(TablaTipos.ataque_efectivo("Eléctrico", luchador), (70.0 + 0.25 * 80.0) / 1.25, "Eléctrico usa (AtqE + 0.25·Vel) / 1.25")
	_igual(TablaTipos.defensa_efectiva("Eléctrico", luchador), 30.0, "Eléctrico se defiende con DefE")
	_igual(TablaTipos.ataque_efectivo("Volador", luchador), (50.0 + 0.5 * 80.0) / 1.5, "Volador usa (Atq + 0.5·Vel) / 1.5")
	_igual(TablaTipos.defensa_efectiva("Volador", luchador), 40.0, "Volador se defiende con Def")
	_igual(TablaTipos.ataque_efectivo("Lucha", luchador), 50.0, "Lucha usa Atq")
	_igual(TablaTipos.defensa_efectiva("Lucha", luchador), 40.0, "Lucha se defiende con Def")
	_igual(TablaTipos.ataque_efectivo("Hierro", luchador), (50.0 + 0.5 * 40.0) / 1.5, "Hierro usa (Atq + 0.5·Def) / 1.5")
	_igual(TablaTipos.defensa_efectiva("Hierro", luchador), 40.0, "Hierro se defiende con Def")

	# --- 10.4 Etapas ---
	var tabla_etapas: Dictionary = {-6: 0.25, -3: 0.4, -2: 0.5, -1: 2.0 / 3.0, 0: 1.0, 1: 1.5, 2: 2.0, 3: 2.5, 6: 4.0}
	for etapa: int in tabla_etapas:
		_igual(Luchador.multiplicador_etapa(etapa), tabla_etapas[etapa], "Multiplicador de la etapa %d" % etapa)
	luchador.etapas["atq"] = 1
	_igual(TablaTipos.ataque_efectivo("Normal", luchador), (75.0 + 80.0) / 4.0 * 0.02 * 90.0, "Atq +1 = ×1.5")
	luchador.etapas["def"] = -2
	_igual(TablaTipos.defensa_efectiva("Normal", luchador), 20.0, "Def −2 = ×0.5")
	_igual(luchador.stat_efectiva("ps"), 60.0, "PS no tiene etapas")

	# --- En combate: ×0 no hace daño y los dos tipos cuentan ---
	_prueba_combate(catalogo)
	await _prueba_panel()


## La tabla que ve el jugador (menú TIPOS): los 11 tipos que atacan y los 10 que reciben, en el orden de
## tipos.md, con cada casilla de TablaTipos y su frase.
func _prueba_panel() -> void:
	var script: GDScript = load("res://scripts/ui/panel_tipos.gd")  # sin el tipo: compilarlo antes que los autoloads lo rompe
	var atacan: Array = script.ATACAN
	var reciben: Array = script.RECIBEN
	comprobar(atacan.size() == 11 and reciben.size() == 10 and "Normal" not in reciben, "La tabla del jugador tiene los 11 tipos que atacan y los 10 que reciben (sin Normal)")
	var todos: bool = true
	for tipo: String in Movimiento.TIPOS:
		todos = todos and tipo in atacan and (tipo == Movimiento.TIPO_NORMAL or tipo in reciben)
	comprobar(todos, "No falta ningún tipo")
	var todos_con_marca: bool = true
	for ataque: String in atacan:
		for recibe: String in reciben:
			todos_con_marca = todos_con_marca and script.MARCAS.has(TablaTipos.efectividad(ataque, recibe))
	comprobar(todos_con_marca, "Cada casilla tiene su marca (×2, ×½, ×0 o nada)")
	comprobar(script.frase("Fuego", "Planta") == "FUEGO contra PLANTA: ¡pega durísimo! ×2", "La frase de una casilla ×2")
	comprobar(script.frase("Eléctrico", "Tierra") == "ELÉCTRICO contra TIERRA: no le hace nada ×0", "La frase de una casilla ×0")
	comprobar(script.frase("Agua", "Lucha") == "AGUA contra LUCHA: normal", "Una casilla ×1 no lleva número")
	# La ficha agrupa lo de cada tipo (tipos.md 2.1).
	var hierro: Dictionary = script.grupos("Hierro")
	comprobar(hierro["recibe"][2.0] == ["Fuego", "Lucha", "Tierra"], "Ficha de Hierro: débil a Fuego, Lucha y Tierra")
	comprobar(hierro["recibe"][0.5] == ["Normal", "Planta", "Hielo", "Volador", "Dragón", "Hierro"], "Ficha de Hierro: resiste lo de tipos.md 2.1")
	comprobar(hierro["ataca"][2.0] == ["Hielo"] and hierro["ataca"][0.0].is_empty(), "Ficha de Hierro: sus ataques ×2 solo contra Hielo")
	comprobar(script.grupos("Volador")["recibe"][0.0] == ["Tierra"], "Ficha de Volador: Tierra no le hace nada")
	comprobar(script.grupos("Eléctrico")["ataca"][0.0] == ["Tierra"], "Ficha de Eléctrico: no afecta a Tierra")
	var normal: Dictionary = script.grupos("Normal")
	comprobar(normal["recibe"][2.0].is_empty() and normal["recibe"][0.5].is_empty() and normal["ataca"][0.5] == ["Hierro"], "Normal solo ataca: su ficha no tiene defensa")
	var panel: Node = script.new()
	root.add_child(panel)
	await process_frame
	panel.mover_cursor(Vector2i(-1, -2))
	comprobar(panel.columna == reciben.size() - 1 and panel.fila == atacan.size() - 1, "El cursor da la vuelta en los bordes")
	comprobar(String(panel._texto.text) == script.frase(atacan[-1], reciben[-1]), "El pergamino dice la casilla del cursor")
	comprobar(panel.vista == script.Vista.FICHA and panel._vista_ficha.visible and not panel._vista_tabla.visible, "Se abre en la ficha")
	panel.cambiar_vista()
	comprobar(panel.vista == script.Vista.TABLA and panel._vista_tabla.visible and not panel._vista_ficha.visible, "Z pasa a la tabla completa")
	panel.resaltar("Agua")
	comprobar(panel.vista == script.Vista.FICHA and atacan[panel.fila] == "Agua", "El tutorial enseña la ficha del tipo que explica")
	panel.free()


func _prueba_combate(catalogo: Node) -> void:
	var stats: Dictionary[String, int] = {"ps": 60, "atq": 50, "def": 40, "atqe": 70, "defe": 30, "vel": 80}
	var voltardilla: DinoInstancia = DinoInstancia.crear(catalogo.obtener_especie(&"voltardilla"), stats)
	var tundruthus: DinoInstancia = DinoInstancia.crear(catalogo.obtener_especie(&"tundruthus"), stats)
	var tierra_hielo: Array[String] = ["Tierra", "Hielo"]
	comprobar(tundruthus.tipos() == tierra_hielo, "Tundruthus es Tierra/Hielo")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var motor: MotorCombate = MotorCombate.new([voltardilla] as Array[DinoInstancia], [tundruthus] as Array[DinoInstancia], {"criticos": false}, rng)
	var mensajes: PackedStringArray = []
	motor.mensaje.connect(func(texto: String) -> void: mensajes.append(texto))
	var ps_antes: int = tundruthus.ps_actual
	# Choque estático (Eléctrico) contra Tierra/Hielo: ×0.
	motor.call(&"_ataque_con_dano", motor.jugador, motor.rival, catalogo.obtener_movimiento(&"choque_estatico"))
	comprobar(tundruthus.ps_actual == ps_antes, "Eléctrico no le hace daño a Tierra/Hielo")
	comprobar(Array(mensajes).any(func(m: String) -> bool: return m.contains("ni cosquillas")), "Mensaje 'No afecta…' (%s)" % [mensajes])
	# Contra los dos tipos: Lanzallamas (Fuego) contra Tierra/Hielo = ×2 × ×1 = ×2.
	var lanzallamas: Movimiento = catalogo.obtener_movimiento(&"lanzallamas")
	var contra_doble: int = motor.calcular_dano_bruto(40, "Fuego", motor.jugador, motor.rival, 1.0)
	var neutro: int = motor.calcular_dano_bruto(40, "Normal", motor.jugador, motor.rival, 1.0)
	comprobar(lanzallamas.tipo == "Fuego" and contra_doble > 0 and neutro > 0, "Daño calculado contra un dino de dos tipos")
	_igual(TablaTipos.efectividad_contra("Fuego", tundruthus.tipos()), 2.0, "Fuego contra Tierra/Hielo = ×2 (Hielo ×2, Tierra ×1)")


func _igual(obtenido: float, esperado: float, mensaje: String) -> void:
	comprobar(is_equal_approx(obtenido, esperado), "%s: %s (esperado %s)" % [mensaje, obtenido, esperado])
