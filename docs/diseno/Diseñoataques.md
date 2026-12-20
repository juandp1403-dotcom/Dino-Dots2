# Diseño de los ataques — Dino-dots 2

> Los ataques están ordenados **por tipo**. Los de Dino-dots 1 vienen de `Diseños Juego Dino.docx`, con los valores del diseño original. Durante el balance de Dino-dots 1 algunos números cambiaron; los finales están en el GDD de Dino-dots 1, secciones 10.6 y 15.1.
> La tabla de efectividad y los tipos combinados están en `tipos.md`. Qué ataques tiene cada dino está en `DiseñoDinos.md`, y a qué nivel los aprende (más 4 extra) en `aprendizaje.md`.

---

## Reglas generales

**Categorías**
- **Daño:** hace daño y puede tener un efecto extra.
- **Estado:** no hace daño; solo sube o baja estadísticas. No mira la tabla de tipos.
- **Curación:** recupera PS del usuario.

**Datos de cada ataque:** PA (cuántas veces se puede usar), potencia, precisión (si no se dice, **100 %**) y efecto.

**Ataque crítico:** cada ataque que ejecute un dino tiene un **7.8 %** de probabilidad de ser crítico, esto hace más dinámicas las batallas así como llamativas. (×1.5 de daño.)

**Estados**

Un dino solo puede tener **un estado a la vez** (quemado, paralizado, congelado o envenenado) 🟡. Uno nuevo no reemplaza al que ya tiene.

- **Quemadura:** dura 3 turnos y quita 3 PS cada turno. Un dino de tipo Fuego no puede quemarse (`tipos.md`).
- **Parálisis:** el dino pierde 10 puntos de Velocidad y tiene un 45 % de probabilidad de no moverse en su turno. No desaparece hasta curar al dino.
- **Congelado** ✅: lo causan algunos ataques de Hielo. El dino **no se mueve durante 3 turnos**.
  - 🟡 Un dino de tipo **Hielo** no puede congelarse.
  - 🟡 Si recibe un ataque de **Fuego**, se descongela al instante.
- **Envenenado** ✅: dura **hasta que se cure al dino** y **solo hace daño en combate**. El daño crece **cada dos turnos**: empieza en **2 PS** y llega como máximo a **12**.

  | Turno envenenado | 1–2 | 3–4 | 5–6 | 7–8 | 9–10 | 11 o más |
  |---|---|---|---|---|---|---|
  | PS que pierde | 2 | 4 | 6 | 8 | 10 | 12 |

  - 🟡 En cada combate nuevo, el daño vuelve a empezar en 2.
  - 🟡 Un dino de tipo **Hierro** no puede envenenarse.
  - Lo causan Savia letal (Silvatherium), Mordida tóxica (Komodo) y Fauces de dragón (Megalania).
- **Subir o bajar estadísticas:** dura hasta que el combate acabe; al terminar, el dino vuelve a lo que tenía originalmente. ✅ **El dino que recibe el cambio tiene su animación**: la misma del "sube" de Ecorracido: destellos que suben, teñidos con el color de la estadística, si sube, y que caen si baja; vale para cualquier estadística (`interfaz.md`, 3.1).
- **Retroceder:** el rival pierde su turno.
- **Aturdir:** el rival pierde su siguiente acción.
- **Atrapado** 🟡: el rival no puede cambiar de dino y pierde PS al final de cada turno durante 3 turnos (Enredo y Constrictor de acero).

**Efectos especiales** 🟡 (como en Dino-dots 1, los tienen los ataques emblema):
- **Prioridad:** actúa primero aunque el rival sea más rápido.
- **Carga:** el primer turno se prepara y ataca en el segundo. Si se sumerge (Emboscada de magma), no se le puede golpear mientras tanto.
- **Varios golpes:** da varios golpes seguidos (Corte volcánico, Cola látigo, Desgarro eléctrico, Ataque en manada).
- **Robo de vida:** cura al usuario una parte del daño que hace.
- **Crítico alto:** 25 % de golpe crítico en vez de 7.8 %.
- **Ignora la Defensa subida:** no cuenta las subidas de Defensa del rival.

**Ataques emblema** ★: cada dino tiene un ataque con un efecto especial que lo identifica, como el RompeHuesos de Arctodus o la Carga pesada de Mamuthus. Los legendarios tienen **uno por cada tipo**.

**Escala de potencias** 🟡 (para que los ataques nuevos queden parejos con los de Dino-dots 1):

