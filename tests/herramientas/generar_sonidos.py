"""Crea los gritos de los dinos, los efectos y los ruidos de ambiente en 8 bits (GDD 15.1).

Uso (desde la raíz del proyecto):  python tests/herramientas/generar_sonidos.py [ataque…]   (sin nada, todos; --efectos nombre… solo esos efectos; --gritos especie… solo esos gritos; --ambiente nombre… solo esos ruidos de ambiente)
Salida: assets/audio/gritos/<id de la especie>.wav, assets/audio/efectos/*.wav y
assets/audio/ambiente/*.wav (en bucle).
"""
import sys
import numpy as np
import chip
from chip import SRX, agudo, azar, banda, bajar, comprimir, curva, escalones, fase, grave, guardar, pulso, ruido, tambor, tiempo, triangulo


# ------------------------------------------------------------------ gritos

def voz(seg, tono, fuerza, garganta, aspereza=0.0, vibra=25.0, aire=0.1, ancho=0.35, temblor=0.01, fondo=0.4):
	"""Una garganta. `tono` (Hz) y `fuerza` (0 a 1) son curvas a lo largo del grito; `garganta`, sus
	resonancias [(Hz, volumen)]; `aspereza`, cuánto se corta la voz `vibra` veces por segundo."""
	t = tiempo(seg)
	n = len(t)
	f = curva(tono, n)
	baile = np.interp(t, np.arange(0, seg + 0.02, 0.012), azar.normal(0, temblor, int((seg + 0.02) / 0.012) + 2)[:len(np.arange(0, seg + 0.02, 0.012))])
	p = fase(f * (1 + baile), n)
	x = 0.75 * pulso(p, ancho) + 0.35 * pulso(p / 2, 0.5) * aspereza
	soplo = ruido(n, 11000)
	y = fondo * grave(x, 900)
	for centro, volumen in garganta:
		y = y + volumen * banda(x + soplo * aire * 2, centro * 0.75, centro * 1.33)
	y = y + soplo * aire * 0.25
	corte = 1 - aspereza * (0.5 + 0.5 * pulso(fase(vibra * (1 + baile * 8), n), 0.45))
	return y * escalones(curva(fuerza, n), 15) * grave(corte, 300, 1)


def juntar(*partes):
	"""[(segundo en que empieza, sonido, volumen)…]"""
	x = np.zeros(max(int(d * SRX) + len(s) for d, s, _ in partes))
	for d, s, v in partes:
		x[int(d * SRX):int(d * SRX) + len(s)] += s * v
	return x


def chasquidos(seg, por_segundo, f, largo=0.006):
	"""Chasquidos que se aceleran o frenan."""
	t = tiempo(seg)
	p = fase(curva(por_segundo, len(t)), len(t)) % 1 / curva(por_segundo, len(t))
	return banda(pulso(fase(f, len(t)), 0.5), f * 0.6, f * 1.5) * np.exp(-p / largo * 3)


def t_rey():
	# Caimán (bramido grave y con la boca casi cerrada) que acaba en rugido.
	return juntar((0, voz(0.55, [58, 66, 78], [0, 0.6, 0.8], [(210, 1.2), (480, 0.6)], 0.55, 21, 0.08), 1),
		(0.45, voz(1.15, [(0, 92), (0.2, 138), (0.6, 112), (1, 58)], [(0, 0.3), (0.12, 1), (0.6, 0.85), (1, 0)], [(330, 1.3), (760, 1.2), (1500, 0.5)], 0.6, 27, 0.35), 1.1))


def veloraz():
	# Halcón: tres chillidos ásperos que caen.
	grito = lambda a, b, s: voz(s, [(0, a * 0.8), (0.15, a), (1, b)], [(0, 0), (0.08, 1), (0.7, 0.8), (1, 0)], [(1900, 1.2), (3200, 0.9)], 0.45, 62, 0.25, 0.25, 0.015, 0.25)
	return juntar((0, grito(1250, 980, 0.16), 0.8), (0.2, grito(1350, 1000, 0.16), 0.9), (0.4, grito(1600, 820, 0.45), 1))


def carnivex():
	# Cocodrilo: bufido y ladrido grave.
	bufido = banda(ruido(int(0.4 * SRX), 12000), 900, 3800) * escalones(curva([0, 0.9, 0.5, 0.7], int(0.4 * SRX)))
	return juntar((0, bufido, 0.45), (0.34, voz(0.22, [130, 190, 120], [0.2, 1, 0], [(420, 1.2), (950, 0.9)], 0.35, 34, 0.25), 1),
		(0.6, voz(0.62, [(0, 130), (0.2, 205), (1, 74)], [(0, 0.2), (0.12, 1), (0.6, 0.7), (1, 0)], [(420, 1.3), (950, 0.9)], 0.5, 34, 0.3), 1.1))


def dracobeast():
	# Ciervo en celo: un bramido que sube, se rompe y termina en resoplido de fuego.
	fuego = grave(ruido(int(0.5 * SRX), 6000), 1800) * escalones(curva([(0, 0), (0.2, 1), (1, 0)], int(0.5 * SRX)))
	return juntar((0, voz(1.05, [(0, 150), (0.3, 330), (0.65, 380), (0.7, 250), (1, 170)], [(0, 0.2), (0.25, 0.9), (0.6, 1), (1, 0.2)], [(620, 1.2), (1300, 0.9)], 0.35, 38, 0.15), 1), (0.95, fuego, 0.8))


def mozza():
	# Orca y varano: lamento bajo el agua con burbujas.
	t = tiempo(1.15)
	onda = 1 + 0.07 * np.sin(2 * np.pi * 7 * t)
	lamento = voz(1.15, [(0, 190), (0.35, 420), (0.7, 300), (1, 150)], [(0, 0), (0.2, 1), (0.7, 0.8), (1, 0)], [(520, 1.3), (1050, 0.7)], 0.2, 16, 0.05, 0.5) * onda
	return juntar((0, grave(lamento, 2200), 1), (0.75, burbujas(0.55, 9, 260, 620), 0.45))


def ictiorey():
	# Delfín: chasquidos que se aceleran y dos silbidos.
	silbido = lambda a, b, c, s: triangulo(fase(curva([a, b, c], int(s * SRX)), int(s * SRX))) * escalones(curva([0, 1, 0.9, 0], int(s * SRX)))
	return juntar((0, chasquidos(0.36, [16, 85], 2400), 1.2), (0.36, silbido(950, 2300, 1700, 0.3), 0.8), (0.7, silbido(1500, 2700, 900, 0.42), 0.9))


def dunkletipus():
	# Pez sapo: dos zumbidos; y las placas de la mandíbula, que se cierran.
	zumbido = lambda s: voz(s, [104, 118, 110], [0, 1, 0.9, 0], [(260, 1.3), (640, 0.8)], 0.5, 44, 0.04, 0.2, 0.004)
	return juntar((0, zumbido(0.28), 0.9), (0.36, zumbido(0.5), 1), (0.92, tambor(700, 160, 0.16, 1.0), 1.4), (0.94, chip.palos(), 1.2))


def burbujas(seg, cuantas, desde, hasta):
	partes = []
	for d in np.linspace(0, seg - 0.09, cuantas) + azar.uniform(0, 0.02, cuantas):
		n = int(azar.uniform(0.05, 0.1) * SRX)
		f = azar.uniform(desde, hasta)
		partes.append((d, triangulo(fase(curva([f, f * 1.9], n), n) + 0.25) * escalones(curva([(0, 0), (0.15, 1), (1, 0)], n)), azar.uniform(0.6, 1)))
	return juntar(*partes)


def spirokraken():
	# Nautilo: chorros de agua y burbujas.
	chorro = lambda s, a, b: banda(ruido(int(s * SRX), 9000), a, b) * escalones(curva([(0, 0), (0.2, 1), (1, 0)], int(s * SRX)))
	return juntar((0, voz(0.4, [320, 130, 240], [0, 1, 0.6, 0], [(450, 1.2), (900, 0.6)], 0.5, 48, 0.2, 0.5), 1), (0.06, chorro(0.3, 500, 1800), 0.6),
		(0.42, voz(0.6, [260, 110, 90], [0, 1, 0.7, 0], [(380, 1.2), (800, 0.6)], 0.6, 40, 0.2, 0.5), 1.1), (0.45, chorro(0.5, 400, 1500), 0.6), (0.6, burbujas(0.6, 8, 300, 800), 0.6))


def trice():
	# Rinoceronte y toro: resoplido y mugido.
	n = int(0.2 * SRX)
	resoplido = banda(ruido(n, 9000), 350, 1500) * escalones(curva([(0, 0), (0.2, 1), (1, 0)], n))
	return juntar((0, resoplido, 1.1), (0.26, voz(1.0, [(0, 118), (0.3, 196), (0.7, 182), (1, 104)], [(0, 0), (0.15, 0.9), (0.7, 1), (1, 0)], [(420, 1.3), (830, 0.8)], 0.25, 30, 0.1), 1))


def parasiphon():
	# Su cresta era un tubo de casi 3 m: suena como un trombón.
	nota = lambda s, curva_f: voz(s, curva_f, [(0, 0), (0.1, 0.9), (0.75, 1), (1, 0)], [(330, 1.0), (560, 0.9), (900, 0.4)], 0.0, 20, 0.02, 0.4, 0.003, 0.7)
	return juntar((0, nota(0.42, [130, 147, 147]), 0.9), (0.44, nota(0.95, [(0, 160), (0.2, 196), (0.7, 196), (1, 140)]), 1))


def brontopress():
	# Elefante: el retumbo grave que se oye a kilómetros, con un canto de ballena encima.
	return juntar((0, voz(1.7, [(0, 70), (0.4, 98), (1, 62)], [(0, 0), (0.25, 1), (0.7, 0.9), (1, 0)], [(240, 1.4), (460, 1.0)], 0.35, 14, 0.04, fondo=0.08), 1),
		(0.25, voz(1.3, [(0, 170), (0.5, 262), (1, 180)], [(0, 0), (0.4, 0.8), (1, 0)], [(300, 1.0), (520, 0.6)], 0.0, 20, 0.02, 0.5, 0.004), 0.8))


def estegostrius():
	# Avestruz macho: dos golpes de buche y uno largo.
	buche = lambda s: voz(s, [(0, 118), (0.4, 165), (1, 128)], [(0, 0), (0.3, 1), (1, 0)], [(340, 1.5), (600, 0.6)], 0.0, 20, 0.02, 0.5, 0.004, 0.2)
	return juntar((0, buche(0.24), 0.85), (0.3, buche(0.24), 0.95), (0.62, buche(0.85), 1.1))


def saberbeast():
	# Tigre: rugido desgarrado.
	return juntar((0, voz(0.3, [90, 120], [0.1, 0.6], [(400, 1.0)], 0.7, 24, 0.2), 0.8),
		(0.26, voz(1.1, [(0, 190), (0.18, 310), (0.5, 235), (1, 105)], [(0, 0.4), (0.12, 1), (0.6, 0.8), (1, 0)], [(700, 1.3), (1400, 1.1), (2500, 0.5)], 0.5, 33, 0.45, 0.3, 0.02), 1.1))


def mamuthus():
	# Elefante: barrito de trompa.
	return juntar((0, voz(1.15, [(0, 330), (0.15, 620), (0.5, 700), (0.75, 610), (1, 420)], [(0, 0.2), (0.1, 1), (0.8, 0.9), (1, 0)], [(1000, 1.2), (1900, 1.0), (3000, 0.5)], 0.22, 46, 0.2, 0.22, 0.02, 0.5), 1),
		(0.95, voz(0.5, [84, 70], [0, 0.9, 0], [(240, 1.3)], 0.5, 22, 0.05), 0.9))


def arctodus():
	# Oso: gruñido que crece hasta el rugido más largo de todos.
	return juntar((0, voz(0.6, [64, 84], [0, 0.7], [(260, 1.3), (600, 0.6)], 0.65, 18, 0.15), 0.9),
		(0.5, voz(1.5, [(0, 104), (0.2, 176), (0.55, 150), (1, 62)], [(0, 0.4), (0.15, 1), (0.7, 0.9), (1, 0)], [(430, 1.4), (920, 1.1), (1800, 0.5)], 0.6, 23, 0.4, 0.35, 0.02), 1.15))


def a_8_bits(x):
	"""Sonido de consola: 11 025 Hz y pocos escalones."""
	x = np.repeat(x[::2], 2)
	return np.round(np.clip(x, -1, 1) * 24) / 24


# ------------------------------------------------------------------ gritos de Dino-dots 2 (Hito 4)
# Cada evolución suena como su forma anterior, pero más grave, más larga y con algo de su tipo nuevo.

def chispazo_electrico(seg, por_segundo=60):
	"""Crepitar de electricidad."""
	t = tiempo(seg)
	x = pulso(fase(curva([por_segundo, por_segundo * 1.6, por_segundo], len(t)), len(t)), 0.08) * ruido(len(t), 9000) * 3
	return banda(x, 1500, 7000) * escalones(curva([0, 1, 0.7, 0], len(t)))


def siseo(seg, f=6000):
	n = int(seg * SRX)
	return banda(ruido(n, 18000), f * 0.6, f * 1.6) * escalones(curva([(0, 0), (0.15, 1), (0.8, 0.8), (1, 0)], n))


def aullar(seg, tonos, aspereza=0.1):
	return voz(seg, tonos, [(0, 0), (0.2, 1), (0.8, 0.9), (1, 0)], [(700, 1.2), (1400, 0.7)], aspereza, 30, 0.12, 0.35, 0.006, 0.5)


def chillido(seg, a, b, garganta=((2100, 1.2), (3400, 0.8)), aspereza=0.45):
	return voz(seg, [(0, a * 0.85), (0.15, a), (1, b)], [(0, 0), (0.08, 1), (0.7, 0.8), (1, 0)], list(garganta), aspereza, 64, 0.25, 0.25, 0.015, 0.25)


