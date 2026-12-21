class_name NivelDD2
extends Nivel
## Base de los mapas de Dino-dots 2 (mundo.md): la música de su zona, los dinos salvajes de la hierba
## alta, los combates contra entrenadores y volver al último sitio donde se curó al perder.
##
## Además de lo de `Nivel`, la escena puede tener:
##   HierbaAlta (TileMapLayer, oculta)  casillas donde salen salvajes (letra `w` en generar_niveles.gd)
## Los salvajes de cada mapa están en `Salvajes.TABLAS[<nombre de la escena>]`.

## El dino de VOLAR dejó al jugador en el mapa (llegó volando) y se fue.
signal aterrizado

const TEXTO_VUELVE_DERROTADO: String = "Tus dinos estaban agotados. Ya descansaron, ¡ten más cuidado!"
const RUTA_RETRATO: String = "res://assets/sprites/personajes/retratos/%s.png"
## La nieve que salta al pisar la hierba alta.
const COLOR_SOPLO: Color = Color("#F4FAFF")
## Los objetos del suelo salen dentro de un cráneo humano (mundo.md 8.3; craneo_suelo_dd2.py).
const RUTA_CRANEO: String = "res://assets/sprites/mapas/objetos/craneo_suelo.png"
## Un cartel de madera que no está en el dibujo del mapa (cartel_madera_dd2: Gemini).
const RUTA_CARTEL: String = "res://assets/sprites/mapas/objetos/cartel_madera.png"
const TEXTO_ENCUENTRA: String = "¡Encontraste %s %s dentro del cráneo!"
const TEXTO_CRANEO_VACIO: String = "Un cráneo muy viejo. Ya está vacío."
const TEXTO_RECIBE: String = "¡Encontraste %s %s!"
## Montar un dino acuático (mundo.md 7: lo enseña Caudal; basta un dino de Agua en el equipo).
const BANDERA_MONTAR: StringName = &"habilidad_montar_acuatico"
const TEXTO_AGUA: String = "El agua es profunda."
const TEXTO_MONTAR: String = "El agua es profunda. ¿Montar a %s?"
const TEXTO_SIN_DINO_AGUA: String = "El agua es profunda. Hace falta un dino de Agua para cruzarla."
const SI_NO_MONTAR: PackedStringArray = ["SÍ", "NO"]
## Sufijo de la tabla de salvajes del agua profunda (Salvajes.TABLAS["<mapa>_agua"]).
const SUFIJO_AGUA: String = "_agua"
## Transparencia de un objeto grande mientras tapa al jugador (la misma de los techos).
const ALFA_OBJETO: float = 0.45

## Para las pruebas: probabilidad de encuentro por paso (%) y el último salvaje que salió.
var prob_encuentro: int = Balance.PROB_ENCUENTRO
var ultimo_salvaje: DinoInstancia = null
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Entrenadores que retan al jugador cuando pasa por delante, como en Pokémon (`vigilar`): Npc → [bandera, alcance].
var vigias: Dictionary[Npc, Array] = {}
## Para las pruebas: el resultado de cada combate contra un entrenador, en orden.
var resultados_entrenadores: Array[int] = []
## Los objetos del dibujo por los que se pasa por detrás (Entidades/Objeto…) y su hoja, para saber si tapan al jugador.
var _objetos: Array[Sprite2D] = []
var _hoja_objetos: Image = null

@onready var hierba_alta: TileMapLayer = get_node_or_null("HierbaAlta") as TileMapLayer
## Casillas de hielo resbaladizo (letra `i`): el jugador patina sobre ellas (Jugador.resbala).
@onready var hielo: TileMapLayer = get_node_or_null("Hielo") as TileMapLayer
## Casillas de agua (letras `a` y `d`): solo se cruzan montado en un dino acuático (Jugador.agua).
@onready var agua: TileMapLayer = get_node_or_null("Agua") as TileMapLayer


func _ready() -> void:
	rng.randomize()
	_fondo_hd()
	super()
	if hielo != null:
		jugador.resbala = en_hielo
		jugador.patinando.connect(_raspar_hielo)
	if agua != null:
		jugador.agua = en_agua
		jugador.agua_pedida.connect(_ofrecer_montar)
		if en_agua(jugador.casilla):
			jugador.montar(false)   # llegó nadando (o se guardó en el agua)
	if EstadoJuego.llega_volando:
		EstadoJuego.llega_volando = false
		_aterrizar()


