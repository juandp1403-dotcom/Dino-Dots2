class_name NivelLadera
extends NivelBosque
## Base de los mapas del Refugio del Risco (mundo.md 9, mapa 2; historia.md, capítulo 2, escenas 4-6): la ladera
## de la montaña, por encima del bosque. Música del bosque, fondo de combate de la ladera y viento de montaña:
## rachas de polvo ocre y plumas sueltas de los nidos.


func _bioma() -> AtmosferaNivel.Bioma:
	return AtmosferaNivel.Bioma.LADERA


func _escenario_combate() -> String:
	return "risco"
