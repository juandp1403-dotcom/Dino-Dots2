"""Compone la banda sonora (GDD 15.1): tambores, huesos, flautas y cantos neandertales en 8 bits.

Uso (desde la raíz del proyecto):  python tests/herramientas/generar_musica.py [canción]
Salida: assets/audio/musica/<canción>.wav, en bucle.

Notación: "A4:4" es un la de 4 semicorcheas y ".:4" un silencio; cada compás (entre |) suma 16.
En los tambores, cada letra es una semicorchea: x fuerte, o suave, . nada.
"""
import sys
import numpy as np
import chip
from chip import SRX

COMPAS = 16


def leer(partitura: str) -> list:
	notas, paso = [], 0
	for i, compas in enumerate(c for c in partitura.split("|") if c.strip()):
		total = 0
		for pieza in compas.split():
			nota, largo = pieza.split(":")
			if nota != ".":
				notas.append((paso + total, nota, int(largo)))
			total += int(largo)
		assert total % COMPAS == 0, "compás %d: %s suma %d" % (i + 1, compas, total)
		paso += total
	return notas, paso


class Cancion:
	def __init__(self, bpm: float, compases: int):
		self.paso = 60 / bpm / 4
		self.pasos = compases * COMPAS
		self.mezcla = np.zeros(int(round(self.pasos * self.paso * chip.SR)) * chip.X)

	def _poner(self, sonido: np.ndarray, paso: float, volumen: float) -> None:
		"""En círculo: lo que suena después del final se oye al principio."""
		i = int(paso * self.paso * SRX) % len(self.mezcla)
		corte = min(len(sonido), len(self.mezcla) - i)
		self.mezcla[i:i + corte] += sonido[:corte] * volumen
		self.mezcla[:len(sonido) - corte] += sonido[corte:] * volumen

	def voz(self, instrumento, volumen: float, desde: int, partitura: str, eco: float = 0.0, octava: int = 0) -> None:
		"""Toca la partitura a partir del compás `desde` (el primero es el 0)."""
		notas, largo = leer(partitura)
		assert desde * COMPAS + largo <= self.pasos, "la voz se sale de la canción: %s" % partitura[:40]
		for paso, nota, pasos in notas:
			sonido = instrumento(chip.hz(nota) * 2 ** octava, pasos * self.paso * 0.94)
			self._poner(sonido, desde * COMPAS + paso, volumen)
			if eco:
				self._poner(sonido, desde * COMPAS + paso + 3, volumen * eco)
				self._poner(sonido, desde * COMPAS + paso + 6, volumen * eco * eco)

	def ritmo(self, desde: int, veces: int, volumen: float = 1.0, **tambores: str) -> None:
		for nombre, patron in tambores.items():
			patron = patron.replace(" ", "")
			assert len(patron) % COMPAS == 0, nombre + " " + patron
			compases = len(patron) // COMPAS
			for i in range(veces * COMPAS):
				letra = patron[i % len(patron)]
				if letra != ".":
					fuerza = (1.0 if letra == "x" else 0.5) * volumen * MEZCLA[nombre]
					self._poner(chip.TAMBORES[nombre](), desde * COMPAS + i, fuerza)

	def guardar(self, nombre: str, rms: float = 0.2) -> None:
		chip.guardar(chip.comprimir(chip.bajar(self.mezcla, True), rms), "musica/%s.wav" % nombre, True)


MEZCLA = {"bombo": 1.0, "grave": 0.8, "medio": 0.65, "agudo": 0.5, "palos": 0.3, "palmas": 0.5, "sonajero": 0.22, "uh": 0.8, "agua": 0.7}


def titulo() -> Cancion:
	"""Título de Dino-dots 2: los que sobrevivieron al invierno volcánico. Empieza frío (piedras que cantan y la llamada
	del cuerno a lo lejos), la flauta canta el tema en re menor, el cuerno y la tribu suben a la esperanza (si bemol, fa)
	y el tema vuelve con todos. 32 compases en bucle."""
	c = Cancion(92, 32)
	acordes = {"Dm": ("D", "F", "A"), "Bb": ("A#", "D", "F"), "F": ("F", "A", "C"), "C": ("C", "E", "G"),
			   "Gm": ("G", "A#", "D"), "A": ("A", "C#", "E")}
	parte_a = ["Dm", "Bb", "F", "C", "Dm", "Bb", "Gm", "A"]
	parte_b = ["Bb", "F", "C", "Dm", "Bb", "F", "Gm", "A"]
	entrada = ["Dm", "Dm", "Bb", "A"]
	cierre = ["Dm", "Bb", "C", "A"]
	orden = entrada + parte_a + parte_b + parte_a + cierre
	# Tambores: casi nada al empezar, un latido con el tema, la tribu entera en la esperanza.
	latido = dict(bombo="x.....x...x.....", grave="........o.......", palos="....x.......x...")
	lleno = dict(bombo="x..x..x...x.....", grave="......o.x...x.xo", medio="..............ox", palos="....x.......x..o", sonajero="o.x.o.x.o.x.o.x.")
	c.ritmo(0, 4, 0.5, bombo="x...............", sonajero="........o.......")
	c.ritmo(4, 7, **latido)
	c.ritmo(11, 1, bombo="x...x...x...x...", grave="..x...x...xxxxxx")
	c.ritmo(12, 7, **lleno)
	c.ritmo(15, 1, 0.8, uh="............x...")
	c.ritmo(19, 1, bombo="x...x...x...x...", grave="x.x.x.x.........", medio="........xxxxxxxx", uh="............x...")
	c.ritmo(20, 8, palmas="....x.......x...", **lleno)
	c.ritmo(28, 3, 0.7, bombo="x.......x.......", grave="........o.......")
	c.ritmo(31, 1, 0.7, bombo="x...............", medio="..........o.o.oo")
	# Bajo y piedras que cantan, todo el rato.
	c.voz(chip.tronco, 0.42, 0, "".join("%s:14 .:2 |" % _nota(acordes[a][0], 2) for a in orden))
	c.voz(chip.litofono, 0.26, 0, "".join(_arpegio(acordes[a], 4) for a in entrada), 0.4)
	c.voz(chip.litofono, 0.18, 28, "".join(_arpegio(acordes[a], 4) for a in cierre), 0.4)
	c.voz(chip.hueso, 0.24, 4, "".join(_arpegio(acordes[a], 4) for a in parte_a + parte_b + parte_a))
	# La llamada del cuerno a lo lejos.
	c.voz(chip.cuerno, 0.34, 0, "D4:4 .:2 A4:2 D5:8 | .:16 | A#3:4 .:2 F4:2 A#4:8 | A4:12 .:4", 0.45)
	# El tema, en la flauta.
	tema = """D5:4 F5:2 A5:6 G5:2 F5:2 | F5:4 D5:4 A#4:8 | C5:4 F5:2 A5:6 C6:2 A5:2 | G5:12 .:4 |
		A5:4 G5:2 F5:6 E5:2 D5:2 | F5:4 D5:2 A#4:2 D5:8 | A#4:4 D5:4 G5:4 F5:2 E5:2 | E5:4 C#5:4 A4:8 |"""
	c.voz(chip.flauta, 0.5, 4, tema, 0.35)
	# La esperanza: el cuerno lleva la melodía y la tribu canta debajo.
	c.voz(chip.cuerno, 0.42, 12, """D5:6 F5:2 A#5:8 | A5:4 F5:4 C5:8 | E5:6 G5:2 C6:4 A#5:4 | A5:12 .:4 |
		A#5:4 A5:2 G5:2 F5:4 D5:4 | C6:6 A5:2 F5:8 | G5:4 A#5:4 D6:4 C6:2 A#5:2 | C#5:4 E5:4 A5:8 |""", 0.25, -1)
	c.voz(chip.coro, 0.45, 12, "".join(_canto(acordes[a], i % 2 == 1) for i, a in enumerate(parte_b)))
	# El tema otra vez, con el cuerno doblándolo una octava abajo.
	c.voz(chip.flauta, 0.5, 20, tema, 0.35)
	c.voz(chip.cuerno, 0.2, 20, tema, 0, -1)
	c.voz(chip.grunido, 0.3, 20, "".join("%s:14 .:2 |" % _nota(acordes[a][0], 3) for a in parte_a))
	# Se apaga y vuelve a empezar.
	c.voz(chip.flauta, 0.42, 28, "D5:8 F5:8 | D5:8 A#4:8 | C5:8 E5:8 | A4:12 .:4", 0.5)
	return c


