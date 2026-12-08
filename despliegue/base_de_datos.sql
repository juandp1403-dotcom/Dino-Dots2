-- Dino-dots: base de datos (PostgreSQL 13 o más nuevo). Se ejecuta una sola vez, en una base vacía.
BEGIN;

-- Catálogo fijo: el id de cada dino (1–15 de Dino-dots 1, 16–55 nuevos de Dino-dots 2).
CREATE TABLE dinos (
	id_dino  SMALLINT PRIMARY KEY,
	dino     VARCHAR(20) NOT NULL UNIQUE,
	tipo     VARCHAR(10) NOT NULL,
	-- Dino-dots 2: el segundo tipo de los tipos combinados.
	tipo_secundario VARCHAR(10)
);

INSERT INTO dinos (id_dino, dino, tipo, tipo_secundario) VALUES
	(1, 'T-Rey', 'Fuego', NULL),
	(2, 'Trice', 'Planta', NULL),
	(3, 'Mozza', 'Agua', NULL),
	(4, 'Veloraz', 'Fuego', NULL),
	(5, 'Carnivex', 'Fuego', NULL),
	(6, 'Dracobeast', 'Fuego', NULL),
	(7, 'Ictiorey', 'Agua', NULL),
	(8, 'Dunkletipus', 'Agua', NULL),
	(9, 'Spirokraken', 'Agua', NULL),
	(10, 'Parasiphon', 'Planta', NULL),
	(11, 'Brontopress', 'Planta', NULL),
	(12, 'Estegostrius', 'Planta', NULL),
	(13, 'Saberbeast', 'Tierra', NULL),
	(14, 'Mamuthus', 'Tierra', NULL),
	(15, 'Arctodus', 'Tierra', NULL),
	(16, 'T-Doom', 'Fuego', 'Hierro'),
	(17, 'Uthabite', 'Fuego', 'Eléctrico'),
	(18, 'Carnopress', 'Fuego', 'Tierra'),
	(19, 'Pyrobeast', 'Fuego', 'Dragón'),
	(20, 'Deprax', 'Agua', 'Lucha'),
	(21, 'Shastatitan', 'Agua', 'Hielo'),
	(22, 'Xiphaudax', 'Agua', 'Hierro'),
	(23, 'Gigactopus', 'Agua', 'Eléctrico'),
	(24, 'Styleaf', 'Planta', 'Lucha'),
	(25, 'Lambeaurorus', 'Planta', 'Hielo'),
	(26, 'Diploquake', 'Planta', 'Tierra'),
	(27, 'Mirambique', 'Planta', 'Eléctrico'),
	(28, 'Meganflow', 'Tierra', 'Fuego'),
	(29, 'Tundruthus', 'Tierra', 'Hielo'),
	(30, 'Angusurus', 'Tierra', 'Lucha'),
	(31, 'Pterocatcher', 'Volador', NULL),
	(32, 'Quetzalodon', 'Volador', 'Agua'),
	(33, 'Phorusrhacos', 'Volador', 'Lucha'),
	(34, 'Titanis', 'Volador', 'Tierra'),
	(35, 'Hieratorei', 'Volador', NULL),
	(36, 'Argelenken', 'Volador', 'Hierro'),
	(37, 'Voltardilla', 'Eléctrico', NULL),
	(38, 'Fulgopetauro', 'Eléctrico', 'Volador'),
	(39, 'Criolophus', 'Hielo', NULL),
	(40, 'Glacitaurus', 'Hielo', 'Lucha'),
	(41, 'Pachydomo', 'Lucha', NULL),
	(42, 'Stygiferro', 'Lucha', 'Hierro'),
	(43, 'Minmetal', 'Hierro', NULL),
	(44, 'Ankylomaza', 'Hierro', 'Tierra'),
	(45, 'Elasmodraco', 'Dragón', 'Agua'),
	(46, 'Truenolobo', 'Eléctrico', 'Lucha'),
	(47, 'Aenoborus', 'Eléctrico', 'Hielo'),
	(48, 'Manglespino', 'Planta', 'Agua'),
	(49, 'Deltaspino', 'Agua', 'Tierra'),
	(50, 'Ferroboa', 'Planta', 'Hierro'),
	(51, 'Tormentoboa', 'Eléctrico', 'Hierro'),
	(52, 'Yutyrano', 'Dragón', 'Hielo'),
	(53, 'Lavasuchus', 'Fuego', 'Tierra'),
	(54, 'Silvatherium', 'Planta', NULL),
	(55, 'Gigantopitlán', 'Lucha', NULL);

-- Los dinos que lleva cada jugador, en orden (hasta 6 en Dino-dots 2).
CREATE TABLE equipo (
	id_dinos  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	dino_1    SMALLINT REFERENCES dinos,
	dino_2    SMALLINT REFERENCES dinos,
	dino_3    SMALLINT REFERENCES dinos,
	dino_4    SMALLINT REFERENCES dinos,
	dino_5    SMALLINT REFERENCES dinos,
	dino_6    SMALLINT REFERENCES dinos
);
-- Una base creada antes de Dino-dots 2 se pone al día con:
--   ALTER TABLE equipo ADD COLUMN IF NOT EXISTS dino_6 SMALLINT REFERENCES dinos;

CREATE TABLE mochila (
	id_mochila   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	pocion       INTEGER NOT NULL DEFAULT 0 CHECK (pocion >= 0),
	hierba_med   INTEGER NOT NULL DEFAULT 0 CHECK (hierba_med >= 0),
	superpocion  INTEGER NOT NULL DEFAULT 0 CHECK (superpocion >= 0),
	dinero       INTEGER NOT NULL DEFAULT 0 CHECK (dinero >= 0)
);

CREATE TABLE jugador (
	id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre      VARCHAR(8) NOT NULL,
	escenario   VARCHAR(40) NOT NULL,               -- por ejemplo: 2 Jefe Rosendo
	id_dinos    INTEGER NOT NULL UNIQUE REFERENCES equipo,
	id_mochila  INTEGER NOT NULL UNIQUE REFERENCES mochila,
	-- Clave secreta de la partida: evita que otro jugador con el mismo nombre la abra o la pise.
	codigo      UUID NOT NULL UNIQUE DEFAULT gen_random_uuid(),
	-- Lo que hace falta para seguir igual: a quién venció, dónde está, la vida y las estadísticas de sus dinos.
	avance      JSONB NOT NULL DEFAULT '{}',
	guardado    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMIT;