def bramido(seg, tonos, garganta, aspereza=0.55, vibra=24, aire=0.25):
	return voz(seg, tonos, [(0, 0.3), (0.15, 1), (0.65, 0.85), (1, 0)], garganta, aspereza, vibra, aire, 0.3, 0.02)


def tintineo(seg, cuantos, f=3200):
	partes = [(0, np.zeros(int(seg * SRX)), 1)]
	for d in np.sort(azar.uniform(0, seg - 0.15, cuantos)):
		n = int(0.15 * SRX)
		fr = f * azar.uniform(0.8, 1.5)
		partes.append((d, triangulo(fase(fr, n)) * np.exp(-np.arange(n) / n * 6), azar.uniform(0.5, 1)))
	return juntar(*partes)


def t_doom():
	# El T-Rey adulto: el mismo bramido de caimán, más hondo, y un rugido que hace vibrar el metal.
	return juntar((0, voz(0.6, [46, 54, 64], [0, 0.7, 0.9], [(180, 1.3), (420, 0.7)], 0.65, 18, 0.1), 1),
		(0.5, bramido(1.35, [(0, 76), (0.2, 118), (0.6, 96), (1, 44)], [(280, 1.4), (640, 1.2), (1300, 0.6)], 0.65, 22, 0.4), 1.15), (0.6, yunque(), 0.25))


def uthabite():
	# Raptor eléctrico: chillido entrecortado que chisporrotea.
	return juntar((0, chillido(0.18, 1100, 900), 0.8), (0.22, chillido(0.55, 1500, 700), 1), (0.22, chispazo_electrico(0.6), 0.45))


def carnopress():
	# El Carnivex adulto: bufido largo y bramido de toro.
	bufido = banda(ruido(int(0.5 * SRX), 12000), 700, 3200) * escalones(curva([0, 0.9, 0.5, 0.7], int(0.5 * SRX)))
	return juntar((0, bufido, 0.5), (0.4, bramido(1.0, [(0, 100), (0.2, 160), (1, 62)], [(360, 1.3), (820, 0.9)]), 1.1))


def pyrobeast():
	# Dragón de fuego: bramido que sube y una llamarada.
	return juntar((0, voz(1.2, [(0, 120), (0.3, 280), (0.6, 330), (1, 140)], [(0, 0.2), (0.25, 0.9), (0.6, 1), (1, 0.2)], [(540, 1.2), (1150, 1.0)], 0.45, 32, 0.25), 1),
		(1.0, llamarada(0.6, [(0, 0), (0.2, 1), (1, 0)]), 0.8))


def deprax():
	# Pliosaurio: gruñido bajo el agua y burbujas.
	return juntar((0, grave(bramido(1.0, [(0, 80), (0.3, 130), (1, 60)], [(300, 1.3), (700, 0.7)], 0.6, 20, 0.1), 1500), 1.2), (0.7, burbujas(0.5, 8, 180, 450), 0.5))


def shastatitan():
	# Ictiosaurio gigante: canto de ballena que baja y sube.
	t = tiempo(1.6)
	canto = voz(1.6, [(0, 220), (0.3, 140), (0.6, 260), (1, 180)], [(0, 0), (0.2, 1), (0.8, 0.9), (1, 0)], [(450, 1.2), (900, 0.6)], 0.05, 16, 0.04, 0.5, 0.004, 0.6)
	return juntar((0, canto * (1 + 0.06 * np.sin(2 * np.pi * 5 * t[:len(canto)])), 1), (1.2, tintineo(0.5, 5, 2600), 0.3))


def xiphaudax():
	# Pez espada blindado: chasquidos de mandíbula y un zumbido de placas.
	return juntar((0, chasquidos(0.3, [30, 12], 1800), 1), (0.3, voz(0.6, [90, 110, 80], [0, 1, 0.8, 0], [(240, 1.2), (600, 0.8)], 0.6, 40, 0.05, 0.2, 0.004), 1), (0.85, yunque(), 0.5))


def gigactopus():
	# Pulpo gigante: gorgoteo grave y burbujas que chisporrotean.
	return juntar((0, voz(0.8, [(0, 180), (0.5, 80), (1, 60)], [0, 1, 0.7, 0], [(350, 1.3), (700, 0.6)], 0.7, 36, 0.3, 0.5), 1.1), (0.2, burbujas(0.8, 12, 160, 500), 0.6), (0.6, chispazo_electrico(0.4, 40), 0.3))


def styleaf():
	# Estiracosaurio: resoplido fuerte y mugido con hojas.
	n = int(0.25 * SRX)
	resoplido = banda(ruido(n, 9000), 300, 1400) * escalones(curva([(0, 0), (0.2, 1), (1, 0)], n))
	return juntar((0, resoplido, 1.2), (0.3, voz(1.2, [(0, 98), (0.3, 170), (0.7, 150), (1, 84)], [(0, 0), (0.15, 0.9), (0.7, 1), (1, 0)], [(380, 1.3), (780, 0.8)], 0.35, 26, 0.15), 1.1), (1.2, hojarasca(0.3), 0.4))


def lambeaurorus():
	# Lambeosaurio: su cresta suena como un cuerno, en tres notas que tiemblan como la aurora.
	nota_ = lambda s, f: voz(s, f, [(0, 0), (0.1, 0.9), (0.75, 1), (1, 0)], [(300, 1.0), (520, 0.9), (880, 0.5)], 0.0, 20, 0.02, 0.4, 0.004, 0.7)
	return juntar((0, nota_(0.4, [110, 123]), 0.9), (0.42, nota_(0.4, [147, 147]), 0.9), (0.84, nota_(0.9, [(0, 165), (0.7, 175), (1, 130)]), 1))


def diploquake():
	# Diplodoco: un retumbo que se siente más que se oye, y el suelo que tiembla.
	return juntar((0, voz(2.0, [(0, 52), (0.4, 74), (1, 46)], [(0, 0), (0.25, 1), (0.7, 0.9), (1, 0)], [(180, 1.5), (360, 1.0)], 0.4, 12, 0.04, fondo=0.1), 1.2), (0.3, tambor(90, 34, 1.2, 1.2), 0.8))


def mirambique():
	# Estegosaurio de las placas cargadas: buche grave y descargas.
	buche = lambda s: voz(s, [(0, 98), (0.4, 140), (1, 104)], [(0, 0), (0.3, 1), (1, 0)], [(300, 1.5), (560, 0.6)], 0.15, 20, 0.02, 0.5, 0.004, 0.25)
	return juntar((0, buche(0.3), 0.9), (0.36, buche(0.9), 1.1), (0.5, chispazo_electrico(0.6, 45), 0.35))


def meganflow():
	# Smilodon del trueno: rugido enorme que acaba en un chisporroteo eléctrico.
	return juntar((0, voz(0.3, [70, 100], [0.1, 0.6], [(340, 1.0)], 0.7, 22, 0.2), 0.8),
		(0.26, bramido(1.3, [(0, 160), (0.18, 270), (0.5, 205), (1, 84)], [(600, 1.3), (1200, 1.1), (2200, 0.5)], 0.55, 30, 0.45), 1.15), (1.1, chispazo_electrico(0.5, 50), 0.45))


def tundruthus():
	# Mamut de la tundra: barrito más grave y largo, con escarcha.
	return juntar((0, voz(1.35, [(0, 260), (0.15, 520), (0.5, 600), (0.75, 520), (1, 340)], [(0, 0.2), (0.1, 1), (0.8, 0.9), (1, 0)], [(850, 1.2), (1700, 1.0), (2700, 0.5)], 0.3, 40, 0.25, 0.22, 0.02, 0.5), 1),
		(1.15, voz(0.6, [70, 58], [0, 0.9, 0], [(200, 1.3)], 0.55, 20, 0.05), 0.9), (0.3, tintineo(0.8, 6), 0.25))


def angusurus():
	# Oso de anteojos adulto: el rugido del Arctodus, más ronco.
	return juntar((0, voz(0.7, [56, 74], [0, 0.7], [(230, 1.3), (520, 0.6)], 0.7, 16, 0.15), 0.9),
		(0.6, bramido(1.6, [(0, 92), (0.2, 160), (0.55, 132), (1, 52)], [(380, 1.4), (820, 1.1), (1600, 0.5)], 0.65, 21, 0.45), 1.15))


def pterocatcher():
	# Pterosaurio pescador: graznido de gaviota, dos veces.
	return juntar((0, chillido(0.25, 1300, 1700, ((1600, 1.2), (2800, 0.8)), 0.3), 0.9), (0.32, chillido(0.45, 1500, 1000, ((1600, 1.2), (2800, 0.8)), 0.35), 1))


def quetzalodon():
	# Quetzalcoatlus: graznido ronco y enorme, y el aire de sus alas.
	return juntar((0, voz(0.9, [(0, 420), (0.2, 520), (1, 300)], [(0, 0), (0.1, 1), (0.7, 0.8), (1, 0)], [(900, 1.3), (1800, 0.9)], 0.65, 30, 0.35, 0.3), 1), (0.6, soplo(0.6, 200, 900, [0, 1, 0], 6000), 0.6))


def phorusrhacos():
	# Ave del terror: retumbo de buche y chillido corto.
	return juntar((0, voz(0.45, [(0, 140), (0.5, 180), (1, 130)], [(0, 0), (0.3, 1), (1, 0)], [(360, 1.5), (650, 0.6)], 0.1, 20, 0.02, 0.5, 0.004, 0.3), 1),
		(0.5, chillido(0.4, 1700, 1100), 0.9))


def titanis():
	# Titanis: el retumbo más grave y un chillido desgarrado.
	return juntar((0, voz(0.6, [(0, 100), (0.5, 140), (1, 96)], [(0, 0), (0.3, 1), (1, 0)], [(300, 1.5), (560, 0.6)], 0.15, 20, 0.02, 0.5, 0.004, 0.3), 1.1),
		(0.62, chillido(0.6, 1400, 800, ((1800, 1.2), (3000, 0.8)), 0.6), 1))


def hieratorei():
	# Águila de Haast: chillido largo que cae.
	return juntar((0, chillido(0.2, 2200, 2000), 0.7), (0.25, chillido(0.7, 2500, 1500), 1))


def argelenken():
	# Argentavis dorado: chillido más grave, con brillo metálico.
	return juntar((0, chillido(0.25, 1700, 1500), 0.8), (0.3, chillido(0.9, 2000, 1100, ((1600, 1.3), (2700, 0.9)), 0.55), 1), (0.4, yunque(), 0.2))


def voltardilla():
	# Ardilla eléctrica: parloteo rápido y un chispazo.
	parloteo = juntar(*[(i * 0.07, voz(0.05, [2400, 2800], [0, 1, 0], [(2600, 1.2)], 0.1, 50, 0.1, 0.3), 0.8) for i in range(6)])
	return juntar((0, parloteo, 1), (0.45, chispazo_electrico(0.3, 80), 0.6))


def fulgopetauro():
	# Petauro: ladridos agudos y descargas.
	ladrido = lambda: voz(0.12, [1500, 1900, 1300], [0, 1, 0], [(1800, 1.2), (3000, 0.7)], 0.3, 50, 0.15, 0.3)
	return juntar(*[(i * 0.16, ladrido(), 1) for i in range(4)], (0.2, chispazo_electrico(0.6, 70), 0.5))


def criolophus():
	# Criolophosaurio: siseo helado y chillido de raptor.
	return juntar((0, siseo(0.35, 5000), 0.6), (0.3, chillido(0.5, 900, 650, ((1400, 1.2), (2400, 0.8)), 0.5), 1), (0.6, tintineo(0.4, 4), 0.3))


def glacitaurus():
	# Glacitauro: rugido grave que hace crujir el hielo.
	return juntar((0, bramido(1.2, [(0, 90), (0.2, 150), (0.6, 120), (1, 60)], [(320, 1.4), (760, 1.1)], 0.6, 24, 0.35), 1.1), (0.9, crujido(0.5, 14, 1400), 0.7), (1.0, tintineo(0.5, 6), 0.4))


def pachydomo():
	# Paquicefalosaurio: gruñido corto y el golpe de su cráneo.
	return juntar((0, voz(0.5, [(0, 120), (0.3, 170), (1, 100)], [0, 1, 0.6, 0], [(380, 1.3), (850, 0.7)], 0.5, 30, 0.2), 1), (0.55, tambor(260, 70, 0.3, 1.3), 1.2), (0.55, chip.palos(), 1))


def stygiferro():
	# Stygimoloch de hierro: gruñido más grave y un golpe metálico.
	return juntar((0, voz(0.6, [(0, 96), (0.3, 140), (1, 80)], [0, 1, 0.6, 0], [(320, 1.3), (720, 0.7)], 0.6, 26, 0.2), 1), (0.65, choque(1.2), 1), (0.65, yunque(), 0.7))


def minmetal():
	# Anquilosaurio joven: gruñido bajo y placas que suenan.
	return juntar((0, voz(0.7, [80, 100, 70], [0, 1, 0.7, 0], [(260, 1.3), (600, 0.6)], 0.55, 22, 0.1), 1), (0.6, yunque(), 0.5))


def ankylomaza():
	# Anquilosaurio: quejido grave y el golpe de la maza.
	return juntar((0, voz(1.0, [(0, 64), (0.4, 86), (1, 56)], [0, 1, 0.8, 0], [(220, 1.4), (500, 0.8)], 0.6, 18, 0.1), 1.1), (0.95, tambor(160, 44, 0.4, 1.4), 1.2), (0.95, yunque(), 0.6))


def truenolobo():
	# Lobo de trueno: un aullido corto y un trueno lejano.
	return juntar((0, aullar(1.0, [(0, 380), (0.2, 520), (0.8, 500), (1, 360)]), 1), (0.7, grave(ruido(int(0.8 * SRX), 1200), 300) * escalones(curva([0, 1, 0.4, 0], int(0.8 * SRX))), 0.9))


