# Objetos — Dino-dots 2

> Aquí van todos los objetos del juego, por secciones, con su precio. Los de Dino-dots 1 se copian con sus valores finales.

**Leyenda:** ✅ definido por el autor · 🟡 propuesta · 🔴 pendiente

**Reglas de la mochila (heredadas de Dino-dots 1)**
- Se elige a qué dino del equipo se le da el objeto, aunque no esté luchando.
- En combate, usar un objeto **gasta el turno** y va antes que los ataques.
- Fuera de combate, los objetos se usan desde **MOCHILA** en el menú de pausa.
- Si el objeto no haría nada (PS llenos, PA llenos, sin estado o dino debilitado), sale "No tendrá ningún efecto." y no se gasta.
- Para revivir a un dino debilitado está la curación (Rufina), no los objetos.
- ✅ **Objetos en el suelo:** salen con la forma de un **cráneo humano** (en la cueva helada de la tundra ✅; 🟡 en todo el juego). Se recogen al pulsar aceptar delante.
- ✅ **Se compran a Harry, el hechicero**, que está en cada pueblo y vende según el nivel de los rivales de la zona (última sección).
- ✅ **Todos los objetos tienen un valor.**
  - Los que se venden tienen su precio de compra.
  - 🟡 A Harry se le pueden vender por **la mitad** de ese precio.
  - Los objetos clave no se compran ni se venden.

### Plantilla para un objeto nuevo

```
Nombre — sección — qué hace — precio — dónde se consigue — desde qué líder — ¿se usa en combate?
```

---

## Curas

Recuperan PS de un dino. ✅ Hay cuatro, de menor a mayor: **Poción, Superpoción, Poción grande y Megapoción**.

**Cómo se cuadraron:** los PS máximos de un dino van de unos **40 a nivel 5** a unos **80–140 a nivel 30** (GDD 6.1).
- La Poción (20) cura medio dino al principio, pero casi nada al final.
- Cada cura nueva llega más o menos cuando la anterior se queda corta.
- La Megapoción siempre llena la vida.

| Objeto | Qué hace | Precio | Dónde se consigue | Desde 🟡 | En combate |
|---|---|---|---|---|---|
| **Poción** ✅ | Cura **20 PS** ✅ | **50** ✅ | Harry; 3 de regalo del profesor Farmsworth ✅; cráneos del suelo | El principio | Sí |
| **Superpoción** ✅ | Cura **40 PS** ✅ | **150** 🟡 | Harry; premio de líderes; cráneos | 3.er líder | Sí |
| **Poción grande** ✅ | Cura **80 PS** 🟡 | **400** 🟡 | Harry; cráneos | 5.º líder | Sí |
| **Megapoción** ✅ | Cura **todos los PS** 🟡 | **900** 🟡 | Harry; cráneos escondidos; ✅ regalo de la Aguadora de Oasis Hueso | 7.º líder | Sí |

> En Dino-dots 1 la Superpoción no se vendía: era el premio de Steller. 🟡 En Dino-dots 2 se vende desde el 3.er líder, porque ya no es la cura más fuerte.

---

## Curas de estado ✅/🟡

✅ El autor pidió curas de estado (para la cueva helada y la tienda).

| Objeto | Qué cura | Precio | Dónde se consigue | Desde | En combate |
|---|---|---|---|---|---|
| **Musgo fresco** 🟡 | Quemadura | **40** | Harry; cráneos | El principio | Sí |
| **Hoja calmante** 🟡 | Parálisis | **60** | Harry; Paso del Glaciar | El principio | Sí |
| **Ungüento caliente** 🟡 | Congelado | **60** | Harry; Paso del Glaciar | El principio | Sí |
| **Antídoto** 🟡 | Envenenado | **80** | Harry; Paso del Glaciar | 3.er líder | Sí |
| **Remedio total** 🟡 | Cualquier estado | **250** | Harry; cráneos | 5.º líder | Sí |

---

## Movimientos

Objetos que afectan a los ataques (PA).

| Objeto | Qué hace | Precio | Dónde se consigue | Desde | En combate |
|---|---|---|---|---|---|
| **Hierba Med.** ✅ | Restaura **todos los PA de un ataque** de un dino (se elige el dino y después el ataque) | **75** ✅ | Harry; cráneos | El principio | Sí (gasta el turno) |
| **Raíz vigorosa** 🟡 | Restaura **todos los PA de los 4 ataques** de un dino | **300** | Harry; cráneos | 5.º líder | Sí (gasta el turno) |

---

## Redes ✅/🟡

✅ **Cada red es mejor que la anterior.** ✅ La **Red metálica asegura la captura.**

| Objeto | Cómo atrapa (multiplicador) | Precio | Dónde se consigue | Desde | Aspecto 🟡 |
|---|---|---|---|---|---|
| **Red** 🟡 | ×1 | **40** | Harry; 5 de regalo del tipo raro; cráneos | El principio | Fibra trenzada, color paja |
| **Red de cuero** 🟡 | ×1.5 | **120** | Harry; cráneos | 3.er líder | Tiras de cuero marrón con nudos gruesos |
| **Red de hueso** 🟡 | ×2 | **300** | Harry; cráneos; ✅ regalo de la Cazadora de huesos (Cañón de los Huesos) | 6.º líder | Cuerdas con cuentas y anillas de hueso blanco que la hacen pesar |
| **Red metálica** ✅ | **Siempre atrapa** ✅ | **3000** 🟡 | 🟡 Premio del **7.º líder**, Óxido (la Forja, la única tribu que trabaja el metal); después, Harry la vende | 7.º líder | Malla de hierro forjado que brilla |