## Llegando con VOLAR: el dino deja al jugador y se va; entonces avisa (`aterrizado`).
func _aterrizar() -> void:
	await Vuelo.aterrizar(self)
	aterrizado.emit()


## VOLAR desde el menú del equipo (Vuelo): el dino se lleva al jugador al lugar elegido del Mapa.
func volar_a(lugar: StringName) -> void:
	await Vuelo.despegar(self, lugar)


## Si el dibujo del mapa tiene versión HD (assets/sprites_hd/mapas/, 4 píxeles reales por píxel del
## juego), se usa esa: los interiores conservan el detalle del dibujo del autor (pinturas, redes…).
func _fondo_hd() -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo == null or fondo.texture == null or fondo.texture.resource_path.is_empty():
		return
	var hd: Texture2D = TexturaHD.cargar(fondo.texture.resource_path)
	if TexturaHD.escala_de(hd) > 1.0:
		fondo.texture = hd
		TexturaHD.filtrar(fondo)
	# Los techos del primer plano son recortes del mismo dibujo: también en HD (la textura HD mide lo mismo en
	# píxeles del juego, así que su región no cambia).
	var primer_plano: Node = get_node_or_null(^"PrimerPlano")
	if primer_plano != null:
		for techo: Node in primer_plano.get_children():
			if techo is Sprite2D:
				TexturaHD.usar_hd(techo as Sprite2D)
	# Y los objetos por los que se pasa por detrás (antorchas, hamacas, palmeras).
	for objeto: Node in get_node(^"Entidades").get_children():
		if objeto is Sprite2D:
			if String(objeto.name).begins_with("Objeto"):
				_objetos.append(objeto)
				if _hoja_objetos == null:
					_hoja_objetos = (objeto as Sprite2D).texture.get_image()
			TexturaHD.usar_hd(objeto as Sprite2D)


## Quien pasa por detrás de algo grande (una carpa, la copa de un árbol) no se pierde de vista: cuando le tapa casi
## todo el cuerpo, ese objeto se aclara, como los techos.
func _process(delta: float) -> void:
	super(delta)
	if jugador == null:
		return
	for objeto: Sprite2D in _objetos:
		var alfa: float = ALFA_OBJETO if _tapa_al_jugador(objeto) else 1.0
		if objeto.modulate.a != alfa:
			objeto.modulate.a = move_toward(objeto.modulate.a, alfa, delta * 4.0)


func _tapa_al_jugador(objeto: Sprite2D) -> bool:
	if objeto.position.y <= jugador.position.y:
		return false
	var rect: Rect2 = Rect2(objeto.position + objeto.offset, objeto.region_rect.size)
	if not rect.intersects(Rect2(jugador.position - Vector2(6, 16), Vector2(12, 22))):
		return false
	var tapados: int = 0
	for y: int in [-14, -8, -2, 4]:
		for x: int in [-4, 0, 4]:
			var punto: Vector2 = jugador.position + Vector2(x, y)
			if rect.has_point(punto) and _hoja_objetos.get_pixelv(Vector2i(objeto.region_rect.position + punto - rect.position)).a > 0.5:
				tapados += 1
	return tapados >= 8


## El camino más corto a pie entre dos casillas, en pasos (vacío si no lo hay), sin atravesar a nadie.
func ruta_a_pie(desde: Vector2i, hasta: Vector2i) -> Array[Vector2i]:
	var vino: Dictionary[Vector2i, Vector2i] = {desde: Vector2i.ZERO}
	var cola: Array[Vector2i] = [desde]
	while not cola.is_empty() and not vino.has(hasta):
		var c: Vector2i = cola.pop_front()
		for paso: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
			var otra: Vector2i = c + paso
			if not vino.has(otra) and otra != jugador.casilla and jugador.casilla_libre(otra):
				vino[otra] = paso
				cola.append(otra)
	var pasos: Array[Vector2i] = []
	var atras: Vector2i = hasta
	while vino.has(atras) and atras != desde:
		pasos.push_front(vino[atras])
		atras -= vino[atras]
	return pasos