def aenoborus():
	# Lobo gigante del norte: el aullido largo, con otro lobo que contesta.
	return juntar((0, aullar(1.6, [(0, 300), (0.15, 460), (0.75, 440), (1, 300)], 0.15), 1), (0.6, aullar(1.1, [(0, 520), (0.2, 640), (1, 500)]), 0.4))


def manglespino():
	# Espinosaurio joven: gorgoteo de cocodrilo.
	return juntar((0, voz(0.7, [(0, 140), (0.3, 200), (1, 110)], [0, 1, 0.7, 0], [(420, 1.3), (900, 0.8)], 0.55, 30, 0.2), 1), (0.4, burbujas(0.4, 6, 200, 500), 0.4))


def deltaspino():
	# Espinosaurio: bramido de cocodrilo gigante sobre el agua.
	return juntar((0, bramido(1.3, [(0, 100), (0.2, 170), (0.6, 140), (1, 70)], [(380, 1.4), (850, 1.0)], 0.55, 26, 0.3), 1.1), (1.0, salpicon(0.5), 0.6))


def ferroboa():
	# Boa de hierro: siseo largo y escamas que raspan.
	return juntar((0, siseo(1.1, 5200), 1), (0.3, crujido(0.6, 10, 1800), 0.4))


def tormentoboa():
	# Boa de la tormenta: siseo y una descarga.
	return juntar((0, siseo(1.0, 4600), 1), (0.4, chispazo_electrico(0.7, 50), 0.6), (0.9, yunque(), 0.25))


def elasmodraco():
	# Elasmosaurio dragón: llamada larga y triste que resuena en el agua.
	return juntar((0, voz(1.6, [(0, 260), (0.3, 340), (0.7, 300), (1, 200)], [(0, 0), (0.2, 1), (0.8, 0.8), (1, 0)], [(520, 1.2), (1100, 0.8)], 0.2, 22, 0.08, 0.45, 0.006, 0.5), 1),
		(0.45, voz(1.2, [(0, 260), (0.4, 330), (1, 200)], [0, 0.5, 0], [(520, 1.2)], 0.1, 22, 0.05, 0.45), 0.3))


def yutyrano():
	# Yutyrannus, rey del hielo: el rugido más grande del juego, con el viento helado.
	return juntar((0, voz(0.7, [42, 52, 62], [0, 0.7, 0.9], [(160, 1.3), (380, 0.7)], 0.7, 16, 0.1), 1),
		(0.55, bramido(1.8, [(0, 70), (0.2, 110), (0.6, 92), (1, 40)], [(260, 1.5), (600, 1.3), (1200, 0.7)], 0.7, 20, 0.5), 1.2), (0.6, siseo(1.4, 2500), 0.35), (1.4, tintineo(0.8, 8, 2600), 0.4))


def lavasuchus():
	# Cocodrilo de lava: bramido infrasónico y lava que burbujea.
	return juntar((0, bramido(1.5, [(0, 60), (0.3, 90), (1, 50)], [(220, 1.5), (480, 1.0)], 0.6, 18, 0.15), 1.2), (0.2, burbujas(1.0, 12, 60, 150), 0.8), (0.8, crepitar(0.6, 30), 0.4))


def silvatherium():
	# Sivatherium del bosque: mugido muy grave y las hojas que se mueven.
	return juntar((0, voz(1.5, [(0, 80), (0.3, 120), (0.7, 110), (1, 70)], [(0, 0), (0.2, 1), (0.7, 0.9), (1, 0)], [(300, 1.4), (620, 0.9)], 0.3, 18, 0.1), 1.1), (0.4, hojarasca(0.9, 0.05, 1800), 0.5))


def gigantopitlan():
	# Gigantopiteco: se golpea el pecho y ruge.
	golpes = [(i * 0.11, tambor(200, 90, 0.12, 1.2), 1) for i in range(6)]
	return juntar(*golpes, (0.75, bramido(1.1, [(0, 140), (0.2, 260), (0.6, 200), (1, 100)], [(500, 1.3), (1100, 1.0)], 0.6, 28, 0.4), 1.1))


# Dinos de las rutas legendarias (2026-12-19)

def komodo():
	# Dragón de Komodo: siseo grave con la boca abierta y un gruñido de garganta.
	return juntar((0, siseo(0.9, 2600), 1), (0.15, voz(0.6, [(0, 70), (0.5, 85), (1, 60)], [0, 0.8, 0.6, 0], [(260, 1.2), (600, 0.6)], 0.6, 20, 0.5), 0.6))


def megalania():
	# Varano gigante: siseo enorme con un bramido de dragón por debajo.
	return juntar((0, siseo(1.2, 2000), 1), (0.1, bramido(1.1, [(0, 60), (0.3, 95), (1, 50)], [(240, 1.4), (520, 1.0)], 0.6, 20, 0.4), 0.9), (0.9, siseo(0.4, 3500), 0.5))


def beipiaosaurus():
	# Terizinosaurio emplumado: arrullo de ave, dos veces, y la estática de sus plumas.
	return juntar((0, voz(0.35, [(0, 420), (0.5, 520), (1, 380)], [0, 1, 0], [(900, 1.2), (1800, 0.6)], 0.1, 25, 0.1, 0.4), 0.9),
		(0.38, voz(0.5, [(0, 480), (0.4, 600), (1, 340)], [0, 1, 0.7, 0], [(900, 1.2), (1800, 0.6)], 0.15, 25, 0.1, 0.4), 1), (0.6, chispazo_electrico(0.4, 50), 0.4))


def therizinosaurus():
	# Terizinosaurio gigante: bocinazo hondo de buche, como de ave enorme, y un trueno detrás.
	n = int(0.7 * SRX)
	return juntar((0, voz(1.2, [(0, 110), (0.2, 150), (0.7, 135), (1, 90)], [(0, 0), (0.15, 1), (0.75, 0.85), (1, 0)], [(330, 1.5), (700, 0.8)], 0.2, 20, 0.05, 0.5, 0.004, 0.4), 1.1),
		(0.3, chispazo_electrico(0.6, 45), 0.35), (0.9, grave(ruido(n, 1200), 300) * escalones(curva([0, 1, 0.4, 0], n)), 0.8))


def jabalodon():
	# Jabalí: gruñidos cortos, un chillido y un resoplido de fuego.
	return juntar(*[(i * 0.2, voz(0.16, [150 + i * 15, 180 + i * 15, 135], [0, 1, 0], [(500, 1.3), (1100, 0.7)], 0.7, 40, 0.3), 0.9) for i in range(3)],
		(0.62, voz(0.45, [(0, 500), (0.3, 800), (1, 600)], [0, 1, 0.6, 0], [(1200, 1.2), (2400, 0.7)], 0.6, 55, 0.4), 0.8), (0.75, llamarada(0.4, [0.3, 1, 0]), 0.5))


def entherror():
	# Entelodonte: dos gruñidos y un rugido gutural de cerdo gigante, con fuego por la nariz.
	return juntar(*[(i * 0.18, voz(0.16, [100, 125, 95], [0, 1, 0], [(380, 1.4), (850, 0.8)], 0.7, 30, 0.3), 0.9) for i in range(2)],
		(0.4, bramido(1.1, [(0, 110), (0.2, 190), (0.6, 160), (1, 80)], [(420, 1.4), (950, 1.0), (1900, 0.4)], 0.7, 30, 0.45), 1.1), (0.5, llamarada(0.6, [0.2, 1, 0.6, 0]), 0.5))


def wakaleo():
	# León marsupial pequeño: chillido ronco, como el del demonio de Tasmania.
	return juntar((0, voz(0.25, [200, 260], [0.2, 1], [(700, 1.2), (1500, 0.8)], 0.8, 45, 0.4), 0.8),
		(0.22, voz(0.7, [(0, 330), (0.2, 420), (0.7, 380), (1, 260)], [(0, 0.4), (0.1, 1), (0.7, 0.8), (1, 0)], [(900, 1.3), (1900, 1.0), (3000, 0.5)], 0.75, 50, 0.5, 0.3, 0.02), 1))


def thylacoleo():
	# León marsupial: gruñido hondo y un rugido ronco.
	return juntar((0, voz(0.5, [80, 105], [0, 0.8], [(320, 1.3), (700, 0.6)], 0.75, 20, 0.2), 0.9),
		(0.45, bramido(1.2, [(0, 170), (0.2, 260), (0.6, 220), (1, 110)], [(650, 1.3), (1300, 1.1), (2400, 0.5)], 0.7, 36, 0.5), 1.1))


GRITOS = [t_rey, veloraz, carnivex, dracobeast, mozza, ictiorey, dunkletipus, spirokraken, trice, parasiphon,
	brontopress, estegostrius, saberbeast, mamuthus, arctodus,
	t_doom, uthabite, carnopress, pyrobeast, deprax, shastatitan, xiphaudax, gigactopus, styleaf, lambeaurorus,
	diploquake, mirambique, meganflow, tundruthus, angusurus, pterocatcher, quetzalodon, phorusrhacos, titanis,
	hieratorei, argelenken, voltardilla, fulgopetauro, criolophus, glacitaurus, pachydomo, stygiferro, minmetal,
	ankylomaza, truenolobo, aenoborus, manglespino, deltaspino, ferroboa, tormentoboa, elasmodraco, yutyrano,
	lavasuchus, silvatherium, gigantopitlan, komodo, megalania, beipiaosaurus, therizinosaurus, jabalodon,
	entherror, wakaleo, thylacoleo]


# ------------------------------------------------------------------ efectos

def notas(instrumento, partitura, paso=0.075):
	"""Melodía corta: "C5:1 E5:1 G5:3"."""
	partes, i = [], 0
	for pieza in partitura.split():
		nota, largo = pieza.split(":")
		if nota != ".":
			partes.append((i * paso, instrumento(chip.hz(nota), int(largo) * paso * 0.95), 1))
		i += int(largo)
	return juntar(*partes)


def soplo(seg, bajo, alto, fuerza, f=14000):
	n = int(seg * SRX)
	return banda(ruido(n, f), bajo, alto) * escalones(curva(fuerza, n))


def barrido(seg, tono, fuerza, onda=pulso):
	n = int(seg * SRX)
	return onda(fase(curva(tono, n), n)) * escalones(curva(fuerza, n))


