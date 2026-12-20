# Dino-dots 2: la evolución inminente

Un RPG de dinosaurios en pixel art, al estilo de los clásicos de Game Boy Advance. Recorre un mundo helado, de ríos,
bosques, desiertos y volcanes. Atrapa y entrena dinos, vence a los líderes de las tribus y descubre qué se esconde
en los cristales que te van entregando.

Secuela de *Dino-dots*. Hecho con [Godot 4.7](https://godotengine.org/).

## Descargar y jugar

1. Entra a **[Releases](../../releases)** y baja `Dino-dots-2.exe` de la última versión.
2. Ábrelo. Es un solo archivo: no hay que instalar nada ni tener otros archivos al lado.

Funciona en Windows 10 y 11 (64 bits). Windows puede avisar de que el programa no está firmado: pulsa
**Más información → Ejecutar de todas formas**.

La partida se guarda sola en `%APPDATA%\Godot\app_userdata\Dino-dots 2\`.

## Controles

| Acción | Teclas |
|---|---|
| Moverse | Flechas o W A S D |
| Aceptar / hablar / examinar | Z, Espacio o Enter |
| Volver / cancelar | X o Retroceso |
| Menú | Esc o Tab |

## La historia

Después del gran invierno, los dinos volvieron a la tierra y las tribus aprendieron a vivir con ellos. Sales de tu
cueva en Velecium, un pueblo de la tundra al que los Tizones le roban la leña. El profesor Farmsworth te da tu
primer dino y una Dinorecorder, el cuaderno donde se dibuja cada dino que ves.

Para seguir adelante tendrás que ganarte el premio de cada tribu. Cada premio lleva una piedra de cristal, y los
líderes notan que esas piedras brillan cada vez más raro…

## Qué hay en el juego

- **63 dinos** de 11 tipos, con evoluciones, y **134 ataques** con estados (quemado, paralizado, congelado,
  envenenado), cambios de estadísticas y ataques de carga.
- **Un mundo abierto de más de 50 mapas** en 7 regiones: la tundra, el bosque, los ríos, el desierto, los volcanes,
  los santuarios y Pueblo Espejismo.
- **8 líderes de tribu**, un rival, cerca de 80 entrenadores y **4 dinos legendarios**, cada uno en su santuario
  haciendo lo suyo (más uno muy escurridizo).
- **Capturas con redes** de distintos tipos. En el combate, un cráneo marca los dinos que ya atrapaste.
- **La Dinorecorder**: cada dino visto queda dibujado a lápiz; al capturarlo, aparecen todos sus datos.
- **5 corrales**, uno por región, para los dinos que no caben en el equipo (6).
- **Montar** en dinos de Agua para cruzar ríos y **volar** entre los lugares visitados.
- **Dos finales**, y un **postgame** con revanchas contra los líderes y el rival, un tutor de ataques y los
  legendarios que faltan.

## Para desarrolladores

### Abrir el proyecto

Abre la carpeta con **Godot 4.7.2** (versión estándar, no .NET). La escena principal es `scenes/ui/titulo.tscn`.

### Crear el .exe

Hace falta la plantilla de exportación de Windows de Godot 4.7.2 (en el editor: *Editor → Administrar plantillas de
exportación*). Luego:

```
godot --headless --path . --export-release "Windows" build/Dino-dots-2.exe
```

El preset "Windows" lleva el juego **dentro** del .exe (`embed_pck`): sale un solo archivo, sin `.pck` aparte.

### Pruebas

El juego tiene 45 pruebas automáticas que lo recorren sin ventana: mapas, combates, capturas, entrenadores, finales
y guardado.

```
bash tests/ejecutar_pruebas.sh                                   # todas (unos 25 minutos)
godot --headless --path . -s res://tests/prueba_combate.gd       # una sola
```

### Estructura

| Carpeta | Qué hay |
|---|---|
| `scenes/`, `scripts/` | El juego: niveles, combate, interfaz, cinemáticas y datos (`scripts/autoload` guarda el estado global). |
| `data/` | Las especies y los ataques en `.tres`, generados desde los documentos de diseño. |
| `assets/` | Sprites (240×160 y su versión HD ×4 en `sprites_hd/`), música, sonidos y la fuente pixel. |
| `tests/` | Las pruebas y, en `tests/herramientas/`, los scripts que generan mapas, datos, sprites y audio. |
| `herramientas/` | Scripts de Python para recortar las imágenes de referencia. |
| `docs/` | `GDD.md` (diseño y decisiones), `PROJECT_CONTEXT.md` (guía técnica) y `diseno/`, los documentos del juego: historia, mundo, personajes, dinos, ataques, tipos, objetos, interfaz y cinemáticas. |

La música y los efectos de sonido se generan por código (`tests/herramientas/generar_musica.py` y
`generar_sonidos.py`).

### Android

Hay presets para un APK de Android (controles táctiles en `scripts/movil/`). Todavía no se publica.