| Nivel del ataque | Potencia | PA | Precisión |
|---|---|---|---|
| Básico | 30–45 | 15–20 | 100 % |
| Medio | 50–70 | 10 | 90–100 % |
| Fuerte | 75–90 | 5–7 | 70–90 % |
| Emblema muy fuerte | 90–120 | 3–5 | Tiene un costo: carga, falla, retroceso, descanso o pocos PA |

**Forcejeo:** si a un dino no le quedan PA en ningún ataque, usa Forcejeo (Normal, potencia 20, el usuario recibe 1/4 del daño que causa).

### Plantilla para un ataque nuevo

```
Nombre — tipo — categoría — PA — potencia — precisión — efecto — qué dinos lo usan
```

---

## Normal

> **El tipo Normal solo existe para los ataques: ningún dino es de tipo Normal.**
> Pega con el Ataque del dino y se defiende con la Defensa. Es neutro contra todos los tipos, salvo **×½ contra Hierro**.
>
> Texto original del autor (Dino-dots 1): "Normal: estos ataques son de tipo normal, hacen un x1 a todos, excepto al tierra a ellos les hace un x0.8, ya que la tierra resiste un poco los golpes normales. Su daño se dará por la siguiente ecuación, (ataque+velocidad)/4\1(0.02 de la vida), verifica que estos ataques no sean un oneshot". (El ×0.8 contra Tierra ya no aplica: ver `tipos.md`.)

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Arañazo** | Daño | 15 | 30 | 100 % | — | T-Rey, Beipiaosaurus |
| **Meneo** | Estado | 10 | — | 100 % | Baja la Defensa del rival 1 punto | T-Rey, Carnivex, Dunkletipus, Trice, Brontopress, Estegostrius, Mamuthus, Criolophus, Pachydomo, Minmetal |
| **Coletazo** | Daño | 15 | 30 | 100 % | — | Veloraz, Parasiphon, Brontopress, Estegostrius, Carnopress, Diploquake, Pachydomo |
| **Coletazo marino** | Daño | 7 | 45 | 85 % | — (en el documento se llama "Coletazo", con otros valores) | Ictiorey, Shastatitan |
| **Salto ágil** | Estado | 10 | — | 100 % | Sube la Velocidad del usuario 1 punto | Veloraz, Parasiphon, SaberBeast, Uthabite, Lambeaurorus, Mirambique, Meganflow, Phorusrhacos, Titanis, Voltardilla, Truenolobo, Beipiaosaurus, Wakaleo |
| **Garrazo** | Daño | 10 | 30 | 80 % | — | Carnivex, Dracobeast, SaberBeast, Arctodus, Pyrobeast, Pterocatcher, Quetzalodon, Hieratorei, Criolophus, Glacitaurus, Deltaspino, Komodo, Wakaleo |
| **Grito dragón** | Estado | 10 | — | 100 % | Sube el Ataque y el Ataque Especial del usuario 1 punto. No se puede usar dos turnos seguidos | Dracobeast, Carnopress, Elasmodraco |
| **Mordisco** | Daño | 10 | 35 | 100 % | — | Mozza, Dunkletipus, Xiphaudax, Meganflow, Voltardilla, Truenolobo, Manglespino, Wakaleo |
| **Chapoteo** | Estado | 10 | — | 100 % | Baja el Ataque del rival 1 punto | Mozza, Ictiorey, Deprax, Manglespino |
| **Atadura** | Daño | 10 | 25 | 100 % | 60 % de bajar la Velocidad del rival 1 punto | Spirokraken, Ferroboa |
| **Octocontrol** | Estado | 10 * | — | 100 % | Sube la Velocidad y la Defensa del usuario 1 punto. No se puede usar seguido | Spirokraken, Gigactopus |
| **Embestida** | Daño | 15 | 25 | 100 % | ★ **Emblema de Trice.** Se potencia un 15 % por la vida del usuario | Trice |
| **Trompada** | Daño | 10 | 30 | 100 % | Ataque original de Mamuthus | Mamuthus, Tundruthus |
| **Abrazo de oso** | Daño | 10 | 35 | 75 % | ★ **Emblema de Arctodus.** El oso abraza al rival y no le deja moverse ese turno. Tiene prioridad (actúa primero aunque el rival sea más rápido). No se puede usar seguido | Arctodus, Angusurus |
| **Rugido titánico** | Estado | 5 | — | 100 % | ★ **Emblema de T-Doom.** Un rugido que hace temblar el suelo: baja el Ataque y el Ataque Especial del rival 1 punto. Tiene prioridad | T-Doom |
| **Enredo** | Daño | 10 | 35 | 90 % | Lo atrapa entre los tentáculos 3 turnos (**atrapado**): pierde 3 PS al final de cada turno y no puede cambiar de dino | Gigactopus |
| **Ecorracido** | Estado | 10 | — | 100 % | Sube el Ataque del usuario 1 punto | Phorusrhacos, Pachydomo, Stygiferro, Entherror |
| **Aullido boreal** | Estado | 10 | — | 100 % | Baja el Ataque del rival 1 punto | Aenoborus |
| **Bramido ancestral** | Estado | 10 | — | 100 % | Bramido que retumba en todo el bosque: baja el Ataque y la Velocidad del rival 1 punto | Silvatherium |