EFECTOS = {
	# Menús
	"cursor": lambda: chip.palos(),
	"aceptar": lambda: notas(chip.hueso, "A4:1 D5:1", 0.05),
	"cancelar": lambda: notas(chip.hueso, "D5:1 G4:1", 0.05),
	"texto": lambda: notas(chip.hueso, "D5:1"),
	"menu": lambda: notas(chip.hueso, "D4:1 A4:1 D5:1", 0.045),
	"guardar": lambda: notas(chip.flauta, "D5:1 F5:1 A5:1 D6:3", 0.09),
	"monedas": lambda: juntar((0, notas(chip.hueso, "A5:1 E6:1", 0.06), 1), (0, chip.palos(), 0.6), (0.06, chip.palos(), 0.6)),
	"objeto": lambda: notas(chip.flauta, "G4:1 C5:1 E5:1 G5:3"),
	"curar": lambda: notas(chip.flauta, "C5:1 E5:1 G5:1 A5:1 C6:4", 0.1),
	"se_une": lambda: juntar((0, notas(chip.cuerno, "C5:1 C5:1 C5:1 E5:2 D5:1 E5:1 G5:5", 0.1), 1), (0, tambor(190, 82, 0.3), 0.9), (0.3, tambor(190, 82, 0.3), 0.9), (0.7, tambor(150, 52, 0.5), 1.1)),
	"derrota": lambda: juntar((0, notas(chip.flauta, "A4:3 G4:3 F4:3 D4:8", 0.13), 1), (0, tambor(150, 52, 0.5), 0.9), (1.17, tambor(150, 52, 0.6), 0.9)),
	"paso": lambda: soplo(0.16, 300, 1600, [(0, 0), (0.3, 1), (1, 0)], 7000),
	# Combate
	"golpe": lambda: juntar((0, tambor(330, 90, 0.2, 1.1), 1), (0, soplo(0.12, 500, 3000, [1, 0.4, 0]), 0.9)),
	"golpe_fuerte": lambda: juntar((0, tambor(380, 48, 0.42, 1.4), 1.2), (0, soplo(0.3, 300, 3500, [1, 0.6, 0.2, 0]), 1.2), (0.07, tambor(260, 60, 0.3, 1), 0.8)),
	"entrar": lambda: juntar((0, barrido(0.18, [220, 640], [0.3, 1, 0], triangulo), 0.7), (0.12, soplo(0.2, 600, 4000, [1, 0.3, 0]), 0.6)),
	"quemado": lambda: soplo(0.55, 900, 5000, [(0, 0), (0.1, 1), (0.4, 0.5), (0.6, 0.8), (1, 0)], 8000),
	# Dino-dots 2: la barra de experiencia se llena y el dino sube de nivel (GDD 6.1)
	"experiencia": lambda: barrido(0.45, [500, 1400], [0.2, 0.6, 0.4, 0], triangulo),
	# Evolución (GDD 6.2): un brillo que sube mientras el dino cambia, y la fanfarria al terminar
	"evolucion": lambda: juntar(
		(0, notas(chip.flauta, "C5:1 E5:1 G5:1 C6:1 " * 4 + "D5:1 F#5:1 A5:1 D6:1 " * 4 + "E5:1 G#5:1 B5:1 E6:1 " * 4, 0.08), 0.8),
		(0, barrido(3.9, [200, 900], [0, 0.4, 0.6, 0.8, 0], triangulo), 0.5)),
	"evolucion_fin": lambda: juntar(
		(0, notas(chip.cuerno, "C5:2 E5:2 G5:2 C6:2 B5:1 C6:1 E6:6", 0.09), 1),
		(0, tambor(190, 82, 0.3), 0.8), (0.36, tambor(190, 82, 0.3), 0.8), (0.72, tambor(150, 52, 0.5), 1.0)),
	"subir_nivel": lambda: juntar((0, notas(chip.flauta, "G4:1 C5:1 E5:1 G5:1 E5:1 G5:1 C6:5", 0.075), 1), (0, tambor(190, 82, 0.3), 0.7), (0.45, tambor(190, 82, 0.3), 0.7)),
	# Hito 6: redes y huida (objetos.md, Redes; GDD 6.3.2)
	"red_lanzar": lambda: juntar((0, soplo(0.3, 500, 3500, [(0, 0), (0.4, 1), (1, 0)], 8000), 0.9), (0.24, tambor(220, 90, 0.16, 0.8), 0.8)),
	"red_sacudida": lambda: juntar((0, chip.palos(), 0.9), (0.05, tambor(180, 110, 0.1, 0.6), 0.6)),
	"red_rota": lambda: juntar((0, soplo(0.22, 1500, 7000, [1, 0.5, 0], 12000), 1), (0, chip.palos(), 0.8), (0.04, chip.palos(), 0.7), (0.09, chip.palos(), 0.6)),
	"atrapado": lambda: juntar((0, notas(chip.cuerno, "G4:1 C5:1 E5:1 G5:2 E5:1 G5:5", 0.09), 1), (0, tambor(190, 82, 0.3), 0.8), (0.45, tambor(150, 52, 0.5), 1.0)),
	"huir": lambda: juntar(*[(i * 0.09, soplo(0.08, 300, 1800, [(0, 0), (0.3, 1), (1, 0)], 7000), 0.8) for i in range(5)]),
	# Combate: una estadística sube (barridos que trepan y brillan) o baja (barridos que caen)
	"etapa_sube": lambda: juntar(*[(i * 0.11, barrido(0.17, [420 + i * 160, 980 + i * 220], [0, 1, 0.3, 0], triangulo), 0.8) for i in range(4)],
			(0.3, tintineo(0.5, 5, 3600), 0.35)),
	"etapa_baja": lambda: juntar(*[(i * 0.12, barrido(0.19, [1050 - i * 170, 380 - i * 60], [0, 1, 0.3, 0], triangulo), 0.8) for i in range(4)],
			(0.05, soplo(0.6, 200, 900, [(0, 0), (0.3, 1), (1, 0)], 5000), 0.4)),
	# Sekita (CinematicaSekita): nada de fanfarrias. Los hilos de los premios suenan desafinados, un retumbo que sube desde la
	# piedra, el estallido con un coro torcido, su carcajada con eco y la despedida que se apaga.
	"sekita_premios": lambda: juntar(*[(i * 0.16, chip.litofono(chip.hz(n), 1), 0.55) for i, n in enumerate(["D5", "G#5", "C#6", "D6", "G#4", "A5", "D#6", "C#5"])],
			(0, eco(barrido(2.6, [73, 70], [0, 0.5, 0.8, 0.6], triangulo) + barrido(2.6, [77.8, 75], [0, 0.4, 0.7, 0.5], triangulo), 0.3, 0.4), 0.7)),
	# Emboscada de magma: el dino se hunde en un charco de lava (gorgoteo grave que se traga) y sale de él.
	"sumergirse_lava": lambda: juntar((0, burbujas(0.35, 7, 70, 180), 0.9), (0.1, retumbo(0.5, 200), 0.8),
		(0.25, soplo(0.9, 90, 600, [(0, 0), (0.2, 1), (0.7, 0.6), (1, 0)], 3000), 1.1), (0.3, burbujas(0.9, 16, 45, 120), 1.1), (1.0, tambor(120, 40, 0.4, 0.7), 0.8)),
	"salir_lava": lambda: juntar((0, burbujas(0.3, 8, 60, 160), 1), (0.1, soplo(0.5, 150, 900, [(0, 0), (0.3, 1), (1, 0)], 4500), 1), (0.1, retumbo(0.4, 220), 0.6)),
	"sekita_retumbo": lambda: juntar((0, rugido_tierra(2.6, [0, 0.3, 0.8, 1, 0.2]), 1.1),
			(0, barrido(2.6, [36.7, 34], [0, 0.4, 0.9, 1, 0], pulso), 0.35), (0, barrido(2.6, [38.9, 36], [0, 0.4, 0.9, 1, 0], pulso), 0.3),
			(0.4, soplo(2.0, 300, 1800, [(0, 0), (0.8, 0.6), (1, 0)], 6000), 0.4)),
	"sekita_aparece": lambda: juntar((0, tambor(110, 30, 1.6, 1.6), 1.4), (0, soplo(1.4, 80, 2500, [1, 0.5, 0.2, 0]), 1.1),
			(0.05, chip.coro(chip.hz("D3"), 2.4, (500, 900)), 0.5), (0.05, chip.coro(chip.hz("G#3"), 2.4, (500, 900)), 0.45),
			(0.05, chip.coro(chip.hz("A3"), 2.4, (500, 900)), 0.35), (0.05, rugido_tierra(2.6, [1, 0.6, 0.2, 0]), 0.9)),
	"sekita_risa": lambda: juntar((0, tambor(90, 32, 1.0, 1.2), 1.0), (0.1, eco(risa(), 0.32, 0.45, 3), 1.0)),
	"sekita_se_va": lambda: juntar((0, barrido(3.0, [880, 196], [0, 0.6, 0.4, 0], triangulo), 0.35), (0, barrido(3.0, [932, 207], [0, 0.5, 0.3, 0], triangulo), 0.25),
			(0, soplo(3.0, 400, 5000, [(0, 0), (0.3, 0.7), (1, 0)], 9000), 0.45), (0.2, tintineo(2.4, 12, 2600), 0.3),
			(0, rugido_tierra(3.0, [0.6, 0.3, 0]), 0.6)),
}


def rugido_tierra(seg, fuerza):
	"""La tierra que ruge: ruido muy grave que ondula."""
	n = int(seg * SRX)
	t = np.arange(n) / SRX
	return banda(ruido(n, 1500), 30, 160) * 2.2 * escalones(curva(fuerza, n)) * (0.75 + 0.25 * np.sin(2 * np.pi * 5.5 * t))


def eco(x, retraso, caida, veces=4):
	"""El sonido y sus rebotes en la cima."""
	return juntar(*[(i * retraso, x, caida ** i) for i in range(veces + 1)])


def risa():
	"""Ja, ja, ja, ja, jaaa: una voz grave que baja, cortada en golpes."""
	jas = []
	for i, (tono, largo) in enumerate([(150, 0.13), (146, 0.13), (140, 0.13), (134, 0.14), (128, 0.14), (120, 0.36)]):
		jas.append((i * 0.19, voz(largo, [tono * 1.05, tono, tono * 0.92], [(0, 0), (0.12, 1), (0.6, 0.8), (1, 0)],
				[(720, 1.3), (1150, 0.9), (2500, 0.3)], 0.25, 30, 0.35, 0.35, 0.012, 0.5), 1))
	return juntar(*jas)


# Se oyen a cada rato: más bajos.
SUAVES = {"cursor": 0.07, "texto": 0.05, "paso": 0.1, "aceptar": 0.1, "cancelar": 0.1, "menu": 0.12}


# ------------------------------------------------------------------ ambiente (al 75 %: canal "Ambiente")

def crepitar(seg, por_segundo):
	x = np.zeros(int(seg * SRX))
	for _ in range(int(seg * por_segundo)):
		n = int(azar.uniform(0.002, 0.012) * SRX)
		i = azar.integers(0, len(x) - n)
		x[i:i + n] += azar.choice([-1, 1]) * ruido(n, azar.uniform(3000, 14000)) * np.exp(-np.arange(n) / n * 4) * azar.uniform(0.2, 1) ** 2
	return x


