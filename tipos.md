# Tipos — Dino-dots 2

> Aquí se define cómo funcionan los tipos en Dino-dots 2. Los ataques y sus números siguen en `Diseñoataques.md`.
> Las **interacciones entre tipos** (quién le gana a quién, inmunidades y tipos combinados) se copian de cómo funcionan en Pokémon, adaptadas a los tipos de Dino-dots. Es solo la regla de juego: no se usa nada más de Pokémon.

**Leyenda:** ✅ definido por el autor · 🟡 propuesta · 🔴 pendiente

---

## 1. Los tipos ✅

| # | Tipo | Viene de | Identidad 🟡 | Color de carta 🟡 |
|---|---|---|---|---|
| 1 | **Normal** | Dino-dots 1 | Golpes físicos sin elemento. **Solo existe para los ataques: ningún dino es de tipo Normal** ✅. | `#A8A27A` |
| 2 | **Fuego** | Dino-dots 1 | Carnívoros, "el hambre de las llamas". | `#E2622B` |
| 3 | **Agua** | Dino-dots 1 | Los más veloces, con buen ataque y buena defensa especial. | `#3E8CC9` |
| 4 | **Planta** | Dino-dots 1 | Tranquilos, versátiles entre aguantar y atacar. | `#5DA33B` |
| 5 | **Tierra** | Dino-dots 1 (cambia, sección 4) | La megafauna y los que se hicieron fuertes bajo la ceniza. | `#B8864B` |
| 6 | **Hielo** | Nuevo | Los que sobrevivieron al invierno volcánico. | `#8FD3E0` |
| 7 | **Eléctrico** | Nuevo | Los rayos de las tormentas de ceniza. | `#F2C230` |
| 8 | **Volador** | Nuevo | Los dueños del cielo. | `#9AA8E8` |
| 9 | **Lucha** | Nuevo | Dinos que aprendieron a pelear junto a los humanos. | `#B4443A` |
| 10 | **Hierro** | Nuevo | Placas y garras endurecidas con los minerales de la lava. | `#8E9AA6` |
| 11 | **Dragón** | Nuevo | Los más poderosos y antiguos. | `#5A3FA0` |

---

## 2. Tabla de efectividad ✅ (tipo del ataque → tipo del dino que lo recibe)

**Cómo se lee:** la fila es el tipo del **ataque** y la columna es el tipo del **dino que lo recibe**. Normal solo aparece como ataque (no hay dinos de tipo Normal).

- **×2** = muy eficaz
- **×½** = poco eficaz
- **×0** = no le afecta (inmune)
- **·** = normal (×1)

| Ataque ↓ / Recibe → | Fuego | Agua | Planta | Eléctrico | Hielo | Lucha | Tierra | Volador | Dragón | Hierro |
|---|---|---|---|---|---|---|---|---|---|---|
| **Normal** | · | · | · | · | · | · | · | · | · | ×½ |
| **Fuego** | ×½ | ×½ | ×2 | · | ×2 | · | · | · | ×½ | ×2 |
| **Agua** | ×2 | ×½ | ×½ | · | · | · | ×2 | · | ×½ | · |
| **Planta** | ×½ | ×2 | ×½ | · | · | · | ×2 | ×½ | ×½ | ×½ |
| **Eléctrico** | · | ×2 | ×½ | ×½ | · | · | **×0** | ×2 | ×½ | · |
| **Hielo** | ×½ | ×½ | ×2 | · | ×½ | · | ×2 | ×2 | ×2 | ×½ |
| **Lucha** | · | · | · | · | ×2 | · | · | ×½ | · | ×2 |
| **Tierra** | ×2 | · | ×½ | ×2 | · | · | · | **×0** | · | ×2 |
| **Volador** | · | · | ×2 | ×½ | · | ×2 | · | · | · | ×½ |
| **Dragón** | · | · | · | · | · | · | · | · | ×2 | ×½ |
| **Hierro** | ×½ | ×½ | · | ×½ | ×2 | · | · | · | · | ×½ |

### 2.1 Resumen por tipo (cuando el dino defiende)

