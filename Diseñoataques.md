# Diseño de los ataques

> Copiado tal cual de `Diseños Juego Dino.docx` (Dino-dots 1): los ataques de cada dino y las reglas de tipos, críticos y estados. Los ataques nuevos de Dino-dots 2 se agregan al final.

## Ataques de cada dino

### T-Rey

Ataques: arañazo (ataque normal con 15 PA, una potencia de 30), meneo (ataque normal con 10 PA, baja la defensa del rival 1 punto), Bola fuego (ataque de fuego con 15 de PA, una potencia de 35 y un 15% de probabilidad de quemar al rival) y por ultimo Explosion de almas ( ataque de fuego con 5 de PA, una potencia de 90 y un 80% de precisión).

### Veloraz

Ataques: Coletazo (ataque normal con 15 de PA y 30 de potencia), Salto ágil (ataque normal sube en un punto la velocidad del usuario, tiene 10 de PA), mordisco pírico (ataque de fuego con 12 de PA, 30 de potencia y un 10% de probabilidad de hacer retroceder al rival) y por ultimo Corte Volcánico (ataque de fuego con 10 de PA y 15 de potencia por golpe, este funciona dando entre 3 y 6 golpes aleatoriamente, son ataques de garras de fuego).

### Carnivex

Ataques: Garrazo (ataque normal con 10 de PA y 30 de potencia, así como un 80% de precisión), meneo (ya lo conoces), mordisco pírico y embestida de calor (ataque de fuego con 5 de PA y 75 de potencia, sube en 1 punto el ataque especial del usuario).

### Dracobeast

Ataques: garrazo, Grito dragón (sube en 1 punto el ataque especial y el ataque del usuario, con 10 de PA y no se puede usar dos turnos seguidos), lanzallamas (potente ataque de fuego con 10 de PA y 40 de potencia, tiene un 20% de chances de quemar al rival) y por ultimo Fragua viva (ataque de tipo fuego con 3 de PA y 90 de potencia, tiene un 75% de precisión, el usuario requiere descansar un turno después de usarlo).

### Mozza

Ataques: Mordisco (ataque normal con 10 de PA y 35 de potencia), Chapoteo (ataque normal que baja en un punto el ataque del rival, 10 de PA), Géiser (ataque de agua con 7 de PA, 45 de potencia y un 15 % de chances de quemar al rival) y por ultimo Agua control (ataque tipo agua con 15 de PA y 40 de potencia)

### Ictiorey

Ataques: Coletazo (ataque normal con 7 de PA y 45 de potencia, tiene un 85% de precisión), chapoteo, Pulsochorro (ataque de agua con 7 de PA, 70 de potencia y 75% de precisión) y por ultimo Tsunami (ataque de 10 de PA, 30 de potencia y que nunca falla)

### Dunkletipus

Ataques: mordisco, meneo, Pulsochorro y Gillotina (ataque de tipo agua con 5 de PA y 80 de potencia, tiene un 70% de precisión pero si acierta al rival lo hace retroceder).

### Spirokraken

Ataques: atadura (ataque normal con 10 de PA y 25 de potencia, tiene un 60% de chance de bajar en 1 punto la velocidad del rival), octocontrol (ataque normal que sube en 1 punto la velocidad y la defensa del usuario, no se puede usar de seguido), Tintazo (ataque tipo agua con 10 PA y 75 de potencia, tiene un 10% de probabilidad de bajar la precisión del rival en un 0.5 puntos) y por ultimo geiser.

### Trice

Ataques: embestida (ataque normal emblema del trice, con 15 de PA y 25 de potencia se potencia en un 15% por la vida del dino usuario), meneo, Fotositesis (ataque de planta, cura con los siguientes parámetros 50 de potencia y 10 de PA, tiene un 85% de precisión) y por último golpe otoñal (ataque de tipo planta con 15 de PA y 40 de potencia)

### Parasiphon

Ataques: coletazo, salto ágil, hojas vibrantes (ataque de tipo planta con 15 de PA y 40 de potencia) y por ultimo Llamado aurora (ataque de tipo planta con 10 de PA y 55 de potencia, tiene un 20% de probabilidad de subir en 1 punto el ataque del usuario).

### Brontopress

Ataques: meneo, coletazo, Cuello hoja (ataque de planta con 10 PA, 80 de potencia y 80% de precisión, si falla el usuario recibirá daño equivalente a 30 de potencia) y por ultimo hojas vibrantes.

### Estegostrius

Ataques: coletazo, meneo, placas vitales (ataque de planta con 50 de potencia y 10 de PA, roba un 40% del daño que hace) y golpe otoñal.

### Saberbeast

Ataques: Garrazo, salto ágil, Sables de historia (ataque de tipo tierra con 20 de PA y 30 de potencia, roba el 20% del daño que hace) y por ultimo Mordida certera (ataque de tierra con 5 de PA y 90 de potencia, tiene un 75% de precisión pero si acierta el usuario roba 30% del daño hecho y sube en 1 punto su ataque).

### Mamuthus

Ataques: Trompada (ataque normal original de mamuthus con 10 de PA y 30 de potencia), meneo, Plancha terrestre (ataque de tierra con 10 de PA y 45 de potencia, baja en un punto la velocidad del rival) y por último Carga Pesada (ataque de tierra con 3 de PA y 100 de potencia, tiene un 75% de precisión, si acierta sube en un punto la defensa del usuario)

### Arctodus

Ataques: Abrazo de oso (ataque normal con 10 de PA, 35 de potencia y 75% de precisión, con este ataque el oso abraza al rival y no le permite moverse en ese turno, tiene prioridad así que no importa si el rival tiene mas velocidad, no se puede usar de seguido), garrazo, Rugido del oso (ataque de tierra con 15 de PA y 45 de potencia, fuerte rugido que golpea al rival y baja en un punto su defensa) y RompeHuesos (ataque del tipo tierra con 7 de PA y 100 de potencia, ataque tipo mordisco, tiene un 15% de probabilidad de aturdir al rival, roba un 10% del daño hecho)

## Tipos y ataques

Tipos:

Fuego: sus ataques son de tipo especial, hacen un x1.5 de daño a planta y un x0.70 de daño al agua, de resto es x1.

Agua: sus ataques se valen de su ataque y se ayudan en un 0.25 de su velocidad. Daño x1.5 al fuego y x0.70 al planta.

Planta: sus ataques se basan en su ataque ayudado en un 0.5 por su vida, daño x1.5 al agua y x0.70 al fuego.

Tierra: sus ataques se basan en la siguiente formula (Ataque + ataque especial)/2, su daño es de x1.25 a tierra y de resto x1.

Normal: estos ataques son de tipo normal, hacen un x1 a todos, excepto al tierra a ellos les hace un x0.8, ya que la tierra resiste un poco los golpes normales. Su daño se dará por la siguiente ecuación, (ataque+velocidad)/4\1(0.02 de la vida), verifica que estos ataques no sean un oneshot,

Ataque critico: Cada ataque que ejecute un dino tiene un 7.8% de probabilidad de ser crítico, esto hace más dinámicas las batallas así como llamativas.

Estados:

El estado quemadura dura 3 turnos y quita de a 3 HP.

Los efectos de bajar o subir estadísticas, duran hasta que el combate acabe, una vez acabe se vuelve a lo que tenia originalmente el dino.


## Ataques nuevos de Dino-dots 2

