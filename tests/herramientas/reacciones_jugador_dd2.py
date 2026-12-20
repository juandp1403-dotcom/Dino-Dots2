"""Reacciones del protagonista en el mapa, desde los dibujos de Gemini del autor (fondo magenta, 4 figuras en fila,
rótulos debajo) en `arte/jugador/reacciones/`:

    python tests/herramientas/reacciones_jugador_dd2.py [--vista carpeta]

- `<jugador|jugadora>_sorpresa.png`: salta de la sorpresa (abajo, arriba, izquierda, derecha): sale un salvaje.
- `<jugador|jugadora>_reto.png`: en guardia (abajo, arriba, izquierda, derecha): un entrenador lo reta.
- `<jugador|jugadora>_victoria.png`: 4 cuadros de la celebración tras vencer a un líder.

Salida: `assets/sprites/personajes/<jugador|jugadora>_reacciones.png`, 4 columnas × 3 filas (sorpresa, reto,
victoria) de cuadros de 24×32 como la hoja de caminar (los pies en la misma línea: el salto lo hace el juego), y
la versión HD (×4) en `assets/sprites_hd/`.

Escala: la guardia de frente mide lo mismo que el jugador quieto en su hoja de caminar (`ALTO_FIGURA`); Gemini
dibujó la sorpresa y la victoria a otro tamaño, así que se corrigen con el ancho de la cabeza medido en cada dibujo
(`CABEZA`, píxeles de la imagen del autor, en la fila más ancha del pelo sin contar brazos ni hombros).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dinos_hd_dd2 as hd  # noqa: E402
from hojas_jugador_dd2 import ALTO_FIGURA, CUADRO  # noqa: E402
from retratos_dd2 import a_mayoria, contorno  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "jugador" / "reacciones"
## Postgame (Hito 35): las mismas poses con la ropa de Espejismo (Gemini repintó los dibujos del autor).
FUENTE_ESPEJISMO = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj espejismo" / "reacciones"
FILAS = ["sorpresa", "reto", "victoria"]
CABEZA = {
    "jugadora": {"sorpresa": 177, "reto": 209, "victoria": 192},
    "jugador": {"sorpresa": 213, "reto": 219, "victoria": 224},
}
CABEZA["jugadora_espejismo"] = CABEZA["jugadora"]
CABEZA["jugador_espejismo"] = CABEZA["jugador"]
E = hd.ESCALA


def figuras(ruta: Path) -> list[np.ndarray]:
    """Las 4 figuras de izquierda a derecha, en RGBA y recortadas (sin rótulos ni sombras)."""
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    fondo = (r - g > 100) & (b - g > 100)
    # La sombra del suelo es magenta oscuro: también es fondo.
    fondo |= (r - g > 40) & (b - g > 40) & (np.abs(r - b) < 40) & (g < 80)
    figura = ndimage.binary_opening(~fondo, iterations=2)
    etiquetas, _ = ndimage.label(figura)
    tamanos = np.bincount(etiquetas.ravel())
    tamanos[0] = 0
    grandes = [i for i in np.argsort(tamanos)[::-1][:4] if tamanos[i] > 0]
    salida = []
    for i in grandes:
        mascara = ndimage.binary_fill_holes(etiquetas == i) & ~fondo
        ys, xs = np.nonzero(mascara)
        caja = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
        rgba = np.dstack([pix[caja], np.where(mascara[caja], 255, 0)]).astype(np.uint8)
        salida.append((xs.min(), rgba))
    return [rgba for _, rgba in sorted(salida, key=lambda t: t[0])]


def colocar(hoja: Image.Image, figura: np.ndarray, columna: int, fila: int, escala: int) -> None:
    ancho_c, alto_c = CUADRO[0] * escala, CUADRO[1] * escala
    imagen = Image.fromarray(figura)
    if imagen.width > ancho_c or imagen.height > alto_c:
        raise SystemExit(f"figura de {imagen.size} no cabe en el cuadro {ancho_c}×{alto_c}")
    # Centrada por su masa (los brazos abiertos o la trenza no la corren de lado); pies en la línea de la hoja.
    centro = ndimage.center_of_mass(figura[..., 3] > 0)[1]
    x = min(max(0, round(ancho_c / 2 - centro)), ancho_c - imagen.width)
    y = (CUADRO[1] - 1) * escala - imagen.height
    hoja.alpha_composite(imagen, (columna * ancho_c + x, fila * alto_c + max(0, y)))


def hojas(personaje: str) -> tuple[Image.Image, Image.Image]:
    fuente = FUENTE_ESPEJISMO if personaje.endswith("_espejismo") else FUENTE
    dibujos = {fila: figuras(fuente / f"{personaje}_{fila}.png") for fila in FILAS}
    # Píxeles del juego por píxel de la imagen del autor, con la guardia de frente como medida.
    base = ALTO_FIGURA / dibujos["reto"][0].shape[0]
    normal = Image.new("RGBA", (CUADRO[0] * 4, CUADRO[1] * 3))
    grande = Image.new("RGBA", (CUADRO[0] * 4 * E, CUADRO[1] * 3 * E))
    for f, fila in enumerate(FILAS):
        factor = base * CABEZA[personaje]["reto"] / CABEZA[personaje][fila]
        for c, figura in enumerate(dibujos[fila]):
            alto = max(1, round(figura.shape[0] * factor))
            colocar(normal, contorno(a_mayoria(figura, alto)), c, f, 1)
            colocar(grande, hd.escalar(figura, alto * E / figura.shape[0]), c, f, E)
    return normal, grande


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    pedidos = [n for n in sys.argv[1:] if n in CABEZA] or list(CABEZA)
    for personaje in pedidos:
        normal, grande = hojas(personaje)
        for carpeta, imagen in (("sprites", normal), ("sprites_hd", grande)):
            ruta = RAIZ / "assets" / carpeta / "personajes" / f"{personaje}_reacciones.png"
            imagen.save(ruta)
            print(ruta.relative_to(RAIZ), imagen.size)
        if vista:
            caminar = Image.open(RAIZ / "assets" / "sprites_hd" / "personajes" / f"{personaje}.png")
            lamina = Image.new("RGBA", (grande.width + caminar.width // 3 + 8, grande.height), (70, 110, 70, 255))
            lamina.alpha_composite(caminar.crop((0, 0, caminar.width // 3, caminar.height // 4)), (0, 0))
            lamina.alpha_composite(grande, (caminar.width // 3 + 8, 0))
            lamina.save(vista / f"{personaje}_reacciones_hd.png")
            normal.resize((normal.width * 5, normal.height * 5), Image.Resampling.NEAREST).save(vista / f"{personaje}_reacciones_x5.png")


if __name__ == "__main__":
    main()