def en_bucle(x, cruce=0.6):
	"""Funde el final con el principio."""
	n = int(cruce * SRX)
	sube = np.sqrt(np.linspace(0, 1, n))
	x = x.copy()
	x[:n] = x[:n] * sube + x[-n:] * sube[::-1]
	return x[:-n][:(len(x) - n) // chip.X * chip.X]


def vaiven(seg, minimo, por_segundo):
	"""Sube y baja al azar entre `minimo` y 1."""
	puntos = azar.uniform(minimo, 1, max(2, int(seg * por_segundo)))
	return np.interp(np.linspace(0, len(puntos) - 1, int(seg * SRX)), np.arange(len(puntos)), puntos)


def fondo(seg, f, corte):
	return grave(ruido(int(seg * SRX), f), corte)


def lava():
	s = 8.6
	return fondo(s, 900, 160) * 1.5 * vaiven(s, 0.5, 2) + banda(ruido(int(s * SRX), 5000), 250, 900) * 0.12 * vaiven(s, 0.2, 3) \
		+ np.resize(burbujas(s - 0.2, 26, 55, 130), int(s * SRX)) * 0.9


def fuego():
	s = 6.6
	return fondo(s, 2500, 420) * 0.5 * vaiven(s, 0.5, 5) + crepitar(s, 26) * 1.1


def pajaros():
	s = 12.6
	x = banda(ruido(int(s * SRX), 12000), 300, 1100) * 0.07 * vaiven(s, 0.3, 1)
	for d in (0.9, 1.3, 4.2, 6.6, 6.9, 7.2, 10.4):
		f = azar.uniform(1500, 2500)
		trino = juntar(*[(i * 0.09, barrido(0.07, [f, f * 1.35, f * 1.1], [0, 1, 0], triangulo), 1) for i in range(azar.integers(2, 5))])
		x[int(d * SRX):int(d * SRX) + len(trino)] += trino * azar.uniform(0.15, 0.4)
	return x


def grillos():
	s = 8.6
	t = tiempo(s)
	canto = pulso(fase(3900, len(t)), 0.5) * (np.sin(2 * np.pi * 27 * t) > 0.1) * ((t % 1.1) < 0.45)
	return grave(canto, 5500) * 0.3 + banda(ruido(len(t), 12000), 250, 900) * 0.08 * vaiven(s, 0.3, 1)


def viento():
	s = 10.6
	fuerza = vaiven(s, 0.15, 0.9)
	return banda(ruido(int(s * SRX), 12000), 250, 700) * fuerza + banda(ruido(int(s * SRX), 12000), 750, 1100, 2) * 0.6 * fuerza ** 2


def temblor():
	s = 3.4
	return fondo(s, 700, 190) * 2 * vaiven(s, 0.4, 9) + crepitar(s, 14) * 0.25 + banda(ruido(int(s * SRX), 900), 150, 420) * 0.5 * vaiven(s, 0.3, 6)


def viento_helado():
	"""Invierno volcánico (cinemática de Dino-dots 2): más agudo que el viento, con silbidos."""
	s = 10.6
	fuerza = vaiven(s, 0.2, 0.7)
	silbido = sum(barrido(s, [f, f * 1.08, f * 0.95, f], [0, 0.6, 0.3, 0.7, 0], triangulo) for f in (880, 1310))
	return banda(ruido(int(s * SRX), 14000), 600, 1800) * 0.8 * fuerza + 0.05 * silbido * fuerza


def viento_caliente():
	"""El mundo que arde: viento grave con brasas que crepitan."""
	s = 10.6
	fuerza = vaiven(s, 0.3, 0.8)
	return banda(ruido(int(s * SRX), 9000), 150, 500) * 1.2 * fuerza + crepitar(s, 9) * 0.35


def tambor_lejano():
	"""La música de la tribu, lejos: tambores amortiguados."""
	s = 4.0
	x = np.zeros(int(s * SRX))
	for d, f in [(0, 0.9), (0.75, 0.5), (1.0, 0.7), (2.0, 0.9), (2.75, 0.5), (3.0, 0.5), (3.25, 0.7)]:
		golpe = grave(tambor(150, 52, 0.5), 600) * f * 0.6
		x[int(d * SRX):int(d * SRX) + len(golpe)] += golpe[:len(x) - int(d * SRX)]
	return x


# --- Ambiente de las zonas de Dino-dots 2 (la tundra usa viento_helado y los volcanes viento_caliente)

def bosque():
	"""Hojas que se mueven, pájaros a lo lejos y un pájaro carpintero."""
	s = 12.6
	x = pajaros() * 0.8
	x += banda(ruido(int(s * SRX), 14000), 2500, 6000) * 0.05 * vaiven(s, 0.1, 1.5) ** 2
	for d in (2.3, 8.1):
		for i in range(azar.integers(5, 9)):
			golpe = chip.palos() * 0.35 * (1 - i * 0.06)
			j = int((d + i * 0.07) * SRX)
			x[j:j + len(golpe)] += golpe
	return x


def rio():
	"""Agua que corre, burbujas y ranas que croan."""
	s = 10.6
	n = int(s * SRX)
	x = banda(ruido(n, 14000), 300, 1400) * 0.5 * vaiven(s, 0.6, 6) + banda(ruido(n, 14000), 1800, 4200) * 0.12 * vaiven(s, 0.3, 9)
	x += np.resize(burbujas(s - 0.2, 30, 300, 900), n) * 0.25
	for d in (1.4, 1.75, 5.9, 6.2, 6.5, 9.1):
		t = tiempo(0.16)
		croar = banda(pulso(fase(curva([140, 110], len(t)), len(t)), 0.3), 300, 900) * escalones(np.sin(np.pi * t / 0.16) * (np.sin(2 * np.pi * 38 * t) > -0.2))
		j = int(d * SRX)
		x[j:j + len(croar)] += croar * 0.5
	return x


def desierto():
	"""Viento seco que arrastra arena y cigarras que chirrían a ratos."""
	s = 10.6
	n = int(s * SRX)
	t = tiempo(s)
	fuerza = vaiven(s, 0.2, 0.8)
	x = banda(ruido(n, 12000), 400, 1100) * 0.7 * fuerza + agudo(ruido(n, 16000), 5000) * 0.08 * fuerza ** 2
	cigarra = pulso(fase(4600, n), 0.5) * (np.sin(2 * np.pi * 45 * t) > 0) * ((t % 5.3) > 2.6) * np.clip(np.sin(np.pi * ((t % 5.3) - 2.6) / 2.7), 0, 1)
	return x + grave(cigarra, 6500) * 0.12


def cueva_cristal():
	"""Pueblo Espejismo: gotas que caen en charcos, un zumbido hondo y los cristales que tintinean."""
	s = 9.6
	n = int(s * SRX)
	x = fondo(s, 600, 140) * 0.8 * vaiven(s, 0.6, 0.5)
	for d in np.sort(azar.uniform(0, s - 0.6, 11)):
		f = azar.uniform(900, 1700)
		t = tiempo(0.3)
		gota = np.sin(2 * np.pi * fase(curva([f, f * 1.6], len(t)), len(t))) * escalones(np.exp(-t * 18))
		j = int(d * SRX)
		x[j:j + len(gota)] += gota * azar.uniform(0.2, 0.45)
	for d in (3.1, 7.4):
		brillo = tintineo(0.8, 5, 4200)
		j = int(d * SRX)
		x[j:j + len(brillo)] += brillo * 0.12
	return x


BUCLES = {"lava": lava, "fuego": fuego, "pajaros": pajaros, "grillos": grillos, "viento": viento, "temblor": temblor,
		  "viento_helado": viento_helado, "viento_caliente": viento_caliente, "tambor_lejano": tambor_lejano,
		  "bosque": bosque, "rio": rio, "desierto": desierto, "cueva_cristal": cueva_cristal}
# Sueltos, para las cinemáticas.
SUELTOS = {
	"salpicar": lambda: juntar((0, soplo(1.0, 250, 1500, [(0, 0), (0.1, 1), (0.4, 0.5), (1, 0)], 7000), 1), (0, tambor(170, 45, 0.5, 0.8), 1.1), (0.25, burbujas(0.9, 12, 120, 380), 0.6)),
	"destello": lambda: juntar((0, barrido(0.5, [200, 2400], [0.2, 1], triangulo), 0.5), (0.45, grave(ruido(int(1.6 * SRX), 5000), 1400) * escalones(curva([(0, 1), (0.2, 0.7), (1, 0)], int(1.6 * SRX))), 1.5), (0.45, tambor(220, 34, 1.2, 1.2), 1.4)),
	"apagar": lambda: soplo(1.3, 1200, 6000, [(0, 0), (0.08, 1), (0.3, 0.6), (1, 0)], 16000),
	"piedra": lambda: juntar(*[(i * 0.11, soplo(0.07, 600, 2000, [0, 1, 0]), 0.5) for i in range(10)], (1.1, chip.palos(), 1.3), (1.2, chip.palos(), 0.7)),
	# Cinemática inicial de Dino-dots 2 (cinematica.md)
	"erupcion": lambda: juntar((0, explosion(1.6), 1.3), (0.1, retumbo(2.6, 200), 1.0), (0.3, crepitar(2.0, 30), 0.4)),
	"trueno": lambda: trueno(),
	"estruendo": lambda: juntar((0, explosion(2.2), 1.5), (0, retumbo(3.0, 300), 1.2), (0.15, crujido(1.2, 18, 700), 0.6)),
	"retumbar": lambda: grave(ruido(int(4.0 * SRX), 900), 220) * 2.4 * escalones(curva([(0, 0), (0.8, 0.9), (0.95, 1), (1, 0)], int(4.0 * SRX))) * vaiven(4.0, 0.5, 7),
	"golpe_piedra": lambda: juntar((0, tambor(260, 70, 0.25, 1.2), 1), (0, chip.palos(), 0.9), (0.02, soplo(0.12, 400, 2200, [1, 0.3, 0]), 0.7)),
	"soplido": lambda: juntar((0, soplo(0.7, 300, 2400, [(0, 0), (0.2, 1), (1, 0)], 9000), 1.0), (0.4, crepitar(0.8, 30), 0.6)),
	"carga": lambda: juntar(*[(d, tambor(160, 40, 0.3, 1.0), 0.6 + i * 0.05) for i, d in enumerate([0, 0.32, 0.6, 0.84, 1.04, 1.2, 1.34, 1.46, 1.56, 1.64])]),
	"nota_grave": lambda: juntar((0, barrido(2.2, [73.4, 73.4], [(0, 0), (0.2, 0.8), (0.7, 0.6), (1, 0)], triangulo), 0.9), (0, barrido(2.2, [146.8, 146.8], [(0, 0), (0.3, 0.3), (1, 0)], triangulo), 0.5)),
	"tambor_piel": lambda: juntar((0, tambor(150, 52, 0.5), 1.2), (0.12, tambor(190, 82, 0.3), 0.6)),
	"chillido_lejano": lambda: grave(chillido(0.7, 1900, 1300), 3500) * 0.5,
}


# ------------------------------------------------------------------ ataques (a tiempo con AnimacionAtaque)

def rasgon(seg=0.13, tono=1500):
	"""Garra que corta el aire y la piel."""
	return soplo(seg, tono, tono * 3.2, [(0, 0.2), (0.35, 1), (1, 0)], 19000) + 0.35 * barrido(seg, [tono, tono * 0.35], [0.8, 0])


def choque(fuerza=1.0):
	return juntar((0, tambor(300, 62, 0.3, 1.3), fuerza), (0, soplo(0.14, 350, 2400, [1, 0.4, 0]), fuerza))


def pisoton():
	return tambor(150, 42, 0.36, 1.0)


def dentellada():
	"""Dos filas de dientes que se cierran."""
	return juntar((0, tambor(900, 240, 0.08, 1.2), 1.1), (0.012, chip.palos(), 1.6), (0.02, soplo(0.1, 900, 3800, [1, 0.3, 0]), 0.8))


def crujido(seg, cuantos, tono=900):
	partes = [(0, np.zeros(int(seg * SRX)), 1)]
	for d in np.sort(azar.uniform(0, seg - 0.04, cuantos)):
		n = int(azar.uniform(0.008, 0.03) * SRX)
		partes.append((d, banda(ruido(n, azar.uniform(3000, 9000)), tono * 0.6, tono * 2.6) * np.exp(-np.arange(n) / n * 3) + 0.5 * pulso(fase(azar.uniform(0.7, 1.5) * tono, n)) * np.exp(-np.arange(n) / n * 5), azar.uniform(0.6, 1.3)))
	return juntar(*partes)


def silbar(seg, tono, fuerza=None):
	"""Algo que atraviesa el aire: `tono`, de grave a agudo o al revés."""
	n = int(seg * SRX)
	aire = ruido(n, 15000)
	return banda(aire, min(tono) * 0.8, max(tono) * 1.4) * escalones(curva(fuerza or [(0, 0), (0.7, 1), (1, 0)], n)) + 0.2 * barrido(seg, tono, [0, 0.8, 0], triangulo)


def latigo(tono=700):
	return juntar((0, silbar(0.15, [tono * 0.5, tono * 1.6], [0.1, 1]), 0.8), (0.14, agudo(ruido(int(0.06 * SRX), 20000), 2000) * np.exp(-tiempo(0.06) * 60), 1.6), (0.14, tambor(420, 110, 0.16, 0.8), 0.8))


def llamarada(seg, fuerza=None):
	n = int(seg * SRX)
	return grave(ruido(n, 5500), 1700) * escalones(curva(fuerza or [(0, 0), (0.15, 1), (0.8, 0.8), (1, 0)], n)) * vaiven(seg, 0.6, 14)[:n] + crepitar(seg, 40) * 0.5


def explosion(seg=0.8):
	n = int(seg * SRX)
	return juntar((0, grave(ruido(n, 4200), 1300) * escalones(np.exp(-np.arange(n) / n * 4.5)), 1.5), (0, tambor(240, 36, 0.6, 1.4), 1.4))


def chorro(seg, fuerza=None):
	return soplo(seg, 500, 3000, fuerza or [(0, 0), (0.15, 1), (0.8, 0.8), (1, 0)], 13000) + 0.5 * soplo(seg, 200, 700, [(0, 0), (0.2, 1), (1, 0)], 5000)


def salpicon(seg=0.45):
	return juntar((0, soplo(seg, 350, 2600, [(0, 1), (0.25, 0.6), (1, 0)], 10000), 1.1), (0, tambor(190, 60, 0.2, 0.6), 0.8), (0.05, burbujas(seg, 8, 350, 950), 0.55))


def hojarasca(seg, cada=0.045, tono=2600):
	return juntar(*[(d, soplo(0.07, tono * azar.uniform(0.8, 1.2), 7500, [(0, 0), (0.3, 1), (1, 0)], 20000), azar.uniform(0.6, 1)) for d in np.arange(0, seg - 0.07, cada)])


def estirar(seg, a, b):
	"""Algo que aprieta y cruje: piel, tentáculos."""
	return voz(seg, [a, b], [0.3, 1, 0], [(a * 4, 1), (a * 7, 0.6)], 0.7, 38, 0.15, 0.2)


def chispas(partitura, paso=0.06):
	return notas(lambda f, s: triangulo(fase(f, int(0.28 * SRX)) + 0.25) * escalones(np.exp(-tiempo(0.28)[:int(0.28 * SRX)] * 13)), partitura, paso)


def vida_robada():
	return chispas("A5:1 G5:1 E5:1 C5:1 E5:1 A4:2")


def lamento(seg, tono):
	t = tiempo(seg)
	return (triangulo(fase(curva(tono, len(t)) * (1 + 0.03 * np.sin(2 * np.pi * 7 * t)), len(t))) + 0.4 * banda(ruido(len(t), 12000), 500, 1500)) * escalones(curva([0, 1, 0.8, 0], len(t)))


def yunque():
	t = tiempo(0.3)
	return sum(pulso(fase(f, len(t))) * a for f, a in ((1180, 0.5), (1790, 0.4), (2730, 0.3))) * escalones(np.exp(-t * 17))


def vibrantes():
	"""Hojas que zumban como alas de insecto."""
	x = hojarasca(1.0, 0.03)
	t = np.arange(len(x)) / SRX
	zumbido = pulso(fase(150 + 25 * np.sin(2 * np.pi * 5 * t), len(t)), 0.3) * escalones(curva([0, 0.8, 0.8, 0], len(t)))
	return x * (0.6 + 0.4 * np.sin(2 * np.pi * 32 * t)) + 0.35 * banda(zumbido, 300, 2500)


def mordida(en=0.22):
	return (0.05, silbar(0.17, [500, 900]), 0.4), (en, dentellada(), 1.3)


ATAQUES = {
	"aranazo": lambda: juntar(*[(0.06 + i * 0.065, rasgon(0.13, 1500 + i * 200), 1) for i in range(3)]),
	"garrazo": lambda: juntar(*[(0.08 + i * 0.05, rasgon(0.17, 900 + i * 90), 1) for i in range(4)], (0.1, tambor(260, 80, 0.2, 0.8), 0.8)),
	"corte_volcanico": lambda: juntar((0, rasgon(0.12, 1100), 1), (0.04, llamarada(0.26, [1, 0.5, 0]), 0.8)),
	"sables_de_historia": lambda: juntar((0, silbar(0.26, [500, 1500]), 0.7), (0.25, rasgon(0.2, 1900), 1.1), (0.3, rasgon(0.24, 1400), 1.1), (0.27, tambor(330, 80, 0.25, 0.9), 0.9), (0.6, vida_robada(), 0.5)),
	"guillotina": lambda: juntar((0, crujido(0.36, 15, 500), 0.7), (0, barrido(0.36, [160, 330], [0.2, 0.6]), 0.3), (0.43, silbar(0.11, [2600, 900], [0.3, 1]), 0.9), (0.53, yunque(), 0.5), (0.53, choque(1.3), 1.2), (0.56, salpicon(0.4), 0.8)),
	"mordisco": lambda: juntar(*mordida()),
	"mordisco_pirico": lambda: juntar((0, llamarada(0.85, [(0, 0.2), (0.3, 1), (1, 0)]), 0.7), *mordida()),
	"mordida_certera": lambda: juntar((0.18, chip.palos(), 0.8), (0.33, chip.palos(), 1), (0.45, chispas("A5:1"), 0.4), (0.59, chispas("A5:1"), 0.5), *mordida(0.85), (0.86, crujido(0.2, 6), 0.8), (0.86, pisoton(), 1), (1.15, vida_robada(), 0.5)),
	"rompehuesos": lambda: juntar((0, voz(0.3, [80, 120], [0.3, 1, 0.4], [(430, 1.4), (920, 1)], 0.6, 23, 0.3), 0.7), *[(0.39 + i * 0.28, dentellada(), 1.4) for i in range(3)], *[(0.4 + i * 0.28, crujido(0.14, 5 + i * 2, 700), 1.1) for i in range(3)],
		(1.1, chip.palos(), 2.2), (1.1, choque(1.3), 1.2), (1.11, crujido(0.35, 18, 1100), 1.6), (1.55, vida_robada(), 0.5)),
	"coletazo": lambda: juntar((0.12, latigo(), 1)),
	"coletazo_marino": lambda: juntar((0.12, latigo(500), 1), (0.34, salpicon(0.6), 1.1)),
	"cuello_hoja": lambda: juntar((0, estirar(0.2, 90, 130), 0.5), (0.24, rasgon(0.2, 1500), 1), (0.32, rasgon(0.22, 1900), 1), (0.4, hojarasca(0.4), 0.8)),
	"trompada": lambda: juntar((0, silbar(0.2, [300, 700]), 0.7), (0.2, choque(1.2), 1.2), (0.2, voz(0.22, [420, 560, 380], [1, 0.7, 0], [(1000, 1.2), (1900, 0.8)], 0.2, 46, 0.2), 0.5)),
	"embestida": lambda: juntar((0.06, pisoton(), 0.5), (0.15, pisoton(), 0.6), (0.22, pisoton(), 0.7), (0.3, choque(1.2), 1.2)),
	"embestida_de_calor": lambda: juntar((0, llamarada(0.72, [0.1, 0.9, 1]), 0.8), (0.52, pisoton(), 0.6), (0.64, explosion(0.6), 1)),
	"carga_pesada": lambda: juntar(*[(0.1 + i * 0.2, pisoton(), 0.9) for i in range(2)], *[(0.02 + i * 0.2, soplo(0.12, 300, 1500, [0, 1, 0], 6000), 0.7) for i in range(3)], *[(0.5 + i * 0.065, pisoton(), 0.8) for i in range(4)],
		(0.72, rasgon(0.14, 900), 0.9), (0.73, explosion(0.8), 1.2), (0.73, choque(1.4), 1.2), (0.76, voz(0.35, [420, 640, 480], [1, 0.8, 0], [(1000, 1.2), (1900, 0.8)], 0.2, 46, 0.2), 0.5), (1.1, pisoton(), 1.2)),
	"tintazo": lambda: juntar((0, burbujas(0.2, 5, 150, 380), 0.9), (0.2, chorro(0.75), 1.2), (0.2, voz(0.5, [150, 90], [1, 0.7, 0], [(380, 1.2), (800, 0.5)], 0.5, 44, 0.3), 0.6), (0.42, salpicon(0.6), 1.3), (0.9, burbujas(0.5, 7, 120, 320), 0.8)),
	"plancha_terrestre": lambda: juntar((0, silbar(0.28, [250, 700]), 0.6), (0.28, silbar(0.1, [900, 300], [0.4, 1]), 0.7), (0.37, explosion(0.7), 1.2), (0.42, crujido(0.35, 14, 400), 0.8)),
	"forcejeo": lambda: juntar(*[(0.05 + i * 0.14, tambor(240, 110, 0.13, 0.9), 0.7) for i in range(3)], (0.42, choque(), 1)),
	"abrazo_de_oso": lambda: juntar((0.2, silbar(0.2, [300, 600]), 0.6), (0.38, tambor(200, 70, 0.25, 0.7), 1), *[(0.42 + i * 0.13, estirar(0.14, 75 + i * 12, 60), 0.9) for i in range(3)], (0.5, crujido(0.35, 7, 600), 0.6)),
	"atadura": lambda: juntar(*[(i * 0.13, silbar(0.13, [400 + i * 120, 900 + i * 120]), 0.7) for i in range(3)], *[(0.39 + i * 0.2, estirar(0.18, 130, 190), 0.9) for i in range(2)]),
	"octocontrol": lambda: juntar(*[(i * 0.045, voz(0.16, [150 + i * 22, 300 + i * 34], [0, 1, 0], [(500, 1.2), (900, 0.6)], 0.4, 50, 0.2, 0.5), 0.8) for i in range(8)], (0.4, burbujas(0.5, 8, 250, 600), 0.5)),
	"meneo": lambda: juntar(*[(i * 0.1, barrido(0.1, [330, 520] if i % 2 == 0 else [520, 330], [0.2, 1, 0.2], triangulo), 0.8) for i in range(4)], *[(i * 0.1, chip.sonajero(), 0.9) for i in range(4)]),
	"salto_agil": lambda: juntar(*[(i * 0.24, barrido(0.16, [260 + i * 70, 760 + i * 90], [0.8, 0.6, 0], triangulo), 0.9) for i in range(2)], *[(0.24 + i * 0.24, tambor(230, 100, 0.12, 0.6), 0.6) for i in range(2)]),
	"chapoteo": lambda: juntar((0.17, salpicon(), 1), (0.55, salpicon(), 1.1)),
	"grito_dragon": lambda: juntar(*[(i * 0.13, grave(ruido(int(0.2 * SRX), 1500), 500) * escalones(curva([0.2, 1, 0], int(0.2 * SRX))), 0.7) for i in range(4)], (0.85, llamarada(0.55), 0.9)),
	"rugido_del_oso": lambda: juntar(*[(i * 0.13, pisoton(), 0.6) for i in range(5)], (0, crujido(0.9, 14, 260), 0.7)),
	"bola_de_fuego": lambda: juntar((0, llamarada(0.5, [0.1, 0.6, 0.9]), 0.7), (0.22, silbar(0.28, [350, 900]), 0.7), (0.5, explosion(0.7), 1.2)),
	"lanzallamas": lambda: juntar((0, llamarada(1.15), 1), (0.05, silbar(0.9, [500, 800], [0, 1, 0.8, 0]), 0.4)),
	"explosion_de_almas": lambda: juntar(*[(i * 0.13, lamento(0.75 - i * 0.07, [380 + i * 90, 640 + i * 120, 300 + i * 50]), 0.4) for i in range(4)], (0.85, explosion(1.1), 1.5), (0.9, lamento(0.7, [900, 260]), 0.5)),
	"fragua_viva": lambda: juntar((0, yunque(), 0.8), (0.17, yunque(), 0.9), (0.34, yunque(), 1), (0, llamarada(1.1, [0.2, 0.6, 1, 0.9]), 0.8), (1.02, explosion(1.0), 1.5), (1.05, burbujas(0.5, 8, 60, 150), 0.8)),
	"geiser": lambda: juntar((0, crujido(0.22, 6, 260), 0.8), (0, burbujas(0.24, 6, 120, 320), 0.9), (0.2, chorro(0.75), 1.2), (0.2, tambor(160, 60, 0.3, 0.7), 0.9)),
	"agua_control": lambda: juntar((0, burbujas(0.8, 18, 300, 1000), 0.8), (0, lamento(0.8, [320, 560, 420, 760]), 0.35), (0.9, salpicon(0.5), 1.2)),
	"pulsochorro": lambda: juntar(*[(i * 0.27, chorro(0.24, [(0, 0.3), (0.2, 1), (1, 0)]), 1) for i in range(3)], *[(0.2 + i * 0.27, tambor(230, 70, 0.2, 0.9), 1) for i in range(3)]),
	"tsunami": lambda: juntar((0, grave(ruido(int(0.75 * SRX), 3500), 900) * escalones(curva([0.1, 0.5, 1], int(0.75 * SRX))), 1.1), (0.58, salpicon(1.0), 1.6), (0.6, pisoton(), 1.2)),
	"hojas_vibrantes": lambda: vibrantes(),
	"golpe_otonal": lambda: juntar((0, silbar(0.8, [300, 700, 500, 900], [0, 0.8, 1, 0.4]), 0.7), (0, hojarasca(0.8, 0.06, 1700), 0.7), (0.84, choque(1.1), 1.1), (0.88, hojarasca(0.35, 0.04, 1700), 0.7)),
	"llamado_aurora": lambda: juntar(*[(i * 0.1, lamento(1.1, [f, f * 1.01]), 0.22) for i, f in enumerate((262, 392, 523, 659))], (0.45, chispas("C6:1 E6:1 G5:1 A5:1 D6:1 C6:1 E6:1 A6:3", 0.065), 0.8)),
	"fotosintesis": lambda: juntar((0, notas(chip.flauta, "C5:2 E5:2 G5:2 A5:2 C6:5", 0.1), 0.8), (0.3, chispas("G5:1 C6:1 E6:1 G6:1 C6:1 E6:1 G6:2", 0.09), 0.4)),
	"placas_vitales": lambda: juntar(*[(i * 0.07, silbar(0.2, [600, 1100]), 0.5) for i in range(7)], *[(0.26 + i * 0.07, chip.palos(), 1.2) for i in range(7)], *[(0.26 + i * 0.07, tambor(420, 160, 0.1, 0.8), 0.6) for i in range(7)], (0.85, vida_robada(), 0.6)),
	"fallo": lambda: silbar(0.26, [900, 350]),
}


# ------------------------------------------------------------------ Dino-dots 2 (Hito 4): ayudas de los ataques nuevos

def retumbo(seg, corte=260):
	"""Lo que se siente cuando tiembla el suelo."""
	n = int(seg * SRX)
	return grave(ruido(n, 900), corte) * 2.2 * escalones(curva([(0, 0), (0.15, 1), (0.7, 0.8), (1, 0)], n))


def descarga(seg=0.3):
	"""Golpe eléctrico: zumbido que se corta y chisporrotea."""
	n = int(seg * SRX)
	t = np.arange(n) / SRX
	zumbido = pulso(fase(110 + 60 * (np.sin(2 * np.pi * 37 * t) > 0), n), 0.3) * escalones(curva([1, 0.7, 0], n))
	return juntar((0, banda(zumbido, 200, 4000), 0.8), (0, chispazo_electrico(seg, 90), 1.2), (0, agudo(ruido(int(0.04 * SRX), 20000), 2500) * np.exp(-tiempo(0.04) * 50), 1.4))


def trueno():
	n = int(1.1 * SRX)
	estallido = agudo(ruido(int(0.08 * SRX), 22000), 1500) * np.exp(-tiempo(0.08) * 30)
	rueda = grave(ruido(n, 1500), 500) * escalones(curva([(0, 1), (0.1, 0.6), (0.3, 0.9), (1, 0)], n)) * vaiven(1.1, 0.4, 12)[:n]
	return juntar((0, estallido, 1.6), (0, rueda, 1.8), (0, chispazo_electrico(0.3, 120), 0.8))


def clang(fuerza=1.0):
	"""Hierro contra hierro."""
	return juntar((0, yunque(), 1.1 * fuerza), (0, choque(fuerza), 0.9), (0.02, yunque(), 0.4 * fuerza))


def aleteos(veces, cada=0.16):
	return juntar(*[(i * cada, soplo(cada * 0.9, 200, 1200, [(0, 0), (0.4, 1), (1, 0)], 6000), 1) for i in range(veces)])


def remolino_de_aire(seg):
	n = int(seg * SRX)
	t = np.arange(n) / SRX
	return banda(ruido(n, 12000), 400, 2400) * escalones(curva([0, 1, 1, 0], n)) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t))