def prado() -> Cancion:
	"""Prado inicial: tranquilo, flauta y huesos."""
	c = Cancion(88, 16)
	c.ritmo(0, 16, 0.75, bombo="x.......o.......", medio="......o.....o.o.", sonajero="..o...o...o...o.")
	c.voz(chip.hueso, 0.42, 0, ("C4:2 G4:2 C5:2 G4:2 E4:2 G4:2 C5:2 G4:2 | A3:2 E4:2 A4:2 E4:2 C4:2 E4:2 A4:2 E4:2 |"
		"D4:2 A4:2 D5:2 A4:2 G4:2 A4:2 D5:2 A4:2 | G3:2 D4:2 G4:2 D4:2 A3:2 D4:2 G4:2 D4:2 |") * 4)
	c.voz(chip.flauta, 0.5, 2, ".:8 G4:4 A4:4 | C5:6 A4:2 G4:8", 0.35)
	c.voz(chip.flauta, 0.5, 4, """E5:6 D5:2 C5:4 A4:4 | C5:10 .:2 A4:2 C5:2 | D5:6 C5:2 A4:4 G4:4 | A4:10 .:6 |
		E5:6 D5:2 C5:4 A4:4 | C5:6 E5:2 A5:6 G5:2 | D5:6 E5:2 D5:4 A4:4 | G4:12 .:4 |
		.:4 C5:2 D5:2 E5:6 G5:2 | E5:8 D5:2 C5:2 A4:4 | D5:4 A4:4 G4:4 A4:4 | G4:12 .:4""", 0.35)
	c.voz(chip.tronco, 0.36, 0, "C2:14 .:2 | A2:14 .:2 | D2:14 .:2 | G2:14 .:2 |" * 4)
	return c


def aldea() -> Cancion:
	"""Las dos tribus: alegre, con palmas."""
	c = Cancion(116, 24)
	base = dict(bombo="x.....x.x.......", medio="...o..o....o..oo", palos="x.o.x.o.x.o.x.o.", palmas="....x.......x...")
	c.ritmo(0, 23, 0.8, **base)
	c.ritmo(23, 1, 0.8, bombo="x.......x.......", medio="..x.x.x...x.....", agudo="............xxxx")
	c.voz(chip.hueso, 0.6, 0, """G4:2 B4:2 D5:2 B4:2 E5:4 D5:4 | G4:2 A4:2 B4:2 D5:2 A4:8 | G4:2 B4:2 D5:2 B4:2 E5:4 G5:4 | D5:2 B4:2 A4:2 B4:2 G4:8 |""" * 2
		+ """E5:3 E5:3 D5:2 B4:4 D5:4 | E5:3 E5:3 G5:2 D5:8 | E5:3 E5:3 D5:2 B4:4 A4:4 | B4:2 A4:2 G4:2 A4:2 B4:8 |
		E5:3 E5:3 D5:2 B4:4 D5:4 | E5:3 G5:3 A5:2 G5:8 | E5:2 D5:2 B4:2 D5:2 A4:4 B4:4 | G4:12 .:4 |"""
		+ """G4:2 B4:2 D5:2 B4:2 E5:4 D5:4 | G4:2 A4:2 B4:2 D5:2 A4:8 | G4:2 B4:2 D5:2 B4:2 E5:4 G5:4 | D5:2 B4:2 A4:2 B4:2 G4:8 |""" * 2)
	c.voz(chip.flauta, 0.36, 4, "B4:8 G4:8 | D5:12 .:4 | B4:8 E5:8 | D5:12 .:4", 0.3)
	c.voz(chip.flauta, 0.42, 16, """D5:6 E5:2 G5:8 | E5:4 D5:4 A4:8 | D5:6 E5:2 G5:4 A5:4 | G5:12 .:4 |
		D5:6 E5:2 G5:8 | A5:4 G5:4 E5:8 | D5:4 E5:4 D5:4 B4:4 | G4:12 .:4""", 0.3)
	c.voz(chip.grunido, 0.36, 8, "E3:4 .:4 E3:4 .:4 | G3:4 .:4 G3:4 .:4 | E3:4 .:4 E3:4 .:4 | D3:4 .:4 D3:4 .:4 |" * 2)
	c.voz(chip.cuerda, 0.6, 0, "G2:6 G2:2 D2:8 | G2:6 A2:2 D2:8 | G2:6 G2:2 E2:8 | D2:8 G2:8 |" * 2
		+ "E2:6 E2:2 B2:8 | E2:6 G2:2 D2:8 | E2:6 E2:2 B2:8 | D2:8 G2:8 |" * 2 + "G2:6 G2:2 D2:8 | G2:6 A2:2 D2:8 | G2:6 G2:2 E2:8 | D2:8 G2:8 |" * 2)
	return c