## El mapa cambia de dibujo (vuelve el agua, se encienden los hornos…): también los objetos por los que se pasa por
## detrás, que son recortes suyos (objetos_mapa_dd2.py, VERSIONES).
func cambiar_dibujo(ruta: String) -> void:
	var fondo: Sprite2D = get_node_or_null(^"Fondo") as Sprite2D
	if fondo == null:
		return
	fondo.texture = TexturaHD.cargar(ruta)
	TexturaHD.filtrar(fondo)
	var ruta_objetos: String = ruta.replace(".png", "_objetos.png")
	if not ResourceLoader.exists(ruta_objetos):
		return
	for objeto: Node in get_node(^"Entidades").get_children():
		if objeto is Sprite2D and String(objeto.name).begins_with("Objeto"):
			(objeto as Sprite2D).texture = TexturaHD.cargar(ruta_objetos)


func _zona() -> String:
	return "tundra"


## Fondo de los combates de este mapa (assets/sprites/ui/combate_<escenario>.png).
func _escenario_combate() -> String:
	return "tundra"


## Nombre del mapa para la tabla de salvajes.
func nombre_mapa() -> String:
	return scene_file_path.get_file().get_basename()


func en_hielo(casilla: Vector2i) -> bool:
	return hielo != null and hielo.get_cell_source_id(casilla) != -1


## Escarcha que salta de los pies al patinar.
func _raspar_hielo(casilla: Vector2i) -> void:
	var escarcha: CPUParticles2D = CPUParticles2D.new()
	escarcha.position = Jugador.a_posicion(casilla) + Vector2(0, 7)
	escarcha.z_index = 1
	escarcha.emitting = true
	escarcha.one_shot = true
	escarcha.amount = 4
	escarcha.lifetime = 0.3
	escarcha.explosiveness = 1.0
	escarcha.direction = Vector2(-jugador.direccion)
	escarcha.spread = 40.0
	escarcha.initial_velocity_min = 10.0
	escarcha.initial_velocity_max = 22.0
	escarcha.gravity = Vector2(0, 40)
	escarcha.color = COLOR_SOPLO
	add_child(escarcha)
	get_tree().create_timer(0.5).timeout.connect(escarcha.queue_free)


func en_agua(casilla: Vector2i) -> bool:
	return agua != null and agua.get_cell_source_id(casilla) != -1


## El primer dino de Agua del equipo (o null).
static func dino_de_agua() -> DinoInstancia:
	for dino: DinoInstancia in EstadoJuego.equipo:
		if dino.especie.tipo == "Agua" or dino.especie.tipo_secundario == "Agua":
			return dino
	return null


## Aceptar mirando al agua: con la habilidad de Caudal y un dino de Agua, pregunta si montar.
func _ofrecer_montar() -> void:
	if jugador.bloqueado:
		return
	if not EstadoJuego.bandera(BANDERA_MONTAR):
		jugador.bloqueado = true
		await Dialogo.decir(TEXTO_AGUA)
		jugador.bloqueado = false
		return
	var dino: DinoInstancia = dino_de_agua()
	jugador.bloqueado = true
	if dino == null:
		await Dialogo.decir(TEXTO_SIN_DINO_AGUA)
		jugador.bloqueado = false
		return
	var eleccion: int = await Dialogo.preguntar(TEXTO_MONTAR % dino.nombre_mayusculas(), SI_NO_MONTAR)
	if eleccion == 0 and jugador.casilla_libre_montado(jugador.casilla_de_enfrente()):
		await jugador.montar()
	jugador.bloqueado = false


func en_hierba_alta(casilla: Vector2i) -> bool:
	return hierba_alta != null and hierba_alta.get_cell_source_id(casilla) != -1


func _al_terminar_paso(casilla: Vector2i) -> void:
	super(casilla)
	if await _te_ve_un_entrenador(casilla):
		return
	if not en_hierba_alta(casilla):
		return
	if not en_agua(casilla):
		_soplar_hierba(casilla)
	if jugador.bloqueado or not EstadoJuego.equipo_puede_luchar():
		return
	if rng.randi_range(1, 100) <= prob_encuentro:
		await encuentro_salvaje(casilla)