def subida():
	"""Una estadística sube."""
	return juntar((0, barrido(0.35, [300, 900], [0.3, 1, 0.3], triangulo), 0.6), (0.05, chispas("C5:1 E5:1 G5:1 C6:2", 0.06), 0.5))


def bajada():
	"""Una estadística del rival baja."""
	return juntar((0, barrido(0.45, [700, 180], [0.8, 1, 0], triangulo), 0.6), (0, chispas("G5:1 E5:1 C5:1 G4:2", 0.07), 0.4))


def curacion():
	return juntar((0, notas(chip.flauta, "E5:1 G5:1 C6:1 E6:3", 0.09), 0.8), (0.1, chispas("C6:1 E6:1 G6:1 C7:2", 0.08), 0.4))


def escarcha(seg):
	"""Aire helado con cristales que tintinean."""
	return juntar((0, soplo(seg, 1500, 7000, [(0, 0), (0.15, 1), (0.8, 0.8), (1, 0)], 16000), 0.7), (0, tintineo(seg, int(seg * 12)), 0.6))


def hielo_roto(seg=0.35):
	return juntar((0, crujido(seg, 12, 2400), 1.2), (0, tintineo(seg, 6, 3600), 0.7))


def lodo(seg=0.6):
	return juntar((0, soplo(seg, 120, 700, [(0, 1), (0.3, 0.6), (1, 0)], 4000), 1.4), (0, burbujas(seg, 8, 70, 200), 0.9))


def munch():
	return juntar((0, chasquidos(0.08, [40, 20], 1200), 0.8), (0, soplo(0.08, 600, 2500, [0, 1, 0]), 0.5))