def volcan() -> Cancion:
	"""Ladera, cueva y cima: oscuro y tenso."""
	c = Cancion(84, 16)
	c.ritmo(0, 8, bombo="x..o......x.....", grave="........o...x...", sonajero="........o.......")
	c.ritmo(8, 8, bombo="x..o..x...x.....", grave="......o...o.x.x.", medio="..............xo", palos="....o.......o...")
	c.voz(chip.tronco, 0.55, 0, "E2:15 .:1 | E2:8 F2:7 .:1 | E2:15 .:1 | G2:8 F2:7 .:1 |" * 4)
	c.voz(chip.grunido, 0.5, 2, ".:8 E3:4 .:4 | G3:4 F3:8 .:4")
	c.voz(chip.grunido, 0.5, 6, ".:8 E3:4 .:4 | B2:4 E3:8 .:4")
	c.voz(chip.flauta, 0.46, 4, "B4:6 A4:2 G4:4 F4:4 | E4:12 .:4", 0.45)
	c.voz(chip.flauta, 0.46, 8, """E5:8 D5:4 B4:4 | A4:4 B4:8 .:4 | G4:6 A4:2 B4:4 G4:4 | F4:4 E4:8 .:4 |
		E5:8 G5:4 E5:4 | D5:4 B4:8 .:4 | A4:4 G4:4 F4:4 G4:4 | E4:12 .:4""", 0.45)
	c.voz(chip.hueso, 0.28, 8, "E4:3 B4:3 E5:2 B4:3 G4:3 E4:2 | E4:3 B4:3 D5:2 B4:3 G4:3 E4:2 |" * 4)
	return c


def combate() -> Cancion:
	"""Las batallas: tambores a toda velocidad, bajo al galope, cuerno de mamut y gritos. Sin flauta: sonaba a pájaro."""
	c = Cancion(172, 36)
	galope = dict(bombo="x..xx..xx..xx.x.", grave="..x...x...x...x.", palos="x.x.x.x.x.x.x.x.", sonajero="o.o.x.o.o.o.x.o.", palmas="....x.......x...")
	c.ritmo(0, 3, bombo="x.x.x.x.x.x.x.x.", grave="x...x...x...x...", medio="..xx..xx..xx..xx", uh="x...............")
	c.ritmo(3, 1, bombo="x...x...x...x...", grave="xxxx............", medio="....xxxx........", agudo="........xxxxxxxx")
	c.ritmo(4, 15, **galope)
	c.ritmo(19, 1, bombo="x...x...x...x...", grave="x.x.x.x.........", medio="........xxxxxxxx", uh="............x...")
	c.ritmo(20, 7, bombo="x...x...x...x...", grave="..xx..x...xx..x.", medio="......xx......xx", palmas="....x.......x...", uh="x.......x.......")
	c.ritmo(27, 1, bombo="x...x...x...x...", grave="xxxx............", medio="....xxxx........", agudo="........xxxxxxxx")
	c.ritmo(28, 7, **galope)
	c.ritmo(35, 1, bombo="x.......x.......", grave="x.x.x.x.x.x.....", agudo="..........xxxxxx", uh="............x...")
	la, sol, fa, mi = (("{0}:2 {0}:1 {1}:1 {0}:1 {0}:1 {2}:1 {0}:1 " * 2 + "|").format(*notas)
		for notas in (("A2", "A3", "E3"), ("G2", "G3", "D3"), ("F2", "F3", "C3"), ("E2", "E3", "B2")))
	c.voz(chip.cuerda, 0.8, 0, la * 4 + (la * 2 + sol + la + la * 2 + fa + mi) * 2 + (fa + sol + la * 2) * 2 + la * 2 + sol + la + la * 2 + fa + mi)
	tema = """A4:3 A4:1 C5:2 D5:2 E5:6 D5:2 | C5:2 D5:2 C5:2 A4:2 G4:4 A4:4 | B4:3 B4:1 D5:2 E5:2 G5:6 E5:2 | D5:2 E5:2 D5:2 C5:2 A4:8 |
		A4:3 A4:1 C5:2 D5:2 E5:6 G5:2 | A5:6 G5:2 E5:4 D5:4 | F5:4 E5:2 D5:2 C5:4 D5:4 | E5:8 B4:4 E5:4 |"""
	c.voz(chip.cuerno, 0.44, 4, tema, 0.22)
	c.voz(chip.cuerno, 0.44, 12, tema, 0.22)
	c.voz(chip.cuerno, 0.22, 12, tema, 0, -1)
	c.voz(chip.cuerno, 0.46, 28, tema, 0.22)
	c.voz(chip.coro, 0.55, 20, """F3:3 .:1 F3:3 .:1 A3:6 .:2 | G3:3 .:1 G3:3 .:1 B3:6 .:2 | A3:3 .:1 A3:3 .:1 C4:6 .:2 | C4:3 .:1 B3:3 .:1 A3:6 .:2 |""" * 2)
	c.voz(chip.cuerno, 0.4, 24, "A4:2 A4:1 A4:1 G4:2 F4:2 C4:4 F4:4 | B4:2 B4:1 B4:1 A4:2 G4:2 D4:4 G4:4 | C5:2 C5:1 C5:1 A4:2 G4:2 E4:4 A4:4 | A4:2 C5:2 D5:2 E5:2 A4:8", 0.22)
	c.voz(chip.hueso, 0.34, 4, ("A3:2 E4:2 A3:2 E4:2 A3:2 E4:2 C4:2 E4:2 |" * 2 + "G3:2 D4:2 G3:2 D4:2 G3:2 D4:2 B3:2 D4:2 |" + "A3:2 E4:2 A3:2 E4:2 A3:2 E4:2 C4:2 E4:2 |"
		+ "A3:2 E4:2 A3:2 E4:2 A3:2 E4:2 C4:2 E4:2 |" * 2 + "F3:2 C4:2 F3:2 C4:2 F3:2 C4:2 A3:2 C4:2 | E3:2 B3:2 E3:2 B3:2 E3:2 B3:2 G3:2 B3:2 |") * 2)
	return c