## Sale un dino de la tabla del parche donde está `casilla`.
func encuentro_salvaje(casilla: Vector2i) -> int:
	var mapa: String = nombre_mapa() + (SUFIJO_AGUA if en_agua(casilla) else "")
	var sorteo: Dictionary = Salvajes.sortear(Salvajes.tabla(mapa, casilla), rng)
	if sorteo.is_empty():
		return -1
	jugador.bloqueado = true
	jugador.mostrar_emote(&"!", 0.5)
	await jugador.sorprenderse()
	var resultado: int = await combate_salvaje(EstadoJuego.crear_dino(sorteo["especie"], sorteo["nivel"]))
	if resultado != MotorCombate.Resultado.DERROTA:
		jugador.bloqueado = false
	return resultado


## Un solo dino, IA azar; se puede huir y lanzar redes (GDD 6.3.2). Al ganar da MONEDAS_SALVAJE.
func combate_salvaje(dino: DinoInstancia) -> int:
	ultimo_salvaje = dino
	var opciones: Dictionary = {
		"salvaje": true,
		"modo_ia": IaRival.MODO_AZAR,
		"escenario": _escenario_combate(),
		"premios_victoria": [{"monedas": Balance.MONEDAS_SALVAJE}],
	}
	var resultado: int = await _combatir([dino] as Array[DinoInstancia], opciones)
	if resultado == MotorCombate.Resultado.DERROTA:
		await volver_a_curarse()
	return resultado


## El entrenador vigila: mientras no lo hayan vencido (`bandera`), si el jugador se pone en línea delante de él,
## a `alcance` casillas o menos y sin nada en medio, se le ve el "!", camina hasta él y lo reta (su `accion`).
func vigilar(npc: Npc, bandera: StringName, alcance: int = Balance.ALCANCE_VISTA_ENTRENADOR) -> void:
	vigias[npc] = [bandera, alcance]


## True si un entrenador vio al jugador en `casilla` y lo retó.
func _te_ve_un_entrenador(casilla: Vector2i) -> bool:
	if jugador.bloqueado or not EstadoJuego.equipo_puede_luchar():
		return false
	for npc: Npc in vigias:
		if not is_instance_valid(npc) or not npc.visible or npc.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		if EstadoJuego.bandera(vigias[npc][0]):
			continue
		var distancia: int = distancia_de_vista(npc, casilla, vigias[npc][1])
		if distancia > 0:
			await _retar_al_verte(npc, distancia)
			return true
	return false


## Casillas entre el entrenador y `casilla` si la tiene a la vista (en su dirección, sin muros ni gente en medio);
## 0 si no la ve.
func distancia_de_vista(npc: Npc, casilla: Vector2i, alcance: int) -> int:
	for paso: int in range(1, alcance + 1):
		var c: Vector2i = npc.casilla + npc.direccion * paso
		if c == casilla:
			return paso
		if not jugador.casilla_libre(c):
			return 0
	return 0


func _retar_al_verte(npc: Npc, distancia: int) -> void:
	jugador.bloqueado = true
	npc.set_meta(&"ya_te_vio", true)
	await npc.mostrar_emote(&"!", 0.7)
	# Se vuelve hacia el entrenador y se pone en guardia mientras llega.
	jugador.colocar(jugador.casilla, -npc.direccion)
	jugador.ponerse_en_guardia()
	var pasos: Array[Vector2i] = []
	for i: int in distancia - 1:
		pasos.append(npc.direccion)
	await npc.seguir_ruta(pasos)
	var llegada: Vector2i = npc.casilla
	if npc.accion.is_valid():
		await npc.accion.call(jugador)
	# Vuelve a su sitio: si se quedara donde llegó podría tapar un paso estrecho (la entrada del escenario del
	# Pantano, una pasarela). Solo si sigue en el nivel y nadie lo movió durante el combate.
	if is_instance_valid(npc) and not pasos.is_empty() and npc.casilla == llegada \
			and not Transicion.ocupada:
		var vuelta: Array[Vector2i] = []
		for paso: Vector2i in pasos:
			vuelta.append(-paso)
		var mirada: Vector2i = npc.direccion
		await npc.seguir_ruta(vuelta)
		npc.mirar(mirada)
	if is_instance_valid(jugador):
		jugador.dejar_reaccion()
		if not Transicion.ocupada:
			jugador.bloqueado = false