\* El documento no daba los PA de Octocontrol; en Dino-dots 1 se le pusieron 10.

---

## Fuego

> Ataques especiales: pegan con el **Ataque Especial** y se defienden con la **Defensa Especial**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Bola de fuego** | Daño | 15 | 35 | 100 % | 15 % de quemar al rival | T-Rey, Jabalodon |
| **Explosión de almas** | Daño | 5 | 90 | 80 % | ★ **Emblema de T-Rey.** Su ataque más fuerte, el de la bestia de fuego | T-Rey |
| **Mordisco pírico** | Daño | 12 | 30 | 100 % | 10 % de hacer retroceder al rival | Veloraz, Carnivex |
| **Corte volcánico** | Daño | 10 | 15 por golpe | 100 % | ★ **Emblema de Veloraz.** Da entre 3 y 6 golpes al azar; son ataques de garras de fuego | Veloraz |
| **Embestida de calor** | Daño | 5 | 75 | 100 % | ★ **Emblema de Carnivex.** Sube el Ataque Especial del usuario 1 punto | Carnivex, Carnopress |
| **Lanzallamas** | Daño | 10 | 40 | 100 % | Potente ataque de fuego. 20 % de quemar al rival | Dracobeast, T-Doom, Uthabite, Entherror |
| **Fragua viva** | Daño | 3 | 90 | 75 % | ★ **Emblema de Dracobeast.** El usuario descansa un turno después de usarlo | Dracobeast, Pyrobeast |
| **Quemador de almas** | Daño | 5 | 90 | 90 % | ★ **Emblema de T-Doom.** Quema siempre al rival. Si el rival ya estaba quemado, la potencia sube a 120 | T-Doom |
| **Embite solar** | Daño | 5 | 120 | 100 % | ★ **Emblema de Pyrobeast.** El primer turno absorbe el calor del sol (**carga**) y ataca en el segundo. 30 % de quemar | Pyrobeast |
| **Mandíbula volcánica** | Daño | 10 | 70 | 100 % | Muerde con sus mandíbulas al rojo vivo. 30 % de quemar al rival | Lavasuchus |
| **Giro de lava** | Daño | 5 | 100 | 85 % | ★ **Emblema Fuego de Lavasuchus.** Atrapa al rival y gira con él dentro de la lava, como hacen los cocodrilos. 50 % de quemar. No se puede usar dos turnos seguidos | Lavasuchus |
| **Embite porcino** | Daño | 10 | 50 | 100 % | ★ **Emblema de Jabalodon.** Embiste echando fuego por la nariz: 20 % de quemar al rival, y sube el Ataque Especial del usuario 1 punto | Jabalodon, Entherror |

---

## Agua