def victoria() -> Cancion:
	"""Después de ganar un combate."""
	c = Cancion(126, 8)
	c.ritmo(0, 8, 0.9, bombo="x..x..x.x..x..x.", medio="..o...o...o..xxo", palmas="....x.......x...", sonajero="o.o.o.o.o.o.o.o.")
	c.ritmo(0, 8, 0.8, uh="................x...............")
	c.voz(chip.cuerno, 0.44, 0, """C5:2 C5:1 C5:1 C5:4 A4:2 C5:2 D5:4 | E5:2 D5:2 E5:2 G5:2 E5:8 | C5:2 C5:1 C5:1 C5:4 D5:2 E5:2 G5:4 | A5:2 G5:2 E5:2 D5:2 C5:8 |
		G5:4 E5:4 D5:4 C5:4 | D5:2 E5:2 D5:2 A4:2 G4:8 | C5:2 D5:2 E5:4 G5:4 A5:4 | G5:2 E5:2 D5:2 E5:2 C5:8""", 0.2)
	c.voz(chip.hueso, 0.36, 0, "C4:2 G4:2 C4:2 G4:2 E4:2 G4:2 C4:2 G4:2 | A4:2 E4:2 C4:2 E4:2 G4:2 E4:2 C4:2 E4:2 |" * 4)
	c.voz(chip.cuerda, 0.7, 0, "C3:6 C3:2 G2:8 | A2:8 G2:8 | C3:6 C3:2 G2:8 | F2:8 C3:8 | C3:8 A2:8 | D3:8 G2:8 | C3:8 F2:8 | G2:8 C3:8")
	return c


def final_feliz() -> Cancion:
	"""Los finales buenos: el atardecer en el prado."""
	c = Cancion(76, 16)
	c.ritmo(0, 8, 0.6, bombo="x.......o.......", sonajero="....o.......o...")
	c.ritmo(8, 8, 0.75, bombo="x.....o.x.......", medio="............o.o.", sonajero="..o.o...o.o...o.")
	c.voz(chip.hueso, 0.4, 0, ("F3:2 C4:2 F4:2 A4:2 C5:2 A4:2 F4:2 C4:2 | D3:2 A3:2 D4:2 F4:2 A4:2 F4:2 D4:2 A3:2 |"
		"A#3:2 D4:2 F4:2 A#4:2 D5:2 A#4:2 F4:2 D4:2 | C4:2 E4:2 G4:2 C5:2 E5:2 C5:2 G4:2 E4:2 |") * 4)
	c.voz(chip.flauta, 0.54, 2, "F5:8 D5:8 | C5:4 D5:4 G4:8", 0.4)
	c.voz(chip.flauta, 0.54, 4, """A4:6 C5:2 F5:8 | D5:4 F5:4 A5:8 | F5:6 G5:2 F5:4 D5:4 | C5:12 .:4 |
		A4:6 C5:2 F5:8 | A5:6 G5:2 F5:4 D5:4 | F5:4 G5:4 A5:4 F5:4 | G5:12 .:4 |
		A5:6 C6:2 A5:4 G5:4 | F5:6 G5:2 D5:8 | F5:4 D5:4 C5:4 D5:4 | G5:8 E5:4 G5:4""", 0.4)
	c.voz(chip.coro, 0.34, 8, "F3:15 .:1 | D3:15 .:1 | A#2:15 .:1 | C3:15 .:1 |" * 2)
	c.voz(chip.tronco, 0.34, 0, "F2:15 .:1 | D2:15 .:1 | A#2:15 .:1 | C2:15 .:1 |" * 4)
	return c


def final_triste() -> Cancion:
	"""Los finales malos: una flauta sola y un tambor lejano."""
	c = Cancion(60, 10)
	c.ritmo(0, 10, 0.8, bombo="x..o............")
	c.voz(chip.tronco, 0.45, 0, "D2:15 .:1 | D2:15 .:1 | A#2:15 .:1 | A2:15 .:1 | D2:15 .:1 | C2:15 .:1 | A#2:15 .:1 | A2:15 .:1 | D2:15 .:1 | D2:15 .:1")
	c.voz(chip.flauta, 0.6, 1, """.:4 A4:4 D5:8 | C5:2 D5:2 F5:4 D5:8 | C5:4 A4:12 | F5:6 E5:2 D5:8 | E5:4 C5:4 G4:8 |
		F4:4 G4:4 A#4:4 A4:4 | A4:4 E4:12 | F4:4 E4:4 D4:8""", 0.45)
	c.voz(chip.grunido, 0.4, 4, "D3:15 .:1 | C3:15 .:1 | A#2:15 .:1 | A2:15 .:1")
	return c


