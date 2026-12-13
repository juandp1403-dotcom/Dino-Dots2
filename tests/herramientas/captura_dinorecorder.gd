extends SceneTree
## Herramienta: capturas de la Dinorecorder (PantallaDinorecorder): una hoja capturada (a color, con
## notas de ejemplo si aún no hay data/dinorecorder.json), una vista (boceto) y una sin ver.
## Uso: godot --path . -s res://tests/herramientas/captura_dinorecorder.gd -- <carpeta_salida>

const NOTAS_DE_EJEMPLO: Dictionary = {
	"t_rey": {"frase": "El rey de los tesos", "altura": "4,0 m", "peso": "7,0 t",
		"habitat": "Bosques templados y llanuras abiertas.",
		"dieta": "Carnívoro: caza a los herbívoros grandes.",
		"biologia": "Su mordida tritura huesos. Marca su territorio con rugidos que se oyen a kilómetros de distancia."},
}

var carpeta: String


func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("hombre", "")
	for id: StringName in [&"t_rey", &"trice", &"veloraz", &"voltardilla", &"glacitaurus"]:
		estado.anotar_visto(id)
	for id: StringName in [&"t_rey", &"veloraz"]:
		estado.anotar_capturado(id)
	var libro: Control = (load("res://scripts/ui/pantalla_dinorecorder.gd") as GDScript).new()
	root.add_child(libro)
	if (libro.get(&"_datos") as Dictionary).is_empty():
		libro.set(&"_datos", NOTAS_DE_EJEMPLO)
	libro.call(&"abrir", 1)
	await _cuadros(6)
	await _captura("01_capturado")
	await _tocar(&"mover_derecha")
	await _cuadros(3)
	await _captura("02_no_visto")
	await _tocar(&"mover_derecha")
	await _cuadros(3)
	await _captura("03_visto_boceto")
	libro.call(&"abrir", 7)
	await _cuadros(3)
	await _captura("04_capturado_sin_notas")
	for numero: int in [37, 40, 55]:
		libro.call(&"abrir", numero)
		await _cuadros(3)
		await _captura("05_hoja_%03d" % numero)
	quit()


func _cuadros(n: int) -> void:
	for i: int in n:
		await process_frame


func _tocar(accion: StringName) -> void:
	var evento: InputEventAction = InputEventAction.new()
	evento.action = accion
	evento.pressed = true
	Input.parse_input_event(evento)
	await process_frame
	await process_frame
	var suelta: InputEventAction = InputEventAction.new()
	suelta.action = accion
	Input.parse_input_event(suelta)
	await process_frame
	await process_frame


func _captura(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var ruta: String = carpeta.path_join(nombre + ".png")
	root.get_texture().get_image().save_png(ruta)
	print("Captura: ", ruta)