### Cómo funciona la captura 🟡
- ✅ Se usa **solo contra dinos salvajes** 🟡, nunca contra los de un entrenador ("¡Ese dino ya tiene dueño!").
- **Probabilidad de atrapar:**

  `atrapar = dificultad de la especie × red × vida × estado` (máximo 100 %)

  - **Vida** = `(3 × PS máximos − 2 × PS actuales) / (3 × PS máximos)`:
    - Con la vida llena vale ⅓.
    - Con 1 PS vale casi 1.
    - Cuanto más herido, más fácil.
  - **Estado:**
    - ×1.5 si está paralizado o congelado.
    - ×1.2 si está quemado o envenenado.
    - ×1 si no tiene estado.
  - **Dificultad de la especie** (según su total):

  | Especie | Dificultad | Ejemplo: vida llena, Red | Ejemplo: casi sin vida, Red |
  |---|---|---|---|
  | Base de 280–330 (Voltardilla, Criolophus…) | 0.60 | 20 % | 60 % |
  | Base de 360 (Spirokraken, Hieratorei…) | 0.45 | 15 % | 45 % |
  | Evolución salvaje (460–540) | 0.25 | 8 % | 25 % (50 % con Red de hueso) |
  | Elasmodraco (500, muy raro) | 0.12 | 4 % | 12 % (24 % con Red de hueso) |
  | Legendario (600) | 0.05 | 2 % | 5 % (15 % con Red de hueso y paralizado) |

- **Al fallar:** "¡El dino rompió la red!". Se gasta la red y el turno, y el salvaje ataca.
- **Al atrapar:**
  - Se le pone un mote (opcional).
  - Se anota completo en la Dinorecorder.
  - Si el equipo ya tiene 6 ✅, va al **corral** 🟡 (ver abajo).
- 🟡 **El corral:** los dinos que no caben en el equipo se guardan en el **corral de Rufina**. Se cambian en cualquiera de sus tiendas, junto a la hoguera.

---

## Objetos

Objetos con otros usos: evolución y objetos clave de la historia.

| Objeto | Qué hace | Precio | Dónde se consigue | En combate |
|---|---|---|---|---|
| **Dinorecorder** ✅ | Libreta donde se anotan los dinos vistos (boceto a lápiz) y capturados (todos los datos). GDD 6.3.3 | Objeto clave | Te la da el profesor Farmsworth en el capítulo 1 | No |
| **Mapa** ✅ | Muestra el mundo y en qué parte está el jugador. ✅ Se ve como un **mapa viejo, sin colores**, dibujado sobre un **pergamino desgastado**, pero con toda la información (GDD 6.3.6) | Objeto clave | ✅ Te lo da tu madre la primera vez que vuelves a casa con tu dino | No |
| **Leña de la tribu** 🟡 | Objeto clave: la leña que los Tizones quitaron a la tundra. Se entrega en Colmillo Blanco | Objeto clave | Al vencer a Brasa, en el Barranco Humeante | No |
| **Trofeos de tribu** 🟡 | Uno por líder, como las medallas (Colmillo de hielo, líder 1…). Se ven en la Dinorecorder | Objeto clave | Al vencer a cada líder | No |
| **Ámbar** 🟡 | Hace evolucionar a un dino que ya tiene el nivel, si el jugador había cancelado su evolución (GDD 6.2) | **500** | Harry (desde el 2.º líder); cráneos | No |

---

## La tienda de Harry ✅/🟡

✅ Harry vende objetos **según el nivel de los rivales**. 🟡 Su mercancía depende del **líder que toca vencer** en esa zona: cada tramo suma objetos al anterior.

| Antes del líder | As del líder | Añade 🟡 |
|---|---|---|
| 1 | 9 | Poción, Red, Hierba Med., Musgo fresco, Hoja calmante, Ungüento caliente |
| 2 | 12 | Ámbar |
| 3 y 4 | 15–18 | Superpoción, Antídoto, Red de cuero |
| 5 | 21 | Poción grande, Remedio total, Raíz vigorosa |
| 6 | 24 | Red de hueso |
| 7 y 8 | 27–30 | Megapoción. Red metálica, después de vencer al 7.º líder |

🟡 Si el jugador vuelve volando a un pueblo anterior, Harry vende lo de su tramo **actual**: siempre lleva lo que pide el camino.

### Cuánto dinero hay en el juego 🟡
Para que los precios tengan sentido (GDD 11):

| Origen | Monedas |
|---|---|
| Entrenador | 10 × el nivel de su as (un entrenador de nivel 6 da 60) |
| Jefe de banda | 20 × su nivel |
| Líder | 40 × su nivel (el líder 1 da 360; el 8, 1200) |
| Perder | −15 ✅ (heredado) |

- En todo el juego se ganan unas **20 000 monedas**.
- En la tundra, unas 1000: alcanzan para Pociones, redes y alguna cura de estado.
- Antes del 7.º líder el jugador junta lo suficiente para comprar **una** Red metálica, pero tiene que elegir entre eso y muchas curas.