> Pegan con el **Ataque**, ayudado en un 0.25 por la **Velocidad**, y se defienden con la **Defensa**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Géiser** | Daño | 7 | 45 | 100 % | ★ **Emblema de Mozza.** 15 % de quemar al rival (así está en el diseño original) | Mozza, Spirokraken, Deprax |
| **Agua control** | Daño | 15 | 40 | 100 % | — | Mozza |
| **Pulsochorro** | Daño | 7 | 70 | 75 % | — | Ictiorey, Dunkletipus, Deltaspino |
| **Tsunami** | Daño | 10 | 30 | Nunca falla | ★ **Emblema de Ictiorey.**  | Ictiorey, Shastatitan, Xiphaudax, Elasmodraco |
| **Guillotina** | Daño | 5 | 80 | 70 % | ★ **Emblema de Dunkletipus.** Si acierta, hace retroceder al rival | Dunkletipus, Xiphaudax |
| **Tintazo** | Daño | 10 | 75 | 100 % | ★ **Emblema de Spirokraken.** 10 % de bajar la precisión del rival 0.5 puntos | Spirokraken, Gigactopus |
| **Zambullida** | Daño | 10 | 70 | 95 % | Se lanza desde lo alto con todo su peso. 20 % de hacer retroceder al rival | Shastatitan |
| **Giro torpedo** | Daño | 15 | 45 | 100 % | Gira como un torpedo: tiene prioridad | Deprax |
| **Pesca submarina** | Daño | 10 | 65 | 100 % | ★ **Emblema de Manglespino.** Caza como los grandes pescadores: contra dinos de tipo Agua, la potencia sube a 100 | Quetzalodon, Manglespino, Deltaspino |

---

## Planta

> Pegan con el **Ataque**, ayudado en un 0.5 por la **vida (PS)**, y se defienden con la **Defensa**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Fotosíntesis** | Curación | 10 | 50 (de curación) | 85 % | Cura al usuario | Trice |
| **Golpe otoñal** | Daño | 15 | 40 | 100 % | — | Trice, Estegostrius, Styleaf, Jabalodon |
| **Hojas vibrantes** | Daño | 15 | 40 | 100 % | — | Parasiphon, Brontopress, Lambeaurorus, Manglespino |
| **Llamado aurora** | Daño | 10 | 55 | 100 % | ★ **Emblema de Parasiphon.** 20 % de subir el Ataque del usuario 1 punto | Parasiphon |
| **Cuello hoja** | Daño | 10 | 80 | 80 % | ★ **Emblema de Brontopress.** Si falla, el usuario recibe un daño equivalente a 30 de potencia | Brontopress |
| **Placas vitales** | Daño | 10 | 50 | 100 % | ★ **Emblema de Estegostrius.** Roba el 40 % del daño que hace | Estegostrius |
| **Escudo hoja** | Estado | 10 | — | 100 % | Se cubre de hojas duras: sube la Defensa del usuario 2 puntos | Styleaf, Mirambique |
| **Púas vitales** | Daño | 10 | 60 | 100 % | ★ **Emblema de Mirambique.** Clava las púas y roba el 50 % del daño que hace | Mirambique |
| **Parallamado** | Daño | 10 | 60 | 100 % | ★ **Emblema de Lambeaurorus.** Un llamado que entumece: 30 % de paralizar al rival | Lambeaurorus |
| **Cola látigo** | Daño | 10 | 20 por golpe | 90 % | ★ **Emblema de Diploquake.** La cola restalla como un látigo: da entre 2 y 5 golpes al azar | Diploquake |
| **Látigo de lianas** | Daño | 15 | 45 | 100 % | ★ **Emblema de Ferroboa.** Se cuelga de las lianas y azota: 30 % de bajar la Velocidad del rival 1 punto | Ferroboa |
| **Ramoneo** | Curación | 10 | — | 100 % | Come de las copas más altas: recupera el 30 % de sus PS máximos | Silvatherium |
| **Savia letal** | Daño | 5 | 100 | 85 % | ★ **Emblema Planta de Silvatherium.** Su ataque más fuerte: lo baña en savia venenosa. 40 % de **envenenar** al rival | Silvatherium |
| **Mordida tóxica** | Daño | 10 | 65 | 95 % | ★ **Emblema de Komodo.** Muerde con la baba de las glándulas de veneno de su mandíbula: 30 % de envenenar al rival | Komodo, Megalania |
| **Escarbar** | Curación | 5 | — | 100 % | Escarba la tierra y se come lo que encuentra: recupera el 35 % de sus PS máximos | Jabalodon |

---

## Tierra