def intro_tension() -> Cancion:
	"""Cinemática inicial de Dino-dots 2, escenas 1 a 4: la caída, los refugios, la batalla y Tova. Grave y tensa;
	los tambores entran poco a poco."""
	c = Cancion(76, 16)
	c.ritmo(0, 4, 0.7, bombo="x...............", grave="........o.......")
	c.ritmo(4, 4, 0.85, bombo="x.....o...x.....", grave="........o...o...", sonajero="........o.......")
	c.ritmo(8, 8, bombo="x..o..x...x..o..", grave="......o...o.x.x.", medio="..............xo", palos="....o.......o...")
	c.voz(chip.tronco, 0.55, 0, "D2:15 .:1 | D2:8 C2:7 .:1 | A#1:15 .:1 | A1:15 .:1 |" * 4)
	c.voz(chip.grunido, 0.42, 4, "D3:14 .:2 | C3:14 .:2 | A#2:14 .:2 | A2:14 .:2 |" * 3)
	c.voz(chip.coro, 0.45, 8, """D3:3 .:1 D3:3 .:1 F3:6 .:2 | E3:3 .:1 D3:3 .:1 C3:6 .:2 |
		D3:3 .:1 D3:3 .:1 F3:6 .:2 | E3:3 .:1 C#3:3 .:1 D3:6 .:2 |""" * 2)
	c.voz(chip.flauta, 0.4, 8, """A4:8 G4:4 F4:4 | E4:4 F4:8 .:4 | D4:6 E4:2 F4:4 G4:4 | A4:12 .:4 |
		D5:8 C5:4 A4:4 | A#4:4 A4:8 .:4 | G4:4 F4:4 E4:4 F4:4 | D4:12 .:4""", 0.5)
	return c


def intro_invierno() -> Cancion:
	"""Cinemática inicial, escena 5: el invierno volcánico. Fría y lenta; una flauta con mucho eco sobre un bajo que no se mueve."""
	c = Cancion(58, 8)
	c.ritmo(0, 8, 0.55, bombo="x...............", sonajero="........o.......")
	c.voz(chip.tronco, 0.45, 0, "D2:16 | D2:16 | A#1:16 | C2:16 |" * 2)
	c.voz(chip.flauta, 0.5, 0, """.:4 A4:4 D5:8 | E5:4 D5:4 A4:8 | F4:8 G4:4 A4:4 | E4:16 |
		.:4 A4:4 D5:8 | F5:4 E5:4 D5:8 | C5:4 A#4:4 G4:4 E4:4 | D4:16""", 0.6)
	c.voz(chip.hueso, 0.18, 0, "D5:2 .:6 A4:2 .:6 | D5:2 .:6 F5:2 .:6 | A#4:2 .:6 F4:2 .:6 | C5:2 .:6 G4:2 .:6 |" * 2)
	return c


# ------------------------------------------------------------------ Dino-dots 2: una canción de mapa y una de combate por zona
# (mundo.md: tundra, bosque, ríos, desierto, volcanes y Pueblo Espejismo). Instrumentos de época con el carácter de cada zona.

def _nota(nombre: str, octava: int) -> str:
	return "%s%d" % (nombre, octava)


def _encima(nota: str, raiz: str) -> int:
	"""La octava (2 o 3) para que `nota` quede encima de la raíz en el bajo."""
	return 2 if chip.NOTAS[nota] > chip.NOTAS[raiz] else 3


def _bajo(acorde: tuple) -> str:
	r, _, q = acorde
	a, b, c = _nota(r, 2), _nota(r, 3), _nota(q, _encima(q, r))
	return ("{0}:2 {0}:1 {1}:1 {0}:1 {0}:1 {2}:1 {0}:1 ".format(a, b, c) * 2) + "|"


def _canto(acorde: tuple, segundo: bool) -> str:
	r, t, q = acorde
	r3, t3, q3 = _nota(r, 3), _nota(t, 3 if chip.NOTAS[t] > chip.NOTAS[r] else 4), _nota(q, 3 if chip.NOTAS[q] > chip.NOTAS[r] else 4)
	return ("%s:3 .:1 %s:3 .:1 %s:6 .:2 |" % (t3, r3, q3)) if segundo else ("%s:3 .:1 %s:3 .:1 %s:6 .:2 |" % (r3, r3, t3))


def _arpegio(acorde: tuple, octava: int = 4) -> str:
	r, t, q = acorde
	o = lambda n: _nota(n, octava if chip.NOTAS[n] >= chip.NOTAS[r] else octava + 1)
	return ("%s:2 %s:2 %s:2 %s:2 " % (_nota(r, octava), o(q), o(t), o(q))) * 2 + "|"


GALOPE = dict(bombo="x..xx..xx..xx.x.", grave="..x...x...x...x.", palos="x.x.x.x.x.x.x.x.", sonajero="o.o.x.o.o.o.x.o.", palmas="....x.......x...")
REDOBLE = dict(bombo="x...x...x...x...", grave="xxxx............", medio="....xxxx........", agudo="........xxxxxxxx")


def batalla(bpm: float, acordes: dict, frase: list, cierre: list, tema: str, final: str, octava: int = -1,
			golpes: dict = GALOPE, adorno=chip.hueso, octava_adorno: int = 4) -> Cancion:
	"""Molde de las canciones de combate por zona (32 compases): entrada de tambores, tema del cuerno dos veces, la tribu
	cantando sobre el adorno de la zona, el tema otra vez y el cierre. `frase` son los 8 acordes del tema."""
	c = Cancion(bpm, 32)
	c.ritmo(0, 3, bombo="x.x.x.x.x.x.x.x.", grave="x...x...x...x...", medio="..xx..xx..xx..xx", uh="x...............")
	c.ritmo(3, 1, **REDOBLE)
	c.ritmo(4, 15, **golpes)
	c.ritmo(19, 1, bombo="x...x...x...x...", grave="x.x.x.x.........", medio="........xxxxxxxx", uh="............x...")
	c.ritmo(20, 7, bombo="x...x...x...x...", grave="..xx..x...xx..x.", medio="......xx......xx", palmas="....x.......x...", uh="x.......x.......")
	c.ritmo(27, 1, **REDOBLE)
	c.ritmo(28, 3, **golpes)
	c.ritmo(31, 1, bombo="x.......x.......", grave="x.x.x.x.x.x.....", agudo="..........xxxxxx", uh="............x...")
	orden = [frase[0]] * 4 + frase * 3 + cierre
	c.voz(chip.cuerda, 0.8, 0, "".join(_bajo(acordes[a]) for a in orden))
	c.voz(chip.cuerno, 0.44, 4, tema, 0.22, octava)
	c.voz(chip.cuerno, 0.44, 12, tema, 0.22, octava)
	c.voz(chip.cuerno, 0.2, 12, tema, 0, octava - 1)
	c.voz(chip.coro, 0.55, 20, "".join(_canto(acordes[a], i % 2 == 1) for i, a in enumerate(frase)))
	c.voz(chip.cuerno, 0.46, 28, final, 0.22, octava)
	c.voz(adorno, 0.32, 4, "".join(_arpegio(acordes[a], octava_adorno) for a in orden[4:28]))
	return c