ATAQUES_DD2 = {
	# Normal
	"rugido_titanico": lambda: juntar((0, retumbo(1.0), 1.2), *[(i * 0.3, pisoton(), 0.8) for i in range(3)], (0.95, bajada(), 0.7)),
	"enredo": lambda: juntar(*[(i * 0.05, estirar(0.18, 120 + i * 15, 180), 0.6) for i in range(4)], *[(0.35 + i * 0.18, estirar(0.16, 90, 60), 1) for i in range(3)], (0.3, burbujas(0.5, 6, 200, 500), 0.4)),
	"ecorracido": lambda: juntar(*[(0.12 + i * 0.12, tambor(220, 90, 0.1, 0.7), 0.7) for i in range(3)], (0.4, subida(), 1)),
	"aullido_boreal": lambda: juntar((0, escarcha(0.9), 0.8), (0.95, bajada(), 0.7)),
	"bramido_ancestral": lambda: juntar((0, retumbo(0.9), 1), (0, hojarasca(0.9, 0.05, 1900), 0.5), (0.95, bajada(), 0.7)),
	# Fuego
	"quemador_de_almas": lambda: juntar(*[(i * 0.06, lamento(0.4, [500 + i * 60, 900 + i * 80, 400]), 0.3) for i in range(6)], (0.66, llamarada(0.3), 0.9), (0.88, explosion(1.0), 1.4), (0.95, lamento(0.6, [900, 260]), 0.4)),
	"sables_relampago": lambda: juntar((0, chispazo_electrico(0.25, 60), 0.6), (0.2, rasgon(0.2, 1100), 1.1), (0.22, rasgon(0.2, 1400), 1), (0.25, descarga(0.3), 1.1), (0.6, vida_robada(), 0.5)),
	"embite_solar": lambda: juntar((0, barrido(0.5, [200, 1200], [0.2, 0.8, 1], triangulo), 0.5), (0, chispas("C5:1 G5:1 C6:1 E6:1 G6:1 C7:2", 0.07), 0.4), (0.6, llamarada(0.3, [0.2, 1]), 0.8), (0.75, explosion(1.0), 1.5), (0.78, llamarada(0.5, [1, 0]), 0.7)),
	"mandibula_volcanica": lambda: juntar((0, llamarada(0.7, [(0, 0.2), (0.3, 1), (1, 0)]), 0.7), *mordida(), (0.5, crepitar(0.4, 40), 0.6)),
	"giro_de_lava": lambda: juntar(*mordida(), (0.5, burbujas(0.65, 14, 60, 160), 1), (0.5, remolino_de_aire(0.65), 0.5), (0.5, llamarada(0.65, [0.4, 1, 0.6]), 0.5), (1.13, explosion(0.8), 1.3)),
	# Agua
	"zambullida": lambda: juntar((0, silbar(0.26, [300, 800]), 0.6), (0.26, silbar(0.1, [900, 300], [0.4, 1]), 0.7), (0.36, salpicon(0.9), 1.5), (0.36, pisoton(), 1.1), (0.4, burbujas(0.5, 8, 200, 600), 0.6)),
	"giro_torpedo": lambda: juntar((0.06, chorro(0.18, [0.3, 1, 0.2]), 1), (0.06, remolino_de_aire(0.16), 0.5), (0.2, choque(), 1), (0.2, salpicon(0.4), 1)),
	"pesca_submarina": lambda: juntar((0, burbujas(0.4, 10, 120, 300), 0.9), (0.2, grave(ruido(int(0.3 * SRX), 2000), 400) * escalones(curva([0, 1, 0], int(0.3 * SRX))), 0.8), (0.45, chorro(0.3, [1, 0.5, 0]), 1.1), (0.45, salpicon(0.5), 1.3), (0.45, dentellada(), 1)),
	"prensa_marina": lambda: juntar((0.05, silbar(0.2, [400, 800]), 0.5), (0.27, dentellada(), 1.6), (0.27, choque(1.3), 1.2), (0.28, salpicon(0.5), 1), (0.3, crujido(0.25, 8, 700), 0.8)),
	"criocontrol": lambda: juntar((0, burbujas(0.7, 12, 300, 900), 0.6), (0, escarcha(0.7), 0.7), (0.7, hielo_roto(0.4), 1.3), (0.7, tambor(200, 70, 0.3, 0.8), 0.8)),
	# Planta
	"escudo_hoja": lambda: juntar((0, hojarasca(0.3, 0.03, 2200), 0.8), (0.29, tambor(300, 140, 0.15, 0.8), 0.8), (0.35, yunque(), 0.2), (0.6, subida(), 1)),
	"puas_vitales": lambda: juntar(*[(i * 0.06, silbar(0.2, [600, 1300]), 0.4) for i in range(6)], *[(0.24 + i * 0.06, chip.palos(), 1.1) for i in range(6)], (0.85, vida_robada(), 0.6)),
	"parallamado": lambda: juntar((0, notas(chip.cuerno, "D4:3 A4:3 D5:6", 0.07), 1), (0.75, chispazo_electrico(0.5, 70), 0.8), (0.75, descarga(0.3), 0.5)),
	"cola_latigo": lambda: juntar((0, latigo(800), 1)),
	"latigo_de_lianas": lambda: juntar((0, estirar(0.15, 140, 200), 0.4), (0.14, silbar(0.18, [400, 1200]), 0.7), (0.3, latigo(700), 1.1), (0.45, hojarasca(0.3), 0.6)),
	"ramoneo": lambda: juntar((0, estirar(0.25, 100, 150), 0.4), (0.25, hojarasca(0.5, 0.06, 2000), 0.6), *[(0.35 + i * 0.12, munch(), 1) for i in range(4)], (0.95, curacion(), 1)),
	"savia_letal": lambda: juntar((0, chorro(0.66, [(0, 0), (0.1, 1), (1, 0.6)]), 0.9), (0, burbujas(0.66, 14, 150, 400), 0.7), (0.66, salpicon(0.5), 1.2), (0.66, siseo(0.5, 3500), 0.7)),
	# Tierra
	"cornada_subterranea": lambda: juntar((0, crujido(0.25, 10, 500), 0.8), (0.2, retumbo(0.35), 1), (0.5, explosion(0.7), 1.2), (0.5, choque(1.2), 1.1), (0.52, crujido(0.3, 10, 400), 0.8)),
	"sismo": lambda: juntar((0, retumbo(1.1), 1.5), (0, crujido(1.0, 24, 350), 0.8), *[(i * 0.3, pisoton(), 1.1) for i in range(3)]),
	"grito_de_la_montana": lambda: juntar((0, retumbo(0.9), 1), *[(1.22 + i * 0.07, pisoton(), 0.6) for i in range(6)], (1.22, crujido(0.5, 12, 500), 0.8), (1.6, bajada(), 0.7)),
	"patadon_terrestre": lambda: juntar((0, silbar(0.2, [300, 700]), 0.5), (0.24, choque(1.3), 1.2), (0.24, pisoton(), 1), (0.26, crujido(0.3, 10, 400), 0.7)),
	"marea_de_lodo": lambda: juntar((0, retumbo(0.5), 0.8), (0, lodo(0.5), 1), (0.5, lodo(0.6), 1.4), (0.5, salpicon(0.5), 0.6)),
	# Se abre la lava bajo el rival, suben las fauces de fuego, muerden (0.7 s) y vuelve a salir el dino (1.35 s).
	"emboscada_de_magma": lambda: juntar((0, retumbo(0.9), 1), (0, burbujas(0.6, 12, 55, 150), 1), (0.3, chorro(0.3), 0.7),
		(0.3, llamarada(0.4, [0, 1, 0.6]), 0.8), (0.55, silbar(0.15, [400, 900]), 0.4), (0.7, dentellada(), 1.6), (0.7, explosion(0.8), 1.2),
		(1.1, burbujas(0.4, 6, 50, 120), 0.8), (1.35, soplo(0.5, 120, 700, [(0, 0), (0.3, 1), (1, 0)], 4000), 1), (1.35, burbujas(0.5, 8, 60, 160), 0.9)),
	"escamas_de_obsidiana": lambda: juntar((0, crujido(0.42, 14, 700), 0.9), *[(i * 0.14, yunque(), 0.35) for i in range(3)], (0.42, crepitar(0.3, 30), 0.4), (0.5, subida(), 1)),
	"pisoton_colosal": lambda: juntar((0, silbar(0.25, [200, 500]), 0.5), (0.33, pisoton(), 1.6), (0.33, explosion(0.7), 1.1), (0.35, crujido(0.4, 14, 400), 0.9)),
	"bloque_de_piramide": lambda: juntar((0, crujido(0.3, 14, 350), 0.9), (0, estirar(0.3, 70, 50), 0.4), (0.4, silbar(0.3, [300, 700, 400]), 0.6), (0.7, explosion(0.7), 1.3), (0.72, crujido(0.4, 14, 500), 1)),
	# Hielo
	"marfil_helado": lambda: juntar((0, escarcha(0.3), 0.5), (0.16, pisoton(), 0.6), (0.3, choque(1.2), 1.1), (0.3, hielo_roto(0.4), 1.1)),
	"aurora_boreal": lambda: juntar(*[(i * 0.08, lamento(0.9, [f, f * 1.01]), 0.2) for i, f in enumerate((330, 494, 659))], *[(0.55 + i * 0.06, tintineo(0.2, 2, 3800), 0.7) for i in range(8)], (0.85, hielo_roto(0.4), 1.2)),
	"serenata": lambda: juntar((0, notas(chip.cuerno, "G4:2 C5:2 E5:2 D5:2 C5:4", 0.07), 1), (0.75, curacion(), 0.9)),
	"cresta_helada": lambda: juntar((0, silbar(0.12, [400, 900]), 0.5), (0.12, rasgon(0.2, 1800), 1), (0.12, hielo_roto(0.3), 0.9)),
	"aliento_gelido": lambda: juntar((0, escarcha(0.72), 1.1), (0.3, hielo_roto(0.3), 0.5)),
	"avalancha": lambda: juntar((0, retumbo(0.9), 1.2), *[(0.25 + i * 0.05, tintineo(0.15, 2, 3000), 0.8) for i in range(6)], (0.5, hielo_roto(0.4), 1.2), (0.55, explosion(0.7), 1)),
	"colmillo_de_escarcha": lambda: juntar((0, escarcha(0.3), 0.4), *mordida(), (0.26, hielo_roto(0.3), 1)),
	"ventisca": lambda: juntar((0, escarcha(1.3), 1.2), (0, remolino_de_aire(1.3), 0.8)),
	"garra_helada": lambda: juntar(*[(0.1 + i * 0.06, rasgon(0.15, 1500 + i * 200), 1) for i in range(3)], (0.4, hielo_roto(0.4), 1.2)),
	# Eléctrico
	"choque_estatico": lambda: juntar((0, chispazo_electrico(0.35, 60), 0.8), (0.35, silbar(0.12, [500, 1100]), 0.5), (0.47, descarga(0.3), 1.2), (0.47, choque(0.8), 0.8)),
	"desgarro_electrico": lambda: juntar((0.03, rasgon(0.14, 1700), 1), (0.05, descarga(0.18), 0.9)),
	"octopunzada": lambda: juntar(*[(i * 0.08, silbar(0.12, [600, 1400]), 0.5) for i in range(4)], *[(0.12 + i * 0.08, chispazo_electrico(0.08, 120), 0.7) for i in range(4)], (0.42, descarga(0.4), 1.3)),
	"carga_aleta": lambda: juntar((0, chispazo_electrico(0.4, 50), 0.8), (0, barrido(0.4, [100, 300], [0.2, 0.6], pulso), 0.25), (0.54, descarga(0.35), 1.3), (0.54, choque(), 0.9)),
	"chispazo": lambda: juntar((0, silbar(0.18, [900, 2400]), 0.5), (0, chispazo_electrico(0.18, 140), 0.6), (0.18, descarga(0.25), 1)),
	"rayo_de_tormenta": lambda: juntar((0, chispazo_electrico(0.3, 40), 0.6), (0.3, trueno(), 1.2), (0.62, trueno(), 1.3)),
	"abrazo_voltaico": lambda: juntar(*[(i * 0.1, estirar(0.14, 130, 190), 0.7) for i in range(3)], (0.32, descarga(0.45), 1.3), (0.4, chispazo_electrico(0.4, 90), 0.8)),
	# Volador
	"ventarron": lambda: juntar((0, aleteos(3), 0.8), *[(0.5 + i * 0.12, soplo(0.25, 300, 2500, [(0, 0), (0.3, 1), (1, 0)], 9000), 1) for i in range(3)]),
	"aleteo": lambda: juntar((0, aleteos(2), 1), (0.5, soplo(0.3, 300, 2500, [(0, 0), (0.3, 1), (1, 0)], 9000), 1), (0.55, tambor(260, 90, 0.15, 0.6), 0.6)),
	"vuelo_bajo": lambda: juntar((0.04, silbar(0.14, [500, 1600]), 0.8), (0.06, salpicon(0.2), 0.4), (0.16, choque(), 1)),
	"vuelo_veloz": lambda: juntar((0, aleteos(1, 0.15), 0.8), (0.05, silbar(0.25, [400, 1800]), 0.7), (0.3, silbar(0.15, [1800, 600]), 0.5), (0.45, subida(), 1)),
	"picotazo": lambda: juntar((0.08, chip.palos(), 1.5), (0.08, tambor(700, 200, 0.08, 1), 0.9)),
	"emboscada_voladora": lambda: juntar((0, aleteos(1, 0.2), 0.8), (0.18, silbar(0.16, [2000, 500], [0.3, 1]), 0.9), (0.32, choque(1.2), 1.2), (0.33, crujido(0.2, 6, 600), 0.6)),
	"hacha_pico": lambda: juntar((0, silbar(0.16, [300, 700]), 0.4), (0.16, silbar(0.08, [1500, 500], [0.4, 1]), 0.7), (0.24, rasgon(0.2, 800), 1.2), (0.24, chip.palos(), 1.4), (0.24, choque(1.1), 1)),
	"ciclon": lambda: juntar((0, remolino_de_aire(0.66), 1.2), (0.3, burbujas(0.36, 10, 250, 700), 0.7), (0.3, salpicon(0.4), 0.5)),
	"perforadora": lambda: juntar((0, silbar(0.2, [400, 1000]), 0.6), (0.2, barrido(0.12, [600, 200], [0.6, 1], pulso), 0.4), (0.2, remolino_de_aire(0.12), 0.8), (0.32, choque(1.2), 1.1), (0.33, crujido(0.25, 8, 500), 0.8)),
	"planeo": lambda: juntar((0, soplo(0.35, 300, 1500, [(0, 0), (0.4, 1), (1, 0.6)], 7000), 0.9), (0.35, choque(), 1)),
	# Lucha
	"cornada": lambda: juntar((0.1, silbar(0.12, [500, 1200]), 0.5), (0.22, choque(1.1), 1.1), (0.23, crujido(0.2, 6, 600), 0.7)),
	"impulso_cerox": lambda: juntar(*[(i * 0.18 + 0.1, pisoton(), 0.6) for i in range(2)], *[(i * 0.18, soplo(0.12, 300, 1500, [0, 1, 0], 6000), 0.6) for i in range(2)], (0.36, silbar(0.14, [400, 1000]), 0.5), (0.5, choque(1.4), 1.3), (0.52, hojarasca(0.3), 0.6)),
	"azote_osuno": lambda: juntar((0, silbar(0.1, [500, 1200]), 0.6), (0.1, tambor(240, 80, 0.15, 1.1), 1), (0.1, rasgon(0.12, 1100), 0.8)),
	"patada_aviar": lambda: juntar((0, silbar(0.2, [400, 1000]), 0.5), (0.22, choque(1.2), 1.2), (0.22, chip.palos(), 1.2)),
	"llave_polar": lambda: juntar((0, silbar(0.18, [300, 700]), 0.4), (0.18, estirar(0.14, 90, 130), 0.8), (0.32, silbar(0.14, [500, 900]), 0.5), (0.54, pisoton(), 1.3), (0.54, hielo_roto(0.35), 0.9), (0.54, soplo(0.3, 2000, 8000, [1, 0], 16000), 0.6)),
	"cabezazo": lambda: juntar((0, soplo(0.18, 300, 1500, [0, 1, 0], 6000), 0.4), (0.3, tambor(260, 70, 0.3, 1.3), 1.3), (0.3, chip.palos(), 1.6), (0.32, crujido(0.2, 6, 600), 0.6)),
	"ataque_en_manada": lambda: juntar((0, voz(0.12, [180, 260, 160], [0, 1, 0], [(500, 1.2), (1100, 0.7)], 0.6, 40, 0.2), 0.5), (0.03, rasgon(0.13, 1500), 1)),
	"puno_colosal": lambda: juntar((0, silbar(0.14, [300, 800]), 0.6), (0.14, tambor(300, 50, 0.4, 1.5), 1.4), (0.14, choque(1.3), 1.1)),
	"golpes_de_pecho": lambda: juntar(*[(i * 0.11, tambor(200, 90, 0.12, 1.2), 1) for i in range(6)], (0.7, subida(), 1)),
	"gran_aplastamiento": lambda: juntar((0, silbar(0.3, [250, 700]), 0.6), (0.3, silbar(0.1, [900, 300], [0.4, 1]), 0.7), (0.4, explosion(0.8), 1.4), (0.4, tambor(300, 40, 0.5, 1.6), 1.4), (0.42, crujido(0.4, 14, 400), 0.9)),
	# Hierro
	"cola_ferroza": lambda: juntar((0.12, latigo(500), 0.9), (0.38, clang(), 1)),
	"contraplaca": lambda: juntar((0, yunque(), 0.4), (0.14, yunque(), 0.4), (0.28, silbar(0.18, [500, 1100]), 0.5), (0.46, clang(1.3), 1.2)),
	"hachazo": lambda: juntar((0, silbar(0.12, [400, 1000]), 0.5), (0.12, rasgon(0.22, 900), 1.2), (0.12, yunque(), 0.8)),
	"garras_de_oro": lambda: juntar(*[(0.1 + i * 0.06, rasgon(0.13, 1600 + i * 200), 1) for i in range(3)], (0.12, chispas("E6:1 G6:1 C7:1", 0.05), 0.5), (0.55, vida_robada(), 0.5)),
	"cupula_de_hierro": lambda: juntar((0, soplo(0.18, 300, 1500, [0, 1, 0], 6000), 0.4), (0.3, clang(1.4), 1.3), (0.3, tambor(240, 60, 0.3, 1.2), 1)),
	"blindaje": lambda: juntar(*[(i * 0.14, yunque(), 0.6) for i in range(3)], (0.45, subida(), 1)),
	"maza_de_hierro": lambda: juntar((0, silbar(0.3, [300, 700, 400]), 0.6), (0.38, clang(1.3), 1.3), (0.38, pisoton(), 1.2)),
	"constrictor_de_acero": lambda: juntar(*[(i * 0.13, estirar(0.14, 120, 170), 0.6) for i in range(3)], *[(i * 0.13 + 0.1, yunque(), 0.3) for i in range(3)], *[(0.39 + i * 0.22, crujido(0.2, 7, 900), 1) for i in range(2)], *[(0.39 + i * 0.22, yunque(), 0.6) for i in range(2)]),
	# Dragón
	"tornado_dragon": lambda: juntar((0, remolino_de_aire(0.75), 1.1), (0, llamarada(0.75, [0.3, 0.8, 1, 0]), 0.6), (0.4, choque(), 0.9)),
	"furia_abisal": lambda: juntar((0, voz(0.3, [90, 70], [0.4, 1, 0], [(300, 1.3)], 0.7, 20, 0.3), 0.8), (0.25, llamarada(0.6), 1), (0.84, explosion(0.8), 1.3), (0.84, lamento(0.5, [600, 200]), 0.4)),
	"grito_terrible": lambda: juntar((0, retumbo(0.9), 0.9), (0, lamento(0.9, [300, 420, 200]), 0.3), (0.95, bajada(), 0.7)),
	"ira_del_rey": lambda: juntar((0, retumbo(0.5), 1.2), (0, llamarada(0.5, [0.2, 0.8, 1]), 0.7), (0.5, rasgon(0.22, 900), 1.3), (0.6, rasgon(0.22, 1200), 1.3), (0.7, explosion(1.1), 1.6), (0.7, yunque(), 0.4)),
}
ATAQUES.update(ATAQUES_DD2)

