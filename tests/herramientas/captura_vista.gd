extends SceneTree
## Herramienta: pone al jugador delante de un entrenador del Deshielo y captura cómo lo ve, viene y lo reta.
## Uso: godot --path . -s res://tests/herramientas/captura_vista.gd -- <carpeta>


func _initialize() -> void:
	var carpeta: String = OS.get_cmdline_user_args()[0]
	await process_frame
	var estado: Node = root.get_node("EstadoJuego")
	estado.nueva_partida("hombre", "")
	estado.dar_dino_inicial(&"t_rey")
	for bandera: String in ["bolsa_abierta", "tutorial_hecho", "redes_tipo_raro"]:
		estado.poner_bandera(StringName(bandera))
	change_scene_to_file("res://scenes/niveles/deshielo.tscn")
	for i: int in 30:
		await process_frame
	for i: int in 60:
		if root.get_node("Dialogo").activo:
			root.get_node("Dialogo").call(&"_avanzar") if root.get_node("Dialogo").has_method(&"_avanzar") else null
		await process_frame
	var nivel: Node = current_scene
	var jugador: Node = nivel.get_node("Entidades/Jugador")
	for npc: Node in nivel.vigias:
		var alcance: int = nivel.vigias[npc][1]
		var lejos: int = 0
		for d: int in range(alcance, 0, -1):
			if nivel.distancia_de_vista(npc, npc.casilla + npc.direccion * d, alcance) == d:
				lejos = d
				break
		if lejos < 2:
			continue
		print("Entrenador ", npc.nombre, " ve a ", lejos)
		jugador.colocar(npc.casilla + npc.direccion * lejos, -npc.direccion)
		await process_frame
		nivel._al_terminar_paso(jugador.casilla)
		for c: int in 6:
			for i: int in 16:
				await process_frame
			root.get_viewport().get_texture().get_image().save_png("%s/vista_%d.png" % [carpeta, c])
		break
	quit()