# --- Tundra: frío y quieto. Flauta con mucho eco, huesos como hielo, el viento en el sonajero.

def tundra() -> Cancion:
	c = Cancion(80, 16)
	c.ritmo(0, 16, 0.6, bombo="x.......o.......", sonajero="....o.......o..o")
	c.voz(chip.tronco, 0.45, 0, "D2:16 | D2:16 | C2:16 | A1:16 |" * 4)
	c.voz(chip.hueso, 0.22, 0, ("D5:2 .:2 A4:2 .:2 F5:2 .:2 A4:2 .:2 | C5:2 .:2 G4:2 .:2 E5:2 .:2 G4:2 .:2 |"
		"A4:2 .:2 E4:2 .:2 C5:2 .:2 E4:2 .:2 | A4:2 .:2 E4:2 .:2 C5:2 .:2 B4:2 .:2 |") * 4)
	c.voz(chip.flauta, 0.5, 4, """A4:6 B4:2 C5:4 D5:4 | E5:8 D5:4 .:4 | C5:4 B4:4 G4:4 E4:4 | A4:12 .:4 |
		D5:6 E5:2 F5:4 E5:4 | D5:8 A4:4 .:4 | G4:4 A4:4 C5:4 B4:4 | A4:12 .:4 |
		F5:6 E5:2 D5:4 C5:4 | B4:8 G4:4 .:4 | A4:4 B4:4 C5:4 E5:4 | D5:12 .:4""", 0.55)
	c.voz(chip.coro, 0.25, 8, "D3:16 | C3:16 | A2:16 | A2:16 |" * 2)
	return c


def combate_tundra() -> Cancion:
	acordes = {"Dm": ("D", "F", "A"), "C": ("C", "E", "G"), "Bb": ("A#", "D", "F"), "A": ("A", "C#", "E")}
	return batalla(160, acordes, ["Dm", "Dm", "C", "Dm", "Bb", "C", "A", "A"], ["Dm", "C", "Bb", "A"],
		"""D5:3 D5:1 F5:2 G5:2 A5:6 G5:2 | F5:2 G5:2 F5:2 E5:2 D5:4 A4:4 | E5:3 E5:1 G5:2 A5:2 C6:6 A5:2 | G5:2 A5:2 G5:2 F5:2 D5:8 |
		A#4:3 A#4:1 D5:2 F5:2 A#5:6 A5:2 | G5:4 F5:4 E5:4 C5:4 | C#5:4 E5:4 A5:4 G5:4 | E5:8 C#5:4 A4:4 |""",
		"D5:8 F5:8 | E5:8 C5:8 | D5:8 A#4:8 | A4:12 .:4", octava_adorno=5)


# --- Bosque: vivo y juguetón. Palos como pájaros carpinteros, flauta saltarina, huesos.

def bosque() -> Cancion:
	c = Cancion(104, 16)
	c.ritmo(0, 16, 0.75, bombo="x.......x.......", medio="..o...o...o.o...", palos="x..x..x.x..x..x.", sonajero="..o...o...o...o.")
	c.ritmo(7, 1, 0.8, uh="............x...")
	c.ritmo(15, 1, 0.8, uh="............x...")
	acordes = {"G": ("G", "B", "D"), "F": ("F", "A", "C"), "C": ("C", "E", "G"), "D": ("D", "F#", "A")}
	orden = ["G", "F", "C", "G", "G", "F", "C", "D"] * 2
	c.voz(chip.hueso, 0.36, 0, "".join(_arpegio(acordes[a]) for a in orden))
	c.voz(chip.tronco, 0.36, 0, "".join("%s:14 .:2 |" % _nota(acordes[a][0], 2) for a in orden))
	c.voz(chip.flauta, 0.5, 4, """D5:2 B4:2 G4:2 B4:2 D5:4 G5:4 | F5:4 E5:2 D5:2 C5:4 A4:4 | G4:2 A4:2 C5:2 E5:2 G5:6 E5:2 | F#5:4 E5:4 D5:8 |
		B4:2 D5:2 G5:4 F5:2 D5:2 B4:4 | C5:2 A4:2 F4:2 A4:2 C5:4 F5:4 | E5:4 G5:4 E5:2 D5:2 C5:4 | D5:12 .:4 |
		G5:3 G5:1 F5:2 D5:2 G5:4 D5:4 | F5:3 F5:1 E5:2 C5:2 A4:8 | E5:2 G5:2 E5:2 C5:2 D5:4 E5:4 | F#5:4 A5:4 G5:8""", 0.3)
	return c


def combate_bosque() -> Cancion:
	acordes = {"Em": ("E", "G", "B"), "D": ("D", "F#", "A"), "C": ("C", "E", "G"), "B": ("B", "D#", "F#")}
	golpes = dict(bombo="x..x..x...x..x..", medio="..x...x.x...x..x", palos="xxx.x.xxx.x.x.x.", sonajero="o...o...o...o...", palmas="....x.......x...")
	return batalla(168, acordes, ["Em", "Em", "D", "Em", "C", "D", "B", "B"], ["Em", "D", "C", "B"],
		"""E5:2 .:1 E5:1 G5:2 B5:2 A5:3 G5:1 E5:4 | D5:2 E5:2 G5:2 E5:2 D5:4 B4:4 | F#5:2 .:1 F#5:1 A5:2 D6:2 C6:3 A5:1 F#5:4 | G5:2 F#5:2 E5:2 D5:2 E5:8 |
		C6:4 B5:2 A5:2 G5:4 E5:4 | F#5:4 A5:2 F#5:2 D5:8 | D#5:2 F#5:2 B5:4 A5:4 F#5:4 | B5:12 .:4 |""",
		"E5:8 G5:8 | F#5:8 D5:8 | E5:8 C5:8 | B4:12 .:4", golpes=golpes)


# --- Ríos: corre como el agua. Tambor de agua, huesos que suben y bajan, flauta tranquila.