> Pegan con **(Ataque + Ataque Especial) / 2** y se defienden con **(Defensa + Defensa Especial) / 2**. Su efectividad cambia en Dino-dots 2: ver `tipos.md`.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Sables de historia** | Daño | 20 | 30 | 100 % | Roba el 50 % del daño que hace | SaberBeast, Meganflow |
| **Mordida certera** | Daño | 5 | 90 | 75 % | ★ **Emblema de SaberBeast.** Si acierta, roba el 50 % del daño hecho y sube el Ataque del usuario 1 punto | SaberBeast |
| **Plancha terrestre** | Daño | 10 | 45 | 100 % | Baja la Velocidad del rival 1 punto | Mamuthus, Diploquake |
| **Carga pesada** | Daño | 3 | 100 | 75 % | ★ **Emblema de Mamuthus.** Si acierta, sube la Defensa del usuario 1 punto | Mamuthus, Tundruthus, Ankylomaza |
| **Rugido del oso** | Daño | 15 | 45 | 100 % | Fuerte rugido que golpea al rival y baja su Defensa 1 punto | Arctodus |
| **RompeHuesos** | Daño | 7 | 100 | 100 % | Ataque tipo mordisco. 15 % de aturdir al rival. Roba el 40 % del daño hecho | Arctodus, Angusurus |
| **Cornada subterránea** | Daño | 10 | 80 | 90 % | ★ **Emblema de Carnopress.** Embiste desde debajo de la tierra: ignora las subidas de Defensa del rival y tiene un 30 % de bajarle la Defensa 1 punto | Carnopress |
| **Sismo** | Daño | 10 | 75 | Nunca falla | Hace temblar todo el terreno | Diploquake, Ankylomaza |
| **Grito de la montaña** | Daño | 10 | 60 | 100 % | Un rugido que hace caer rocas: baja el Ataque del rival 1 punto | Angusurus |
| **Patadón terrestre** | Daño | 10 | 70 | 95 % | 20 % de bajar la Velocidad del rival 1 punto | Titanis |
| **Marea de lodo** | Daño | 10 | 70 | 95 % | ★ **Emblema de Deltaspino.** Levanta una ola de lodo del río: baja la precisión del rival 1 punto | Deltaspino |
| **Emboscada de magma** | Daño | 10 | 80 | 100 % | ★ **Emblema Tierra de Lavasuchus.** El primer turno se sumerge en la lava y no se le puede golpear; en el segundo sale y ataca | Lavasuchus |
| **Escamas de obsidiana** | Estado | 10 | — | 100 % | Sus placas se endurecen como roca volcánica: sube la Defensa y la Defensa Especial del usuario 1 punto | Lavasuchus |
| **Pisotón colosal** | Daño | 10 | 70 | 90 % | Pisa con todo su peso. 20 % de aturdir al rival | Silvatherium |
| **Bloque de pirámide** | Daño | 10 | 75 | 90 % | Arranca un bloque de piedra de la pirámide y lo lanza. 20 % de hacer retroceder al rival | Gigantopitlán |
| **Alquitrán** | Daño | 10 | 60 | 90 % | Lanza un chorro de alquitrán pegajoso, como los pozos donde quedaban atrapados mamuts y smilodones: baja la Velocidad del rival 1 punto | — |

---

## Hielo

> 🟡 Pega con **(Ataque + Ataque Especial) / 2** y se defiende con **(Defensa + Defensa Especial) / 2**, como Tierra y Dragón, porque casi todos los dinos de Hielo son físicos (`tipos.md`, sección 5).

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Criocontrol** | Daño | 10 | 60 | 100 % | ★ **Emblema de Shastatitan.** Controla el agua helada a su alrededor: 15 % de **congelar** al rival | Shastatitan |
| **Marfil helado** | Daño | 7 | 80 | 90 % | ★ **Emblema de Tundruthus.** Embiste con los colmillos cubiertos de hielo: 15 % de congelar | Tundruthus |
| **Aurora boreal** | Daño | 10 | 70 | 90 % | Luces heladas que caen del cielo: 10 % de congelar | Lambeaurorus |
| **Serenata** | Estado | 5 | — | 100 % | El dino toca una pequeña serenata con su trompa: sube su Velocidad 1 punto y recupera el **20 % de sus PS máximos** | Tundruthus |
| **Cresta helada** | Daño | 15 | 45 | 100 % | ★ **Emblema de Criolophus.** Golpe con la cresta de hielo: 10 % de congelar | Criolophus, Glacitaurus |
| **Aliento gélido** | Daño | 15 | 40 | 100 % | 30 % de bajar la Velocidad del rival 1 punto | Criolophus |
| **Avalancha** | Daño | 10 | 60 | 100 % | ★ **Emblema de Glacitaurus.** Siempre ataca al último; si el rival lo golpeó en ese turno, la potencia sube a 120 | Glacitaurus |
| **Colmillo de escarcha** | Daño | 15 | 60 | 95 % | ★ **Emblema de Aenoborus.** Muerde con colmillos de hielo: 10 % de congelar y 10 % de hacer retroceder. Contra un rival **paralizado**, la potencia sube a 120 | Aenoborus |
| **Ventisca** | Daño | 5 | 90 | 70 % | Una tormenta de nieve: 20 % de congelar | Aenoborus, Yutyrano |
| **Garra helada** | Daño | 10 | 80 | 95 % | ★ **Emblema Hielo de Yutyrano.** 30 % de congelar al rival | Yutyrano |