## Combate contra un entrenador que se habla con él. `equipo`: [[especie, nivel], …].
## `textos`: "reto" (antes), "vencido" (tras ganarle, antes del premio), "despues" (si se le habla
## otra vez), "gana" (si el jugador pierde), "ultimo" (lo que dice antes de sacar su último dino).
## Devuelve true si el jugador ya le ganó.
## `monedas`: lo que paga; si no se da, 10 × el nivel de su as (Balance.monedas_por_equipo).
## `modo_ia`: cómo elige sus ataques (los líderes, IaRival.MODO_LIDER).
func luchar_entrenador(npc: Npc, bandera: StringName, equipo: Array, textos: Dictionary, monedas: int = -1,
		modo_ia: String = IaRival.MODO_ENTRENADOR) -> bool:
	if EstadoJuego.bandera(bandera):
		await npc.decir(textos.get("despues", "…"))
		return true
	if npc.has_meta(&"ya_te_vio"):  # ya vino caminando con su "!" (vigilar)
		npc.remove_meta(&"ya_te_vio")
	else:
		await npc.mostrar_emote(&"!", 0.6)
	jugador.ponerse_en_guardia()
	await npc.decir(textos.get("reto", "¡Vamos a pelear!"))
	var rivales: Array[DinoInstancia] = []
	for par: Array in equipo:
		rivales.append(EstadoJuego.crear_dino(par[0], par[1]))
	var premios: Array = _lista(textos.get("vencido", []))
	if monedas < 0:
		monedas = Balance.monedas_por_equipo(equipo.map(func(par: Array) -> int: return par[1]))
	premios.append({"monedas": monedas})
	var opciones: Dictionary = {
		"modo_ia": modo_ia,
		"nombre_entrenador": npc.nombre,
		"quien": npc.nombre,
		"escenario": _escenario_combate(),
		"premios_victoria": premios,
		"textos_derrota": _lista(textos.get("gana", [])),
	}
	if textos.has("ultimo") and equipo.size() > 1:
		opciones["textos_entre_dinos"] = {equipo.size() - 1: _lista(textos["ultimo"])}
	var retrato: Texture2D = retrato_de(npc)
	if retrato != null:
		opciones["retrato_entrenador"] = retrato
	var resultado: int = await _combatir(rivales, opciones)
	resultados_entrenadores.append(resultado)
	jugador.dejar_reaccion()
	if resultado == MotorCombate.Resultado.VICTORIA:
		EstadoJuego.poner_bandera(bandera)
		if modo_ia == IaRival.MODO_LIDER:
			await jugador.celebrar()
		return true
	await volver_a_curarse()
	return false


# ------------------------------------------------------------------ POSTGAME

const BANDERA_SEKITA_VENCIDO: StringName = &"sekita_vencido"
const TEXTO_PREMIO_ARRIBA: String = "Lo dejaste allá arriba, ¿verdad? Bien hecho. Hay cosas que pesan más de lo que brillan."
const TEXTO_REVANCHA: String = "¿Revancha? Esta vez, con todo."
const OPCIONES_REVANCHA: PackedStringArray = ["Sí", "No"]
const TEXTO_SIN_REVANCHA: String = "Cuando quieras. Aquí estaré."
const TEXTO_RETO_REVANCHA: String = "¡Con todo, entonces!"


## Historia.md, capítulo 6, escena 5: vencido Sekita, empieza el postgame.
static func postgame() -> bool:
	return EstadoJuego.bandera(BANDERA_SEKITA_VENCIDO)


## La última forma de una especie (evolucionando todas las veces que se pueda).
static func ultima_evolucion(id: StringName) -> StringName:
	var especie: DinoEspecie = Catalogo.obtener_especie(id)
	while especie != null and especie.evoluciona() and Catalogo.existe_especie(especie.evoluciona_a):
		especie = Catalogo.obtener_especie(especie.evoluciona_a)
	return especie.id if especie != null else id


## El equipo de la revancha: el mismo, todo en su última evolución y a nivel 30.
static func equipo_revancha(equipo: Array) -> Array:
	return equipo.map(func(par: Array) -> Array: return [ultima_evolucion(par[0]), Balance.NIVEL_MAXIMO])