def rios() -> Cancion:
	c = Cancion(96, 16)
	c.ritmo(0, 16, 0.75, agua="x.....o...x.o...", bombo="x...............", sonajero="..o..o..o..o..o.")
	acordes = {"F": ("F", "A", "C"), "Bb": ("A#", "D", "F"), "C": ("C", "E", "G"), "Dm": ("D", "F", "A")}
	orden = ["F", "Bb", "F", "C", "Dm", "Bb", "C", "C"] * 2
	c.voz(chip.hueso, 0.34, 0, "".join(("%s:2 %s:2 %s:2 %s:2 %s:2 %s:2 %s:2 %s:2 |" % (lambda r, t, q: (
		_nota(r, 4), _nota(t, 4 if chip.NOTAS[t] > chip.NOTAS[r] else 5), _nota(q, 4 if chip.NOTAS[q] > chip.NOTAS[r] else 5), _nota(r, 5),
		_nota(q, 4 if chip.NOTAS[q] > chip.NOTAS[r] else 5), _nota(t, 4 if chip.NOTAS[t] > chip.NOTAS[r] else 5), _nota(r, 4),
		_nota(t, 4 if chip.NOTAS[t] > chip.NOTAS[r] else 5)))(*acordes[a])) for a in orden))
	c.voz(chip.tronco, 0.4, 0, "".join("%s:14 .:2 |" % _nota(acordes[a][0], 2) for a in orden))
	c.voz(chip.flauta, 0.5, 4, """A4:4 D5:4 F5:6 E5:2 | D5:4 C5:2 A#4:2 F4:8 | G4:4 A4:2 A#4:2 C5:4 E5:4 | G5:8 .:4 C5:4 |
		F5:6 E5:2 F5:4 A5:4 | A#5:4 A5:2 G5:2 F5:4 D5:4 | C5:4 A4:4 C5:4 F5:4 | E5:12 .:4 |
		D5:4 F5:4 A5:6 G5:2 | F5:4 D5:4 A#4:4 D5:4 | E5:4 G5:4 C6:4 A#5:4 | G5:4 E5:4 C5:8""", 0.4)
	return c


def combate_rios() -> Cancion:
	acordes = {"Am": ("A", "C", "E"), "G": ("G", "B", "D"), "F": ("F", "A", "C"), "E": ("E", "G#", "B")}
	golpes = dict(GALOPE, agua="x..x......x..x..")
	return batalla(164, acordes, ["Am", "Am", "G", "Am", "F", "G", "E", "E"], ["Am", "G", "F", "E"],
		"""A4:4 C5:2 E5:2 A5:4 G5:2 E5:2 | C5:2 D5:2 E5:4 D5:2 C5:2 A4:4 | B4:4 D5:2 G5:2 B5:4 A5:2 G5:2 | A5:6 G5:2 E5:8 |
		F5:4 A5:2 C6:2 A5:4 F5:4 | G5:4 B5:2 D6:2 B5:4 G5:4 | G#5:4 B5:4 E6:4 D6:4 | B5:12 .:4 |""",
		"A5:8 C6:8 | B5:8 G5:8 | A5:8 F5:8 | E5:12 .:4", golpes=golpes)


# --- Desierto: calor y distancia. Arco de boca, escala con segunda aumentada, sonajeros.

def desierto() -> Cancion:
	c = Cancion(84, 16)
	c.ritmo(0, 16, 0.7, bombo="x.....x...x.....", medio="...o.......o..o.", sonajero="o...o...o...o...")
	bajos = {"A": "A2:4 .:2 A2:2 E2:4 A2:4 |", "Bb": "A#2:4 .:2 A#2:2 F2:4 A#2:4 |", "Gm": "G2:4 .:2 G2:2 D2:4 G2:4 |"}
	c.voz(chip.arco, 0.6, 0, "".join(bajos[a] for a in ["A", "A", "Bb", "A", "A", "Gm", "Bb", "A"] * 2))
	c.voz(chip.flauta, 0.5, 4, """E5:6 F5:2 E5:4 C#5:4 | D5:4 A#4:4 A4:2 G4:2 A4:4 | A#4:2 A4:2 A#4:2 D5:2 F5:8 | E5:12 .:4 |
		A5:4 G5:2 F5:2 E5:4 F5:4 | E5:4 D5:2 C#5:2 A#4:2 C#5:2 A4:4 | D5:4 F5:4 A#4:4 D5:4 | C#5:4 A#4:2 A4:2 A4:8 |
		E5:3 F5:1 E5:3 F5:1 G5:4 F5:4 | G5:4 F5:2 E5:2 D5:4 A#4:4 | D5:4 C#5:2 A#4:2 A4:8 | A4:12 .:4""", 0.45)
	c.voz(chip.grunido, 0.28, 8, "A2:16 | A2:16 | A#2:16 | A2:16 |" * 2)
	return c


def combate_desierto() -> Cancion:
	acordes = {"A": ("A", "C#", "E"), "Bb": ("A#", "D", "F"), "Gm": ("G", "A#", "D")}
	golpes = dict(bombo="x..x..x.x..x..x.", medio="..o...o...o...oo", palos="x.x.x.x.x.x.x.x.", sonajero="xoxoxoxoxoxoxoxo", palmas="....x.......x...")
	return batalla(170, acordes, ["A", "A", "Bb", "A", "Gm", "Bb", "A", "A"], ["A", "Bb", "Gm", "A"],
		"""A4:2 A#4:2 C#5:2 E5:2 F5:4 E5:4 | C#5:2 A#4:2 A4:4 E5:4 A4:4 | D5:2 F5:2 A#5:4 A5:2 F5:2 D5:4 | E5:4 C#5:4 A4:8 |
		G5:4 F5:2 E5:2 D5:4 A#4:4 | F5:4 D5:4 A#4:4 C#5:4 | E5:3 E5:1 F5:2 E5:2 C#5:4 A#4:4 | A4:12 .:4 |""",
		"A5:8 E5:8 | F5:8 D5:8 | D5:8 A#4:8 | A4:12 .:4", octava=0, golpes=golpes, adorno=chip.arco, octava_adorno=3)


