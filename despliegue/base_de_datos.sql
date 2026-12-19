-- Dino-dots: base de datos (PostgreSQL 13 o más nuevo). Se ejecuta una sola vez, en una base vacía.
BEGIN;

-- Catálogo fijo: el id de cada dino (1–15 de Dino-dots 1, 16–63 nuevos de Dino-dots 2).
CREATE TABLE dinos (
	id_dino  SMALLINT PRIMARY KEY,
	dino     VARCHAR(20) NOT NULL UNIQUE,
	tipo     VARCHAR(10) NOT NULL,
	-- Dino-dots 2: el segundo tipo de los tipos combinados.
	tipo_secundario VARCHAR(10)
);

INSERT INTO dinos (id_dino, dino, tipo, tipo_secundario) VALUES
	(1, 'T-Rey', 'Fuego', NULL),
	(2, 'T-Doom', 'Fuego', 'Hierro'),
	(3, 'Trice', 'Planta', NULL),
	(4, 'Styleaf', 'Planta', 'Lucha'),
	(5, 'Mozza', 'Agua', NULL),
	(6, 'Deprax', 'Agua', 'Lucha'),
	(7, 'Veloraz', 'Fuego', NULL),
	(8, 'Uthabite', 'Fuego', 'Eléctrico'),
	(9, 'Carnivex', 'Fuego', NULL),
	(10, 'Carnopress', 'Fuego', 'Tierra'),
	(11, 'Dracobeast', 'Fuego', NULL),
	(12, 'Pyrobeast', 'Fuego', 'Dragón'),
	(13, 'Ictiorey', 'Agua', NULL),
	(14, 'Shastatitan', 'Agua', 'Hielo'),
	(15, 'Dunkletipus', 'Agua', NULL),
	(16, 'Xiphaudax', 'Agua', 'Hierro'),
	(17, 'Spirokraken', 'Agua', NULL),
	(18, 'Gigactopus', 'Agua', 'Eléctrico'),
	(19, 'Parasiphon', 'Planta', NULL),
	(20, 'Lambeaurorus', 'Planta', 'Hielo'),
	(21, 'Brontopress', 'Planta', NULL),
	(22, 'Diploquake', 'Planta', 'Tierra'),
	(23, 'Estegostrius', 'Planta', NULL),
	(24, 'Mirambique', 'Planta', 'Eléctrico'),
	(25, 'Saberbeast', 'Tierra', NULL),
	(26, 'Meganflow', 'Tierra', 'Eléctrico'),
	(27, 'Mamuthus', 'Tierra', NULL),
	(28, 'Tundruthus', 'Tierra', 'Hielo'),
	(29, 'Arctodus', 'Tierra', NULL),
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
	(45, 'Truenolobo', 'Eléctrico', 'Lucha'),
	(46, 'Aenoborus', 'Eléctrico', 'Hielo'),
	(47, 'Manglespino', 'Planta', 'Agua'),
	(48, 'Deltaspino', 'Agua', 'Tierra'),
	(49, 'Ferroboa', 'Planta', 'Hierro'),
	(50, 'Tormentoboa', 'Eléctrico', 'Hierro'),
	(51, 'Komodo', 'Planta', 'Hierro'),
	(52, 'Megalania', 'Planta', 'Dragón'),
	(53, 'Beipiaosaurus', 'Eléctrico', NULL),
	(54, 'Therizinosaurus', 'Eléctrico', 'Dragón'),
	(55, 'Jabalodon', 'Fuego', 'Planta'),
	(56, 'Entherror', 'Fuego', 'Lucha'),
	(57, 'Wakaleo', 'Dragón', NULL),
	(58, 'Thylacoleo', 'Dragón', 'Lucha'),
	(59, 'Yutyrano', 'Dragón', 'Hielo'),
	(60, 'Lavasuchus', 'Fuego', 'Tierra'),
	(61, 'Silvatherium', 'Planta', NULL),
	(62, 'Gigantopitlán', 'Lucha', NULL),
	(63, 'Elasmodraco', 'Dragón', 'Agua');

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
