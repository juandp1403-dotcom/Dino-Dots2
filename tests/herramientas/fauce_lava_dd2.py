"""La media fauce de lava de Lavasuchus (Emboscada de magma y Giro de lava), a partir del dibujo de Gemini, a la
resolución y con la paleta de las demás piezas de ataque (pintar_ataques.py), para que no desentone con ellas.

    python tests/herramientas/fauce_lava_dd2.py

Entrada: ~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Ataques Lavasuchus/fauce.jpeg (sobre magenta).
Salida:  assets/sprites/ui/ataques/fauce_lava.png, con la bisagra abajo y los colmillos hacia la derecha.
"""
import numpy as np
from pathlib import Path
from PIL import Image
from scipy import ndimage

from pintar_ataques import LAVA, MARFIL, OBSIDIANA, SALIDA, rgb

ORIGEN = Path.home() / "Pictures/Imagenes Dino-dots/Imagenes evolucion/Ataques Lavasuchus/fauce.jpeg"
PALETA = np.array([rgb(c)[:3] for c in OBSIDIANA + LAVA + MARFIL], dtype=float)
ALTO = 78
LLENO = 0.45   # parte de la celda que debe ser figura para que el píxel se pinte

a = np.asarray(Image.open(ORIGEN).convert("RGB")).astype(float)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
figura = ndimage.binary_opening(~((r > 140) & (b > 120) & (g < 0.62 * np.minimum(r, b))), iterations=2)
partes, n = ndimage.label(figura)
figura = partes == 1 + np.argmax(ndimage.sum(figura, partes, range(1, n + 1)))   # sin chispas sueltas
tonos = np.stack([((a - c) ** 2 * (0.3, 0.59, 0.11)).sum(-1) for c in PALETA], -1).argmin(-1)
ys, xs = np.nonzero(figura)
ancho = round((xs.max() - xs.min() + 1) * ALTO / (ys.max() - ys.min() + 1))
cx = np.linspace(xs.min(), xs.max() + 1, ancho + 1).astype(int)
cy = np.linspace(ys.min(), ys.max() + 1, ALTO + 1).astype(int)
img = np.zeros((ALTO + 2, ancho + 2, 4), np.uint8)
for j in range(ALTO):
    for i in range(ancho):
        zona = np.s_[cy[j]:cy[j + 1], cx[i]:cx[i + 1]]
        if figura[zona].mean() >= LLENO:   # el tono que más se repite en la celda
            img[j + 1, i + 1] = (*PALETA[np.bincount(tonos[zona][figura[zona]]).argmax()], 255)
lleno = img[..., 3] > 0
img[ndimage.binary_dilation(lleno) & ~lleno] = (*rgb(OBSIDIANA[0])[:3], 255)
Image.fromarray(img).save(SALIDA / "fauce_lava.png")
print("fauce_lava %d×%d" % (img.shape[1], img.shape[0]))