# Rutas legendarias (2026-12-19), a tiempo con sus animaciones; y los 4 ataques del 2026-12-14 que no tenían sonido.
ATAQUES_RUTAS = {
	"mordida_toxica": lambda: juntar((0, siseo(0.3, 4500), 0.5), *mordida(0.22), (0.49, burbujas(0.4, 8, 300, 800), 0.8), (0.49, salpicon(0.3), 0.5)),
	"fauces_de_dragon": lambda: juntar((0, llamarada(0.5, [0.2, 1, 0.6]), 0.6), (0, voz(0.5, [60, 80], [0, 0.8, 0], [(220, 1.3), (500, 0.7)], 0.6, 18, 0.4), 0.6),
		(0.55, silbar(0.17, [500, 900]), 0.4), (0.72, dentellada(), 1.4), (0.99, explosion(0.6), 1.2), (1.0, burbujas(0.4, 8, 200, 600), 0.7), (1.0, siseo(0.4, 3500), 0.5)),
	"descarga_de_plumas": lambda: juntar((0, chispazo_electrico(0.4, 50), 0.8), *[(0.4 + i * 0.04, silbar(0.22, [800, 1600]), 0.3) for i in range(6)], (0.89, descarga(0.35), 1.3), (0.89, choque(0.7), 0.7)),
	"guadanas_de_dragon": lambda: juntar((0, silbar(0.2, [400, 1200]), 0.6), (0.18, silbar(0.15, [2200, 700], [0.3, 1]), 0.6), (0.2, rasgon(0.22, 800), 1.3), (0.3, rasgon(0.22, 1100), 1.3),
		(0.4, explosion(0.8), 1.3), (0.4, llamarada(0.4, [1, 0.5, 0]), 0.5)),
	"garras_de_tormenta": lambda: juntar((0, chispazo_electrico(0.3, 70), 0.6), *[(0.42 + i * 0.06, rasgon(0.13, 1600 + i * 200), 1) for i in range(3)], (0.42, descarga(0.25), 0.5), (0.8, trueno(), 0.9), (0.88, descarga(0.3), 0.9)),
	"embite_porcino": lambda: juntar((0, pisoton(), 0.4), (0, crujido(0.15, 5, 500), 0.5), (0.12, voz(0.16, [150, 180, 130], [0, 1, 0], [(500, 1.3), (1100, 0.7)], 0.7, 40, 0.3), 0.6),
		(0.14, llamarada(0.3, [0.3, 1, 0.4]), 0.7), (0.14, soplo(0.2, 300, 1500, [0, 1, 0], 6000), 0.6), *[(0.42 + i * 0.045, pisoton(), 0.6) for i in range(3)], (0.4, llamarada(0.3, [0.2, 1, 0.8]), 0.6),
		(0.55, explosion(0.6), 1.1), (0.55, choque(1.1), 1.0)),
	"escarbar": lambda: juntar(*[(0.08 + i * 0.2, crujido(0.15, 6, 500), 0.9) for i in range(3)], *[(0.08 + i * 0.2, soplo(0.12, 300, 1500, [0, 1, 0], 5000), 0.5) for i in range(3)],
		(0.55, voz(0.2, [140, 170, 120], [0, 1, 0], [(500, 1.3), (1100, 0.7)], 0.6, 40, 0.3), 0.5), *[(0.85 + i * 0.1, munch(), 1) for i in range(3)], (1.05, curacion(), 1)),
	"mordida_del_infierno": lambda: juntar((0, llamarada(0.4, [0.3, 1, 0.5]), 0.4), (0.12, choque(1.2), 1.1), (0.12, voz(0.2, [110, 140, 100], [0, 1, 0], [(380, 1.4), (850, 0.8)], 0.7, 30, 0.3), 0.6),
		(0.24, silbar(0.1, [500, 900]), 0.4), (0.32, dentellada(), 1.4), (0.32, crujido(0.14, 6, 700), 1.0), (0.48, chip.palos(), 2.2), (0.48, choque(1.3), 1.1), (0.49, crujido(0.35, 18, 1100), 1.6),
		(0.9, vida_robada(), 0.5)),
	"emboscada": lambda: juntar((0, voz(0.15, [220, 280], [0.3, 1, 0], [(700, 1.2), (1500, 0.8)], 0.8, 45, 0.4), 0.5), (0.1, silbar(0.22, [300, 900]), 0.7), (0.32, silbar(0.12, [1800, 400], [0.3, 1]), 0.9),
		(0.44, choque(1.4), 1.3), (0.44, retumbo(0.4), 1.0), (0.46, rasgon(0.15, 1100), 1), (0.51, rasgon(0.15, 1400), 1)),
	"llave_de_garras": lambda: juntar((0, silbar(0.15, [400, 900]), 0.6), (0.12, tambor(200, 80, 0.2, 0.8), 0.9), (0.14, estirar(0.13, 90, 140), 0.6), (0.35, choque(1.3), 1.2), (0.35, retumbo(0.3), 0.9),
		(0.36, crujido(0.2, 6, 500), 0.6)),
	"dentellada_draconica": lambda: juntar((0, retumbo(0.45), 0.8), (0, llamarada(0.45, [0.2, 1, 0.7]), 0.6), (0.5, silbar(0.17, [500, 900]), 0.4), (0.69, dentellada(), 1.4), (0.94, silbar(0.1, [600, 1400]), 0.5),
		(1.04, dentellada(), 1.0), (1.04, explosion(0.9), 1.4), (1.04, voz(0.5, [(0, 140), (0.2, 230), (1, 90)], [0, 1, 0.6, 0], [(420, 1.4), (950, 1.0)], 0.6, 26, 0.4), 0.7), (1.4, vida_robada(), 0.5)),
	"alquitran": lambda: juntar(*[(i * 0.08, silbar(0.3, [300, 600]), 0.35) for i in range(4)], *[(0.35 + i * 0.08, tambor(180, 70, 0.15, 0.6), 0.7) for i in range(4)],
		*[(0.35 + i * 0.08, burbujas(0.2, 3, 80, 200), 0.6) for i in range(4)], (0.67, lodo(0.5), 1.0), (0.67, burbujas(0.6, 10, 60, 160), 0.8)),
	"constriccion_de_corriente": lambda: juntar(*[(i * 0.08, estirar(0.12, 140, 200), 0.7) for i in range(3)], (0.26, estirar(0.14, 90, 60), 1.0), (0.26, descarga(0.3), 1.1), (0.3, chispazo_electrico(0.3, 80), 0.7)),
	"aliento_ancestral": lambda: juntar((0, soplo(0.9, 150, 700, [0, 1, 0.8, 0], 3000), 1.0), (0, voz(0.9, [70, 60], [0, 0.8, 0.6, 0], [(220, 1.3), (500, 0.7)], 0.4, 18, 0.5), 0.7), (0.4, retumbo(0.5), 0.6),
		(0.9, explosion(0.6), 1.1)),
	"despertar_ancestral": lambda: juntar((0, retumbo(0.5, 200), 0.7), *[(i * 0.15, barrido(0.3, [200 + i * 60, 500 + i * 80], [0.3, 1, 0], triangulo), 0.5) for i in range(3)],
		(0.45, notas(chip.flauta, "C4:2 G4:2 C5:2 G5:4", 0.08), 0.6), (0.5, chispas("C5:1 E5:1 G5:1 C6:2", 0.07), 0.4)),
}
ATAQUES.update(ATAQUES_RUTAS)


if __name__ == "__main__":
	if len(sys.argv) > 2 and sys.argv[1] == "--gritos":
		for grito in GRITOS:
			if grito.__name__ in sys.argv[2:]:
				guardar(a_8_bits(comprimir(bajar(grito()), 0.24)), "gritos/%s.wav" % grito.__name__)
		sys.exit()
	if len(sys.argv) > 2 and sys.argv[1] == "--ambiente":
		for nombre in sys.argv[2:]:
			if nombre in BUCLES:
				guardar(comprimir(bajar(en_bucle(BUCLES[nombre]()), True), 0.14), "ambiente/%s.wav" % nombre, True)
			else:
				guardar(comprimir(bajar(SUELTOS[nombre]()), 0.2), "ambiente/%s.wav" % nombre)
		sys.exit()
	if len(sys.argv) > 2 and sys.argv[1] == "--efectos":
		for nombre in sys.argv[2:]:
			guardar(comprimir(bajar(EFECTOS[nombre]()), SUAVES.get(nombre, 0.2)), "efectos/%s.wav" % nombre)
		sys.exit()
	if len(sys.argv) > 1:
		for nombre in sys.argv[1:]:
			guardar(comprimir(bajar(ATAQUES[nombre]()), 0.2), "efectos/ataque_%s.wav" % nombre)
		sys.exit()
	for grito in GRITOS:
		x = bajar(grito())
		guardar(a_8_bits(comprimir(x, 0.24)), "gritos/%s.wav" % grito.__name__)
	for nombre, efecto in EFECTOS.items():
		guardar(comprimir(bajar(efecto()), SUAVES.get(nombre, 0.2)), "efectos/%s.wav" % nombre)
	for nombre, ruidos in BUCLES.items():
		guardar(comprimir(bajar(en_bucle(ruidos()), True), 0.14 if nombre != "temblor" else 0.22), "ambiente/%s.wav" % nombre, True)
	for nombre, ruidos in SUELTOS.items():
		guardar(comprimir(bajar(ruidos()), 0.2), "ambiente/%s.wav" % nombre)
	for nombre, ataque in ATAQUES.items():
		guardar(comprimir(bajar(ataque()), 0.2), "efectos/ataque_%s.wav" % nombre)