# --- Volcanes: pesado y amenazante. Canto grave de la tribu, cuerno lento, tambores hondos.

def volcanes() -> Cancion:
	c = Cancion(72, 16)
	c.ritmo(0, 8, bombo="x..o......x.....", grave="........o...x...")
	c.ritmo(8, 8, bombo="x..o..x...x..o..", grave="......o...o.x.x.", medio="..............xo", sonajero="........o.......")
	c.voz(chip.tronco, 0.55, 0, "E2:15 .:1 | F2:15 .:1 | E2:15 .:1 | D2:15 .:1 |" * 4)
	c.voz(chip.grunido, 0.48, 4, "E3:6 .:2 F3:6 .:2 | E3:12 .:4 | E3:6 .:2 G3:6 .:2 | D3:12 .:4 |" * 3)
	c.voz(chip.cuerno, 0.36, 8, """B4:8 C5:8 | A4:4 C5:4 F5:8 | E5:6 D5:2 B4:8 | A4:4 F#4:4 D4:8 |
		E4:4 G4:4 B4:8 | C5:6 B4:2 A4:8 | G4:4 F4:4 E4:8 | D4:12 .:4""", 0.4)
	c.voz(chip.hueso, 0.2, 0, "E5:2 .:6 B4:2 .:6 | F5:2 .:6 C5:2 .:6 | E5:2 .:6 B4:2 .:6 | D5:2 .:6 A4:2 .:6 |" * 4)
	return c


def combate_volcanes() -> Cancion:
	acordes = {"Em": ("E", "G", "B"), "F": ("F", "A", "C"), "C": ("C", "E", "G"), "D": ("D", "F#", "A"), "E": ("E", "G#", "B")}
	golpes = dict(bombo="x.xx..x.x.xx..x.", grave="..x...x...x...x.", medio="....x.......x.xx", palos="x.x.x.x.x.x.x.x.", sonajero="o.o.x.o.o.o.x.o.")
	return batalla(176, acordes, ["Em", "Em", "F", "Em", "C", "D", "F", "E"], ["Em", "F", "D", "E"],
		"""E5:2 E5:1 E5:1 F5:2 G5:2 B5:4 A5:2 G5:2 | F5:4 E5:4 B4:8 | F5:2 F5:1 F5:1 A5:2 C6:2 F6:4 E6:2 C6:2 | B5:4 G5:4 E5:8 |
		E5:4 G5:2 C6:2 B5:4 G5:4 | F#5:4 A5:2 D6:2 C6:4 A5:4 | A5:4 C6:4 F5:4 A5:4 | G#5:4 B5:4 E6:8 |""",
		"E5:8 G5:8 | F5:8 A5:8 | F#5:8 D5:8 | E5:12 .:4", golpes=golpes)


# --- Pueblo Espejismo: la cueva de rocas brillantes. Piedras que cantan con eco, coro lejano, casi sin tambor.

def espejismo() -> Cancion:
	c = Cancion(66, 16)
	c.ritmo(0, 16, 0.5, bombo="x...............", sonajero="........o.......")
	acordes = {"Bm": ("B", "D", "F#"), "G": ("G", "B", "D"), "Em": ("E", "G", "B"), "F#": ("F#", "A#", "C#")}
	orden = ["Bm", "G", "Em", "F#"] * 4
	c.voz(chip.litofono, 0.34, 0, "".join(_arpegio(acordes[a], 4) for a in orden), 0.35)
	c.voz(chip.tronco, 0.4, 0, "B1:16 | G1:16 | E2:16 | F#1:16 |" * 4)
	c.voz(chip.coro, 0.22, 4, "F#3:16 | D3:16 | E3:16 | C#3:16 |" * 3, 0, 1)
	c.voz(chip.flauta, 0.48, 8, """F#5:8 E5:4 D5:4 | D5:4 B4:4 G5:8 | E5:6 F#5:2 G5:4 B5:4 | A#5:12 .:4 |
		B5:6 A5:2 F#5:8 | G5:4 F#5:4 D5:8 | E5:4 G5:4 F#5:4 E5:4 | C#5:4 A#4:4 F#4:8""", 0.6)
	return c


def combate_espejismo() -> Cancion:
	"""El combate final contra el espejismo de Sekita."""
	acordes = {"Dm": ("D", "F", "A"), "Bb": ("A#", "D", "F"), "C": ("C", "E", "G"), "Gm": ("G", "A#", "D"), "A": ("A", "C#", "E")}
	golpes = dict(bombo="x..xx..xx..xx.x.", grave="..x...x...x...x.", medio="......xx......xx", palos="x.x.x.x.x.x.x.x.", sonajero="o.o.x.o.o.o.x.o.", palmas="....x.......x...")
	return batalla(180, acordes, ["Dm", "Dm", "Bb", "C", "Dm", "Gm", "A", "A"], ["Dm", "Bb", "C", "A"],
		"""D5:4 A5:4 F5:2 E5:2 D5:4 | A5:2 G5:2 F5:2 G5:2 A5:8 | A#5:4 F5:4 D5:4 F5:4 | G5:2 A5:2 G5:2 F5:2 E5:4 C5:4 |
		D6:6 C6:2 A5:4 F5:4 | G5:2 A#5:2 D6:4 C6:2 A#5:2 G5:4 | A5:4 C#6:4 E6:4 C#6:4 | A5:12 .:4 |""",
		"D6:8 A5:8 | A#5:8 F5:8 | C6:8 G5:8 | A5:12 .:4", golpes=golpes, adorno=chip.litofono, octava_adorno=5)


ZONAS = [tundra, combate_tundra, bosque, combate_bosque, rios, combate_rios, desierto, combate_desierto,
		 volcanes, combate_volcanes, espejismo, combate_espejismo]


CANCIONES = [titulo, prado, aldea, volcan, combate, victoria, final_feliz, final_triste, intro_tension, intro_invierno] + ZONAS
FUERTES = [combate, victoria] + ZONAS[1::2]

if __name__ == "__main__":
	for cancion in CANCIONES:
		if len(sys.argv) < 2 or cancion.__name__ in sys.argv[1:]:
			cancion().guardar(cancion.__name__, 0.23 if cancion in FUERTES else 0.19)