| Tipo del dino | Débil a (×2) | Resiste (×½) | Inmune (×0) |
|---|---|---|---|
| Fuego | Agua, Tierra | Fuego, Planta, Hielo, Hierro | — |
| Agua | Planta, Eléctrico | Fuego, Agua, Hielo, Hierro | — |
| Planta | Fuego, Hielo, Volador | Agua, Planta, Eléctrico, Tierra | — |
| Eléctrico | Tierra | Eléctrico, Volador, Hierro | — |
| Hielo | Fuego, Lucha, Hierro | Hielo | — |
| Lucha | Volador | — | — |
| Tierra | Agua, Planta, Hielo | — | Eléctrico |
| Volador | Eléctrico, Hielo | Planta, Lucha | Tierra |
| Dragón | Hielo, Dragón | Fuego, Agua, Planta, Eléctrico | — |
| Hierro | Fuego, Lucha, Tierra | Normal, Planta, Hielo, Volador, Dragón, Hierro | — |

### 2.2 Qué cambia respecto a Dino-dots 1
| Antes (Dino-dots 1) | Ahora |
|---|---|
| Muy eficaz ×1.5 y poco eficaz ×0.75 | Muy eficaz **×2** y poco eficaz **×½**, como en Pokémon ✅ (confirmado por el autor). Con tipos combinados, así un ×2 y un ×½ se anulan y dan ×1 exacto. Con ×1.5 y ×0.75 darían ×1.125. |
| Fuego contra Fuego ×1, y lo mismo Agua y Planta | Cada uno **se resiste a sí mismo** (×½) |
| Tierra solo era fuerte contra Tierra (×1.25) | Tierra cambia por completo (sección 4) |
| No había inmunidades | **Eléctrico no afecta a Tierra** y **Tierra no afecta a Volador** |
| Normal ×0.8 contra Tierra (en el documento de diseño) | Normal es neutro contra todo, salvo **×½ contra Hierro**. Sigue siendo solo un tipo de ataque |

---

## 3. Tipos combinados ✅ (como en Pokémon)

Un dino puede tener **uno o dos tipos**. El orden no importa: Agua/Tierra es lo mismo que Tierra/Agua.

### 3.1 Cómo se calcula
Si el dino que recibe el ataque tiene dos tipos, **se multiplican los dos valores** de la tabla:

`efectividad = tabla[tipo del ataque][tipo 1] × tabla[tipo del ataque][tipo 2]`

| Resultado | Cuándo pasa | Mensaje en combate 🟡 |
|---|---|---|
| **×4** | Los dos tipos son débiles al ataque | "¡Es muy eficaz!" |
| **×2** | Uno débil y el otro normal | "¡Es muy eficaz!" |
| **×1** | Los dos normales, o uno débil y el otro resiste | (sin mensaje) |
| **×½** | Uno resiste y el otro normal | "No es muy eficaz…" |
| **×¼** | Los dos resisten | "No es muy eficaz…" |
| **×0** | Basta con que **uno** de los dos sea inmune | "No afecta a TRICE rival…" |

### 3.2 Ejemplos
| Dino (tipos) | Ataque | Cuenta | Resultado |
|---|---|---|---|
| Planta / Hierro | Fuego | ×2 × ×2 | **×4** |
| Agua / Tierra | Planta | ×2 × ×2 | **×4** |
| Agua / Tierra | Eléctrico | ×2 × ×0 | **×0** (la Tierra lo protege) |
| Tierra / Volador | Agua | ×2 × · | **×2** |
| Tierra / Volador | Tierra | · × ×0 | **×0** |
| Fuego / Dragón | Agua | ×½ × ×½ | **×¼** |
| Fuego / Volador | Hielo | ×½ × ×2 | **×1** (se anulan) |
| Hielo / Dragón | Lucha | ×2 × · | **×2** |

### 3.3 Reglas de los tipos combinados (copiadas de Pokémon)
- **Los ataques que no hacen daño** (Meneo, Salto ágil, Grito dragón…) no miran la tabla: siempre funcionan. 🟡
- **Inmunidad a estados por tipo** 🟡: un dino de **Fuego** no puede quedar quemado. Si se crean estados nuevos, el tipo relacionado también es inmune (🟡 Hielo no se congela y Hierro no se envenena; ver `Diseñoataques.md`).
- **Sin bonificación por mismo tipo** ✅: en Pokémon, un ataque del mismo tipo que el dino que lo usa hace ×1.5 de daño. En Dino-dots 2 **no**: el daño no depende del tipo del dino que ataca, igual que en Dino-dots 1 (confirmado por el autor).