## La revancha de un líder ya vencido (`lider` = [bandera, equipo, textos]). Da monedas, no trofeo; se puede
## repetir. Devuelve false si aún no es el postgame o el líder no está vencido (sigue su charla de siempre).
func revancha_lider(npc: Npc, lider: Array) -> bool:
	if not postgame() or not EstadoJuego.bandera(lider[0]):
		return false
	var dicho: StringName = StringName("%s_premio_arriba" % lider[0])
	if not EstadoJuego.bandera(dicho):
		await npc.decir(TEXTO_PREMIO_ARRIBA)
		EstadoJuego.poner_bandera(dicho)
	if await npc.preguntar(TEXTO_REVANCHA, OPCIONES_REVANCHA) != 0:
		await npc.decir(TEXTO_SIN_REVANCHA)
		return true
	var bandera: StringName = StringName("%s_revancha" % lider[0])
	EstadoJuego.poner_bandera(bandera, false)
	var textos: Dictionary = (lider[2] as Dictionary).duplicate()
	textos["reto"] = TEXTO_RETO_REVANCHA
	npc.set_meta(&"ya_te_vio", true)
	await luchar_entrenador(npc, bandera, equipo_revancha(lider[1]), textos, Balance.MONEDAS_LIDER, IaRival.MODO_LIDER)
	return true


static func _lista(valor: Variant) -> Array:
	return (valor as Array).duplicate() if valor is Array else [valor]


## El retrato de combate del NPC, por el nombre de su hoja de caminar.
static func retrato_de(npc: Npc) -> Texture2D:
	if npc.textura == null:
		return null
	var ruta: String = RUTA_RETRATO % npc.textura.resource_path.get_file().get_basename()
	return TexturaHD.cargar(ruta)


## Algo del dibujo del mapa que se mira al pulsar aceptar delante (una cama, un estante, un caldero…).
func poner_examinable(casilla: Vector2i, texto: String) -> Interactuable:
	var cosa: Interactuable = _interactuable_en(casilla, "Cosa_%d_%d" % [casilla.x, casilla.y])
	cosa.accion = func(_j: Node) -> void: await Dialogo.decir(texto)
	return cosa


## Un cartel de madera puesto encima del mapa: se lee al pulsar aceptar delante y tapa su casilla.
func poner_cartel(casilla: Vector2i, texto: String) -> Interactuable:
	var cartel: Interactuable = poner_examinable(casilla, texto)
	cartel.name = "Cartel_%d_%d" % [casilla.x, casilla.y]
	if ResourceLoader.exists(RUTA_CARTEL):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = TexturaHD.cargar(RUTA_CARTEL)
		sprite.centered = false
		sprite.offset = Vector2(-sprite.texture.get_width() / 2.0, 8.0 - sprite.texture.get_height())
		TexturaHD.filtrar(sprite)
		cartel.add_child(sprite)
	return cartel


## Una vasija (o un paquete) del dibujo con un regalo dentro: la primera vez da `objeto` (bandera `bandera`);
## después, solo se mira. `texto`: lo que se ve al abrirla.
func poner_regalo(casilla: Vector2i, objeto: StringName, bandera: StringName, texto: String, texto_vacio: String) -> Interactuable:
	var cosa: Interactuable = _interactuable_en(casilla, "Regalo_%d_%d" % [casilla.x, casilla.y])
	cosa.set_meta(&"objeto", objeto)
	cosa.accion = func(_j: Node) -> void:
		if EstadoJuego.bandera(bandera):
			await Dialogo.decir(texto_vacio)
			return
		await Dialogo.decir(texto)
		EstadoJuego.agregar_objeto(objeto)
		EstadoJuego.poner_bandera(bandera)
		Sonido.efecto(&"objeto")
		await Dialogo.decir(TEXTO_RECIBE % [Objetos.articulo(objeto), Objetos.nombre(objeto).to_upper()])
	return cosa


func _interactuable_en(casilla: Vector2i, nombre: String) -> Interactuable:
	var cosa: Interactuable = Interactuable.new()
	cosa.name = nombre
	cosa.collision_layer = Jugador.CAPA_INTERACTUABLES
	cosa.collision_mask = 0
	cosa.position = Jugador.a_posicion(casilla)
	var forma: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(14, 14)
	forma.shape = rect
	cosa.add_child(forma)
	$Entidades.add_child(cosa)
	return cosa