---

## Eléctrico

> 🟡 Pega con el **Ataque Especial**, ayudado en un 0.25 por la **Velocidad**, y se defiende con la **Defensa Especial**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Choque estático** | Daño | 15 | 40 | 100 % | 20 % de **paralizar** al rival | Uthabite, Voltardilla, Truenolobo, Beipiaosaurus, Therizinosaurus |
| **Sables relámpago** | Daño | 10 | 65 | 95 % | ★ **Emblema de Meganflow.** Clava los sables cargados de estática: roba el 25 % del daño y tiene un 20 % de paralizar | Meganflow |
| **Desgarro eléctrico** | Daño | 10 | 20 por golpe | 95 % | ★ **Emblema de Uthabite.** Da entre 2 y 4 zarpazos eléctricos; cada uno tiene un 10 % de paralizar | Uthabite, Aenoborus |
| **Octopunzada** | Daño | 10 | 55 | 100 % | ★ **Emblema de Gigactopus.** Pincha con los ocho tentáculos cargados: 30 % de paralizar | Gigactopus |
| **Carga aleta** | Daño | 10 | 60 | 95 % | Embiste con las placas cargadas de electricidad: 20 % de paralizar | Mirambique |
| **Chispazo** | Daño | 20 | 35 | 100 % | ★ **Emblema de Voltardilla.** Chispa rápida de la cola: tiene prioridad y un 10 % de paralizar | Voltardilla, Fulgopetauro |
| **Rayo de tormenta** | Daño | 5 | 90 | 80 % | ★ **Emblema de Fulgopetauro.** Llama a un rayo de las tormentas de ceniza: 30 % de paralizar | Fulgopetauro, Tormentoboa |
| **Abrazo voltaico** | Daño | 10 | 70 | 90 % | Se enrosca y descarga: 30 % de paralizar | — |
| **Constricción de corriente** | Daño | 10 | 30 | 75 % | Exclusivo de Tormentoboa. Se enrosca con las escamas cargadas: tiene prioridad (actúa primero aunque el rival sea más rápido), no le deja moverse ese turno y no se puede usar seguido, como Abrazo de oso. 10 % de paralizar | Tormentoboa |
| **Descarga de plumas** | Daño | 10 | 50 | 100 % | ★ **Emblema de Beipiaosaurus.** Eriza las plumas y suelta toda la estática de golpe: 30 % de subir la Velocidad del usuario 1 punto | Beipiaosaurus |
| **Garras de tormenta** | Daño | 10 | 60 | 100 % | ★ **Emblema Eléctrico de Therizinosaurus.** Las garras cargadas descargan un rayo al cortar: 20 % de paralizar al rival | Therizinosaurus |

---

## Volador

> 🟡 Pega con el **Ataque**, ayudado en un 0.5 por la **Velocidad**, y se defiende con la **Defensa**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Ventarrón** | Daño | 15 | 40 | 100 % | 20 % de bajar la precisión del rival 1 punto | Pterocatcher |
| **Aleteo** | Daño | 20 | 30 | 100 % | — | Pterocatcher, Hieratorei |
| **Vuelo bajo** | Daño | 15 | 40 | 100 % | ★ **Emblema de Pterocatcher.** Rasante sobre el agua: tiene prioridad | Pterocatcher |
| **Vuelo veloz** | Daño | 10 | 55 | 100 % | Sube la Velocidad del usuario 1 punto | Quetzalodon, Argelenken, Fulgopetauro |
| **Picotazo** | Daño | 20 | 35 | 100 % | — | Phorusrhacos, Titanis, Hieratorei |
| **Emboscada voladora** | Daño | 10 | 50 | 95 % | ★ **Emblema de Hieratorei.** Cae en picada desde lo alto: si ataca antes que el rival en el turno, la potencia sube a 100 | Hieratorei, Argelenken |
| **Ciclón** | Daño | 5 | 85 | 85 % | ★ **Emblema de Quetzalodon.** Un remolino de viento y agua: 20 % de aturdir al rival | Quetzalodon |
| **Hacha-pico** | Daño | 7 | 90 | 85 % | ★ **Emblema de Titanis.** Un pico como un hacha: 25 % de golpe crítico (lo normal es 7.8 %) | Titanis |
| **Perforadora** | Daño | 10 | 75 | 90 % | Desciende girando: ignora las subidas de Defensa del rival | Argelenken |
| **Planeo** | Daño | 15 | 50 | Nunca falla | — | Fulgopetauro |