---

## 4. El nuevo tipo Tierra ✅/🟡

En Dino-dots 1, Tierra era una rama aparte (los mamíferos de la megafauna): neutro con todos y fuerte solo contra sí mismo (×1.25). **Ahora funciona como el tipo Tierra de Pokémon:**

| Cuando ataca | Cuando defiende |
|---|---|
| Muy eficaz contra **Fuego, Eléctrico y Hierro** | Débil a **Agua, Planta y Hielo** |
| Poco eficaz contra **Planta** | **Inmune a Eléctrico** |
| **No afecta a Volador** | — |
| Ya no es fuerte contra Tierra | — |

✅ SaberBeast, Mamuthus y Arctodus son **dinos normales** (autor, 2026-12-07). En su forma base siguen siendo solo Tierra, con debilidad a Agua, Planta y Hielo. Al evolucionar reciben un segundo tipo: **Meganflow** es Tierra/Fuego, **Tundruthus** es Tierra/Hielo y **Angusurus** es Tierra/Lucha.

🟡 Tierra conserva su estadística de ataque de Dino-dots 1, `(Atq + AtqE) / 2` (sección 5).

---

## 5. Con qué estadística pega cada tipo 🟡

En Dino-dots 1, cada tipo atacaba con una estadística distinta. Se mantienen las de los tipos originales y se proponen las de los nuevos, con la misma idea:

| Tipo del ataque | Ataque efectivo (A) | Defensa que usa (D) | Por qué 🟡 |
|---|---|---|---|
| Normal | Atq | Def | Dino-dots 1 ✅ |
| Fuego | AtqE | DefE | Dino-dots 1 ✅ |
| Agua | (Atq + 0.25·Vel) / 1.25 | Def | Dino-dots 1 ✅ |
| Planta | (Atq + 0.5·PS) / 1.5 | Def | Dino-dots 1 ✅ |
| Tierra | (Atq + AtqE) / 2 | (Def + DefE) / 2 | Dino-dots 1 ✅ |
| **Hielo** | (Atq + AtqE) / 2 | (Def + DefE) / 2 | Casi todos los dinos de Hielo son físicos (Glacitaurus, Tundruthus, Shastatitan, Lambeaurorus): así sus ataques de Hielo no se quedan cortos. Cambiado en la revisión del 2026-12-07 |
| **Eléctrico** | (AtqE + 0.25·Vel) / 1.25 | DefE | Rápido, como el agua pero especial |
| **Volador** | (Atq + 0.5·Vel) / 1.5 | Def | Golpes en picada: lo ayuda la velocidad |
| **Lucha** | Atq | Def | Fuerza pura |
| **Hierro** | (Atq + 0.5·Def) / 1.5 | Def | Golpea con su propio blindaje |
| **Dragón** | (Atq + AtqE) / 2 | (Def + DefE) / 2 | Fuerza total, como la Tierra |

> Las divisiones (entre 1.25, 1.5 o 2) son el ajuste de Dino-dots 1 para que ningún tipo pegue más fuerte solo por sumar estadísticas.

---

## 6. Pendiente 🔴
- [x] ~~Confirmar ×2 / ×½ / ×0 en vez de ×1.5 / ×0.75~~ **×2 y ×½**, como en Pokémon. Autor, 2026-12-07.
- [x] ~~¿Se añade la bonificación por mismo tipo?~~ **No.** Autor, 2026-12-07.
- [x] ~~¿Puede un dino ser de tipo Normal?~~ **No**: Normal solo existe para los ataques. Autor, 2026-12-07.
- [ ] Estadísticas de los tipos nuevos (sección 5).
- [x] ~~Segundo tipo de los dinos de Tierra de Dino-dots 1~~ Lo reciben al evolucionar (sección 4). Autor, 2026-12-07.
- [x] ~~¿Estados nuevos?~~ **Congelado** y **envenenado** (autor, 2026-12-07). Detalle en `Diseñoataques.md`.
- [ ] Revisar el balance: con ×4 un ataque puede derribar a un dino de un golpe, y Dino-dots 1 cuidaba que eso no pasara.