## Un objeto en el suelo dentro de un cráneo: se recoge al pulsar aceptar delante y no vuelve (`bandera`).
## `dibujado`: el cráneo ya está en el dibujo del mapa (Sala de los cráneos): solo se pone su colisión y,
## vacío, se queda. Si no, se pone el cráneo y desaparece al recogerlo. Devuelve el cráneo (o null).
func poner_craneo(casilla: Vector2i, objeto: StringName, bandera: StringName, dibujado: bool = false) -> Interactuable:
	if EstadoJuego.bandera(bandera) and not dibujado:
		return null
	var craneo: Interactuable = Interactuable.new()
	craneo.name = "Craneo_%d_%d" % [casilla.x, casilla.y]
	craneo.collision_layer = Jugador.CAPA_INTERACTUABLES
	craneo.collision_mask = 0
	craneo.position = Jugador.a_posicion(casilla)
	var forma: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(14, 14)
	forma.shape = rect
	craneo.add_child(forma)
	if not dibujado:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.name = "Sprite"
		sprite.texture = TexturaHD.cargar(RUTA_CRANEO)
		sprite.offset = Vector2(0, -2)
		TexturaHD.filtrar(sprite)
		craneo.add_child(sprite)
	craneo.set_meta(&"objeto", objeto)
	craneo.accion = _recoger_craneo.bind(craneo, objeto, bandera, dibujado)
	$Entidades.add_child(craneo)
	return craneo


func _recoger_craneo(_j: Node, craneo: Interactuable, objeto: StringName, bandera: StringName, dibujado: bool) -> void:
	if EstadoJuego.bandera(bandera):
		await Dialogo.decir(TEXTO_CRANEO_VACIO)
		return
	EstadoJuego.agregar_objeto(objeto)
	EstadoJuego.poner_bandera(bandera)
	Sonido.efecto(&"objeto")
	var sprite: Sprite2D = craneo.get_node_or_null(^"Sprite") as Sprite2D
	if sprite != null:
		var tween: Tween = create_tween()
		tween.tween_property(sprite, "position:y", -6.0, 0.15).set_ease(Tween.EASE_OUT)
		tween.tween_property(sprite, "modulate:a", 0.0, 0.25)
	await Dialogo.decir(TEXTO_ENCUENTRA % [Objetos.articulo(objeto), Objetos.nombre(objeto).to_upper()])
	if not dibujado:
		craneo.queue_free()


## Quien cura al equipo (la madre, Rufina) apunta aquí su sitio: al perder, el jugador vuelve a él.
func apuntar_curacion(punto: StringName) -> void:
	EstadoJuego.lugar_curacion = [scene_file_path, String(punto)]


## Tras perder (la pantalla ya está en negro y las monedas ya se descontaron): el equipo curado, en
## el último sitio donde se curó.
func volver_a_curarse() -> void:
	EstadoJuego.curar_equipo()
	EstadoJuego.vuelve_derrotado = true
	EstadoJuego.punto_entrada = StringName(EstadoJuego.lugar_curacion[1])
	await Transicion.cambiar_escena(EstadoJuego.lugar_curacion[0])


## Si el jugador llega derrotado, quien cura se lo dice (y queda apuntado que ya lo dijo).
func recibir_derrotado(quien: Npc) -> void:
	if not EstadoJuego.vuelve_derrotado:
		return
	EstadoJuego.vuelve_derrotado = false
	jugador.bloqueado = true
	while Transicion.ocupada:
		await get_tree().process_frame
	await quien.decir(TEXTO_VUELVE_DERROTADO)
	jugador.bloqueado = false


## Un soplo de nieve a los pies al pisar la hierba alta.
func _soplar_hierba(casilla: Vector2i) -> void:
	var soplo: CPUParticles2D = CPUParticles2D.new()
	soplo.position = Jugador.a_posicion(casilla) + Vector2(0, 6)
	soplo.z_index = 1
	soplo.emitting = true
	soplo.one_shot = true
	soplo.amount = 6
	soplo.lifetime = 0.35
	soplo.explosiveness = 1.0
	soplo.direction = Vector2.UP
	soplo.spread = 70.0
	soplo.initial_velocity_min = 14.0
	soplo.initial_velocity_max = 26.0
	soplo.gravity = Vector2(0, 60)
	soplo.color = COLOR_SOPLO
	add_child(soplo)
	get_tree().create_timer(0.6).timeout.connect(soplo.queue_free)