---

## Lucha

> 🟡 Pega con el **Ataque** y se defiende con la **Defensa**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Prensa marina** | Daño | 7 | 85 | 90 % | ★ **Emblema de Deprax.** La mordida más fuerte de los mares: ignora las subidas de Defensa del rival y tiene un 30 % de aturdirlo | Deprax |
| **Cornada** | Daño | 15 | 45 | 100 % | 10 % de hacer retroceder al rival | Styleaf |
| **Impulso Cerox** | Daño | 10 | 70 | 95 % | ★ **Emblema de Styleaf.** Carga con todos sus cuernos: si el usuario tiene más PS que el rival, la potencia sube a 100 | Styleaf |
| **Azote osuno** | Daño | 10 | 40 por golpe | 90 % | ★ **Emblema de Angusurus.** Golpea dos veces con las zarpas; si el rival está aturdido, los dos golpes son críticos | Angusurus |
| **Patada aviar** | Daño | 10 | 65 | 100 % | ★ **Emblema de Phorusrhacos.** La patada del ave del terror: 30 % de aturdir | Phorusrhacos |
| **Llave polar** | Daño | 10 | 65 | 90 % | Agarra al rival y lo derriba en la nieve: 30 % de bajar su Velocidad 1 punto | Glacitaurus |
| **Cabezazo** | Daño | 10 | 70 | 90 % | ★ **Emblema de Pachydomo.** Embiste con el cráneo: 30 % de aturdir. El usuario recibe 1/4 del daño que causa | Pachydomo, Stygiferro |
| **Ataque en manada** | Daño | 10 | 15 por golpe | 100 % | ★ **Emblema de Truenolobo.** Ataca junto a su manada: un golpe por cada dino del equipo que no esté debilitado (máximo 6) | Truenolobo |
| **Puño colosal** | Daño | 15 | 60 | 100 % | Puñetazo de simio gigante | Gigantopitlán |
| **Golpes de pecho** | Estado | 10 | — | 100 % | Se golpea el pecho para intimidar: sube el Ataque y la Defensa del usuario 1 punto | Gigantopitlán |
| **Gran aplastamiento** | Daño | 5 | 110 | 80 % | ★ **Emblema Lucha de Gigantopitlán.** Salta y cae con los dos puños sobre el rival. 30 % de aturdir. Después, la Velocidad del usuario baja 1 punto | Gigantopitlán |
| **Mordida del infierno** | Daño | 5 | 80 | 85 % | ★ **Emblema de Entherror.** Le rompe un hueso al rival de un mordisco: roba el 60 % del daño que hace y baja la Defensa del rival 1 punto | Entherror |
| **Llave de garras** | Daño | 10 | 60 | 95 % | Agarra al rival con el pulgar semioponible y lo tumba: 20 % de aturdir | Thylacoleo |

---

## Hierro

> 🟡 Pega con el **Ataque**, ayudado en un 0.5 por la **Defensa**, y se defiende con la **Defensa**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Cola ferroza** | Daño | 15 | 50 | 100 % | 30 % de bajar la Defensa del rival 1 punto | T-Doom, Minmetal, Ferroboa, Komodo |
| **Contraplaca** | Daño | 10 | — | 100 % | ★ **Emblema de Minmetal.** Siempre ataca al último: si el rival lo golpeó en ese turno, le devuelve el **doble del daño** que recibió; si no, falla | Minmetal |
| **Hachazo** | Daño | 10 | 70 | 95 % | ★ **Emblema de Xiphaudax.** Un corte con la mandíbula blindada: 25 % de golpe crítico | Xiphaudax, Stygiferro |
| **Garras de oro** | Daño | 10 | 75 | 95 % | ★ **Emblema de Argelenken.** Garras doradas que roban el 25 % del daño que hacen | Argelenken |
| **Cúpula de hierro** | Daño | 7 | 90 | 85 % | ★ **Emblema de Stygiferro.** Embiste con la cúpula de hierro: 30 % de aturdir. El usuario recibe 1/4 del daño que causa | Stygiferro |
| **Blindaje** | Estado | 10 | — | 100 % | 🟡 Sube la Defensa del usuario 1 punto | Minmetal, Ankylomaza, Ferroboa, Tormentoboa, Komodo |
| **Maza de hierro** | Daño | 7 | 90 | 90 % | ★ **Emblema de Ankylomaza.** El golpe de la maza de la cola: 30 % de aturdir | Ankylomaza |
| **Constrictor de acero** | Daño | 10 | 50 | 90 % | ★ **Emblema de Tormentoboa.** Se enrosca con sus escamas de acero: deja al rival **atrapado** 3 turnos, pierde 5 PS al final de cada turno y no puede cambiar de dino | Tormentoboa |

---

## Dragón

> 🟡 Pega con **(Ataque + Ataque Especial) / 2** y se defiende con **(Defensa + Defensa Especial) / 2**.

| Ataque | Categoría | PA | Potencia | Precisión | Efecto | Lo usan |
|---|---|---|---|---|---|---|
| **Tornado dragón** | Daño | 10 | 60 | 90 % | 20 % de hacer retroceder al rival | Pyrobeast, Elasmodraco |
| **Furia abisal** | Daño | 5 | 60 | 100 % | ★ **Emblema de Elasmodraco.** Si el usuario tiene menos de la mitad de sus PS, la potencia sube a 120 | Elasmodraco |
| **Grito terrible** | Estado | 5 | — | 100 % | Baja el Ataque, el Ataque Especial y la Velocidad del rival 1 punto | Yutyrano |
| **Ira del Rey** | Daño | 5 | 110 | 90 % | ★ **Emblema Dragón de Yutyrano.** La ira del rey de los tiranos: nunca es poco eficaz; si el tipo del rival lo resiste, hace ×1 | Yutyrano |
| **Aliento ancestral** | Daño | 10 | 65 | 100 % | El aliento de los dinos más antiguos hace temblar al rival: 20 % de bajarle el Ataque 1 punto | Megalania, Therizinosaurus |
| **Despertar ancestral** | Estado | 10 | — | 100 % | Despierta la fuerza de los dinos más antiguos: sube la Velocidad y la Defensa del usuario 1 punto | Megalania, Thylacoleo |
| **Fauces de dragón** | Daño | 5 | 85 | 85 % | ★ **Emblema de Megalania.** La mordida venenosa del varano gigante: 30 % de envenenar al rival | Megalania |
| **Guadañas de dragón** | Daño | 5 | 95 | 90 % | ★ **Emblema Dragón de Therizinosaurus.** Cruza sus garras de un metro como guadañas. El usuario descansa un turno después de usarlo | Therizinosaurus |
| **Emboscada** | Daño | 10 | 50 | 95 % | ★ **Emblema de Wakaleo.** Salta desde lo alto y cae con todo su peso: se potencia un 15 % por la vida del usuario | Wakaleo, Thylacoleo |
| **Dentellada dracónica** | Daño | 15 | 80 | 95 % | ★ **Emblema de Thylacoleo.** Concentra energía dracónica en los colmillos y se lanza con una mordida brutal; al impactar, una explosión de energía rojiza con forma de mandíbula de dragón envuelve al rival. Roba el 45 % del daño que hace y tiene un 20 % de bajar la Defensa del rival 1 punto | Thylacoleo |

> 🟡 Los valores de los ataques nuevos de Dino-dots 2 (PA, potencia, precisión y efecto) son una **propuesta de balance**. Los nombres, los tipos y algunos efectos son del autor. El autor cambia lo que quiera.

> 🟡 Sugerencia: ahora que existe el tipo Dragón, **Grito dragón** podría pasar a ser de este tipo. Como no hace daño, el cambio no afecta a la tabla de tipos; solo a cómo se ve y se clasifica.

---

## Notas de balance de los ataques de las rutas legendarias (2026-12-16)

- **Emboscada** usa el mismo efecto que Embestida (Trice). Con la vida de Wakaleo queda en unos 65 de potencia, y con la de Thylacoleo en unos 70.
- **Escarbar** cura más que el Ramoneo del legendario Silvatherium (30 %); por eso tiene la mitad de PA.
- **Dentellada dracónica** se sale de la escala: con 80 de potencia lo normal son 5–7 PA, y además roba vida. Quedó con los números del autor; si en las pruebas pega de más, lo primero que se baja son los PA.
