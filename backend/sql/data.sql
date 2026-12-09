-- =====================================================================
--  GameCatalog - datos del catalogo (exportado con: manage.py exportar_catalogo)
--  Compatible con MySQL / MariaDB (phpMyAdmin) y SQLite.
--
--  COMO USARLO
--   1) python manage.py migrate        (crea las tablas)
--   2) Importar este archivo en phpMyAdmin (codificacion utf-8)
--   3) python manage.py createsuperuser   (crea tu usuario administrador)
--
--  Es re-ejecutable: al comienzo BORRA el contenido de las tablas del catalogo
--  y lo vuelve a cargar. No toca a los usuarios.
--
--  COMO AGREGAR UN JUEGO: copia un bloque "-- JUEGO: ..." completo y cambia los textos.
--  Se enlazan por NOMBRE, no hace falta saber ningun id.
--    Multiplataforma      -> 3 o mas dispositivos
--    Exclusivo de consola -> consolas de UNA sola marca (+ PC opcional)
--    Exclusivo total      -> exactamente 1 dispositivo
-- =====================================================================

-- ---- Limpieza (orden: primero tablas intermedias) ----
DELETE FROM videojuegos_videojuego_dispositivos;
DELETE FROM videojuegos_videojuego_distribuciones;
DELETE FROM videojuegos_videojuego_servicios;
DELETE FROM videojuegos_videojuego;
DELETE FROM videojuegos_dispositivo;
DELETE FROM videojuegos_distribucion;
DELETE FROM videojuegos_servicio;
DELETE FROM videojuegos_disponibilidad;

-- ---- Disponibilidades ----
INSERT INTO videojuegos_disponibilidad (nombre, descripcion) VALUES ('Multiplataforma', 'Publicado en casi todos los dispositivos disponibles.');
INSERT INTO videojuegos_disponibilidad (nombre, descripcion) VALUES ('Exclusivo de consola', 'Sale en una sola marca de consola + PC.');
INSERT INTO videojuegos_disponibilidad (nombre, descripcion) VALUES ('Exclusivo total', 'Disponible únicamente en una plataforma específica.');

-- ---- Dispositivos (hardware) ----
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('PlayStation 5', 'consola', 'Sony');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Xbox Series X', 'consola', 'Microsoft');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Nintendo Switch', 'consola', 'Nintendo');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Windows', 'pc', 'Microsoft');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('macOS', 'pc', 'Apple');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Linux', 'pc', '');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Steam Deck', 'portatil', 'Valve');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('ROG Ally', 'portatil', 'Asus');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Nintendo Switch Lite', 'portatil', 'Nintendo');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Android', 'movil', 'Google');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('iOS', 'movil', 'Apple');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Meta Quest', 'vr', 'Meta');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('PlayStation VR2', 'vr', 'Sony');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Valve Index', 'vr', 'Valve');
INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ('Legion Go', 'portatil', 'Lenovo');

-- ---- Distribucion digital (tiendas) ----
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Steam', 'pc');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Epic Games Store', 'pc');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('GOG', 'pc');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Xbox App', 'pc');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('EA App', 'pc');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Battle.net', 'pc');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('PlayStation Store', 'consola');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Microsoft Store', 'consola');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Nintendo eShop', 'consola');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('Google Play Store', 'movil');
INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ('App Store', 'movil');

-- ---- Servicios y nube ----
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('Xbox Game Pass', 'suscripcion');
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('PS Plus', 'suscripcion');
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('Nintendo Switch Online', 'suscripcion');
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('Apple Arcade', 'suscripcion');
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('Xbox Cloud Gaming', 'nube');
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('NVIDIA GeForce Now', 'nube');
INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ('Amazon Luna', 'nube');

-- ---- Videojuegos ----

-- JUEGO: Elden Ring
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Elden Ring', 'RPG de acción de mundo abierto creado por FromSoftware y George R. R. Martin.', 'videojuegos/EldenRing.png', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Windows', 'Steam Deck', 'ROG Ally', 'Legion Go') WHERE v.nombre = 'Elden Ring';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'PlayStation Store', 'Microsoft Store') WHERE v.nombre = 'Elden Ring';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('NVIDIA GeForce Now') WHERE v.nombre = 'Elden Ring';

-- JUEGO: Minecraft
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Minecraft', 'Construye, explora y sobrevive en un mundo infinito de bloques.', 'videojuegos/Minecraft.avif', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'macOS', 'Linux', 'Nintendo Switch Lite', 'Android', 'iOS') WHERE v.nombre = 'Minecraft';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('PlayStation Store', 'Microsoft Store', 'Nintendo eShop', 'Google Play Store', 'App Store') WHERE v.nombre = 'Minecraft';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass') WHERE v.nombre = 'Minecraft';

-- JUEGO: Fortnite
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Fortnite', 'Battle royale gratuito con construcción, eventos en vivo y modos creativos.', 'videojuegos/Fornite.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'Android') WHERE v.nombre = 'Fortnite';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Epic Games Store', 'PlayStation Store', 'Microsoft Store', 'Nintendo eShop', 'Google Play Store') WHERE v.nombre = 'Fortnite';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Cloud Gaming', 'NVIDIA GeForce Now', 'Amazon Luna') WHERE v.nombre = 'Fortnite';

-- JUEGO: Beat Saber
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Beat Saber', 'Juego de ritmo en realidad virtual: corta bloques al compás de la música.', 'videojuegos/BeatSaber.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Windows', 'Meta Quest', 'PlayStation VR2', 'Valve Index') WHERE v.nombre = 'Beat Saber';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'PlayStation Store') WHERE v.nombre = 'Beat Saber';

-- JUEGO: Stardew Valley
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Stardew Valley', 'Deja la ciudad, hereda una granja y empieza una nueva vida.', 'videojuegos/Stardew.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'macOS', 'Linux', 'Steam Deck', 'ROG Ally', 'Nintendo Switch Lite', 'Android', 'iOS') WHERE v.nombre = 'Stardew Valley';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'GOG', 'Nintendo eShop', 'Google Play Store', 'App Store') WHERE v.nombre = 'Stardew Valley';

-- JUEGO: Cyberpunk 2077
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Cyberpunk 2077', 'RPG de mundo abierto en Night City, una metrópolis obsesionada con el poder y la tecnología.', 'videojuegos/CyberPunk2077.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Windows', 'Steam Deck', 'ROG Ally', 'Legion Go') WHERE v.nombre = 'Cyberpunk 2077';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Epic Games Store', 'GOG', 'PlayStation Store', 'Microsoft Store') WHERE v.nombre = 'Cyberpunk 2077';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('NVIDIA GeForce Now') WHERE v.nombre = 'Cyberpunk 2077';

-- JUEGO: Hades
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Hades', 'Roguelike de acción donde escapas del inframundo griego como el príncipe Zagreo.', 'videojuegos/Hades.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'macOS', 'Steam Deck', 'Nintendo Switch Lite', 'iOS', 'Legion Go') WHERE v.nombre = 'Hades';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Epic Games Store', 'PlayStation Store', 'Microsoft Store', 'Nintendo eShop', 'App Store') WHERE v.nombre = 'Hades';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass') WHERE v.nombre = 'Hades';

-- JUEGO: Genshin Impact
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Genshin Impact', 'RPG de acción gratuito en el vasto mundo de Teyvat, con exploración y personajes elementales.', 'videojuegos/genshin_impact.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Windows', 'Android', 'iOS') WHERE v.nombre = 'Genshin Impact';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Epic Games Store', 'PlayStation Store', 'Google Play Store', 'App Store') WHERE v.nombre = 'Genshin Impact';

-- JUEGO: Call of Duty: Modern Warfare III
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Call of Duty: Modern Warfare III', 'Shooter en primera persona con campaña, multijugador y modo Zombis.', 'videojuegos/CodMW3.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Windows') WHERE v.nombre = 'Call of Duty: Modern Warfare III';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Battle.net', 'PlayStation Store', 'Microsoft Store') WHERE v.nombre = 'Call of Duty: Modern Warfare III';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass', 'Xbox Cloud Gaming') WHERE v.nombre = 'Call of Duty: Modern Warfare III';

-- JUEGO: EA Sports FC 25
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'EA Sports FC 25', 'Simulador de fútbol con ligas y clubes oficiales, y el modo Ultimate Team.', 'videojuegos/FC25.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows') WHERE v.nombre = 'EA Sports FC 25';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'EA App', 'PlayStation Store', 'Microsoft Store', 'Nintendo eShop') WHERE v.nombre = 'EA Sports FC 25';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Amazon Luna') WHERE v.nombre = 'EA Sports FC 25';

-- JUEGO: Hollow Knight
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Hollow Knight', 'Metroidvania de dibujo a mano: explora el reino subterráneo de Hallownest.', 'videojuegos/Hollow_Knight.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'macOS', 'Linux', 'Nintendo Switch Lite') WHERE v.nombre = 'Hollow Knight';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'GOG', 'PlayStation Store', 'Microsoft Store', 'Nintendo eShop') WHERE v.nombre = 'Hollow Knight';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass') WHERE v.nombre = 'Hollow Knight';

-- JUEGO: Half-Life: Alyx
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Half-Life: Alyx', 'Shooter de realidad virtual ambientado en el universo de Half-Life.', 'videojuegos/HL_alyx.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Windows', 'Meta Quest', 'Valve Index') WHERE v.nombre = 'Half-Life: Alyx';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam') WHERE v.nombre = 'Half-Life: Alyx';

-- JUEGO: Dead Cells
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Dead Cells', 'Roguelite de acción y plataformas con combate rápido y mapas que cambian en cada partida.', 'videojuegos/DeadCells.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'macOS', 'Linux', 'Steam Deck', 'ROG Ally', 'Nintendo Switch Lite', 'Android', 'iOS', 'Legion Go') WHERE v.nombre = 'Dead Cells';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'GOG', 'Nintendo eShop', 'Google Play Store', 'App Store') WHERE v.nombre = 'Dead Cells';

-- JUEGO: Diablo IV
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Diablo IV', 'RPG de acción oscuro y cooperativo en el mundo de Santuario.', 'videojuegos/Diablo4.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Windows') WHERE v.nombre = 'Diablo IV';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Battle.net', 'PlayStation Store', 'Microsoft Store') WHERE v.nombre = 'Diablo IV';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass') WHERE v.nombre = 'Diablo IV';

-- JUEGO: Apex Legends
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Apex Legends', 'Battle royale por escuadras con leyendas con habilidades únicas.', 'videojuegos/Apex.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Multiplataforma';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows') WHERE v.nombre = 'Apex Legends';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'EA App', 'PlayStation Store', 'Microsoft Store', 'Nintendo eShop') WHERE v.nombre = 'Apex Legends';

-- JUEGO: God of War
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'God of War', 'Kratos viaja junto a su hijo Atreus por los reinos de la mitología nórdica.', 'videojuegos/GodOfWar.avif', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Windows') WHERE v.nombre = 'God of War';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'PlayStation Store') WHERE v.nombre = 'God of War';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'God of War';

-- JUEGO: Marvel's Spider-Man Remastered
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Marvel''s Spider-Man Remastered', 'Peter Parker defiende Nueva York en una aventura de mundo abierto.', 'videojuegos/Spiderman.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Windows') WHERE v.nombre = 'Marvel''s Spider-Man Remastered';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Epic Games Store', 'PlayStation Store') WHERE v.nombre = 'Marvel''s Spider-Man Remastered';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'Marvel''s Spider-Man Remastered';

-- JUEGO: Horizon Zero Dawn
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Horizon Zero Dawn', 'Aloy cazadora explora un mundo postapocalíptico dominado por máquinas.', 'videojuegos/Horizon_ZD.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Windows') WHERE v.nombre = 'Horizon Zero Dawn';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Epic Games Store', 'PlayStation Store') WHERE v.nombre = 'Horizon Zero Dawn';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'Horizon Zero Dawn';

-- JUEGO: The Last of Us Part I
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'The Last of Us Part I', 'Joel y Ellie sobreviven a través de unos Estados Unidos devastados.', 'videojuegos/Tlastofus.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Windows') WHERE v.nombre = 'The Last of Us Part I';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'PlayStation Store') WHERE v.nombre = 'The Last of Us Part I';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'The Last of Us Part I';

-- JUEGO: Ratchet & Clank: Rift Apart
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Ratchet & Clank: Rift Apart', 'Aventura de plataformas y disparos que salta entre dimensiones.', 'videojuegos/RatchetClank.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5', 'Windows') WHERE v.nombre = 'Ratchet & Clank: Rift Apart';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Epic Games Store', 'PlayStation Store') WHERE v.nombre = 'Ratchet & Clank: Rift Apart';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'Ratchet & Clank: Rift Apart';

-- JUEGO: Halo Infinite
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Halo Infinite', 'El Jefe Maestro regresa en una campaña abierta y un multijugador gratuito.', 'videojuegos/Halo_infinite.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Xbox Series X', 'Windows') WHERE v.nombre = 'Halo Infinite';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Xbox App', 'Microsoft Store') WHERE v.nombre = 'Halo Infinite';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass', 'Xbox Cloud Gaming') WHERE v.nombre = 'Halo Infinite';

-- JUEGO: Forza Horizon 5
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Forza Horizon 5', 'Carreras de mundo abierto ambientadas en un vibrante México.', 'videojuegos/Forza5.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Xbox Series X', 'Windows') WHERE v.nombre = 'Forza Horizon 5';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Xbox App', 'Microsoft Store') WHERE v.nombre = 'Forza Horizon 5';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass', 'Xbox Cloud Gaming') WHERE v.nombre = 'Forza Horizon 5';

-- JUEGO: Gears 5
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Gears 5', 'Shooter en tercera persona con una campaña centrada en Kait Diaz.', 'videojuegos/gears5.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Xbox Series X', 'Windows') WHERE v.nombre = 'Gears 5';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Xbox App', 'Microsoft Store') WHERE v.nombre = 'Gears 5';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass', 'Xbox Cloud Gaming') WHERE v.nombre = 'Gears 5';

-- JUEGO: Starfield
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Starfield', 'RPG espacial de Bethesda: explora cientos de planetas en la galaxia.', 'videojuegos/Starfield.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo de consola';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Xbox Series X', 'Windows') WHERE v.nombre = 'Starfield';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Steam', 'Xbox App', 'Microsoft Store') WHERE v.nombre = 'Starfield';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Xbox Game Pass', 'Xbox Cloud Gaming', 'NVIDIA GeForce Now') WHERE v.nombre = 'Starfield';

-- JUEGO: The Legend of Zelda: Breath of the Wild
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'The Legend of Zelda: Breath of the Wild', 'Aventura de mundo abierto con total libertad para explorar Hyrule.', 'videojuegos/BOTW.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Nintendo Switch') WHERE v.nombre = 'The Legend of Zelda: Breath of the Wild';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Nintendo eShop') WHERE v.nombre = 'The Legend of Zelda: Breath of the Wild';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Nintendo Switch Online') WHERE v.nombre = 'The Legend of Zelda: Breath of the Wild';

-- JUEGO: Super Mario Odyssey
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Super Mario Odyssey', 'Mario recorre reinos sorprendentes junto a su sombrero Cappy.', 'videojuegos/MarioOddysey.avif', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Nintendo Switch') WHERE v.nombre = 'Super Mario Odyssey';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Nintendo eShop') WHERE v.nombre = 'Super Mario Odyssey';

-- JUEGO: Mario Kart 8 Deluxe
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Mario Kart 8 Deluxe', 'Carreras de karts con circuitos clásicos, objetos y modo multijugador local.', 'videojuegos/MarioKart8Deluxe.avif', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Nintendo Switch') WHERE v.nombre = 'Mario Kart 8 Deluxe';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Nintendo eShop') WHERE v.nombre = 'Mario Kart 8 Deluxe';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Nintendo Switch Online') WHERE v.nombre = 'Mario Kart 8 Deluxe';

-- JUEGO: Animal Crossing: New Horizons
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Animal Crossing: New Horizons', 'Construye tu isla paradisíaca y vive con vecinos animales a tu ritmo.', 'videojuegos/AnimalCrossing_zzqaFio.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Nintendo Switch') WHERE v.nombre = 'Animal Crossing: New Horizons';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Nintendo eShop') WHERE v.nombre = 'Animal Crossing: New Horizons';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Nintendo Switch Online') WHERE v.nombre = 'Animal Crossing: New Horizons';

-- JUEGO: Splatoon 3
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Splatoon 3', 'Shooter de equipos con tinta donde cubres el mapa de tu color.', 'videojuegos/Splatoon3.avif', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Nintendo Switch') WHERE v.nombre = 'Splatoon 3';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Nintendo eShop') WHERE v.nombre = 'Splatoon 3';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Nintendo Switch Online') WHERE v.nombre = 'Splatoon 3';

-- JUEGO: Metroid Dread
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Metroid Dread', 'Samus Aran enfrenta a los robots EMMI en una aventura de acción y exploración 2D.', 'videojuegos/Metroid.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('Nintendo Switch') WHERE v.nombre = 'Metroid Dread';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('Nintendo eShop') WHERE v.nombre = 'Metroid Dread';

-- JUEGO: Bloodborne
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Bloodborne', 'Pesadilla gótica de acción y RPG en la ciudad maldita de Yharnam.', 'videojuegos/Bloodborne.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5') WHERE v.nombre = 'Bloodborne';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('PlayStation Store') WHERE v.nombre = 'Bloodborne';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'Bloodborne';

-- JUEGO: Astro Bot
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Astro Bot', 'Plataformas muy creativas que celebran la historia de PlayStation.', 'videojuegos/AstroBot.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation 5') WHERE v.nombre = 'Astro Bot';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('PlayStation Store') WHERE v.nombre = 'Astro Bot';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'Astro Bot';

-- JUEGO: Horizon Call of the Mountain
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Horizon Call of the Mountain', 'Aventura de escalada y combate en realidad virtual en el mundo de Horizon.', 'videojuegos/Horizon.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('PlayStation VR2') WHERE v.nombre = 'Horizon Call of the Mountain';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('PlayStation Store') WHERE v.nombre = 'Horizon Call of the Mountain';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('PS Plus') WHERE v.nombre = 'Horizon Call of the Mountain';

-- JUEGO: Sneaky Sasquatch
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Sneaky Sasquatch', 'Un sasquatch travieso se cuela en un campamento y vive aventuras de sigilo.', 'videojuegos/Sneaky.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('iOS') WHERE v.nombre = 'Sneaky Sasquatch';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('App Store') WHERE v.nombre = 'Sneaky Sasquatch';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Apple Arcade') WHERE v.nombre = 'Sneaky Sasquatch';

-- JUEGO: Oceanhorn 2: Knights of the Lost Realm
INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)
SELECT 'Oceanhorn 2: Knights of the Lost Realm', 'Aventura de acción al estilo Zelda por islas y mazmorras llenas de secretos.', 'videojuegos/Ocean.jpg', id FROM videojuegos_disponibilidad WHERE nombre = 'Exclusivo total';
INSERT INTO videojuegos_videojuego_dispositivos (videojuego_id, dispositivo_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_dispositivo x ON x.nombre IN ('iOS') WHERE v.nombre = 'Oceanhorn 2: Knights of the Lost Realm';
INSERT INTO videojuegos_videojuego_distribuciones (videojuego_id, distribucion_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_distribucion x ON x.nombre IN ('App Store') WHERE v.nombre = 'Oceanhorn 2: Knights of the Lost Realm';
INSERT INTO videojuegos_videojuego_servicios (videojuego_id, servicio_id)
SELECT v.id, x.id FROM videojuegos_videojuego v JOIN videojuegos_servicio x ON x.nombre IN ('Apple Arcade') WHERE v.nombre = 'Oceanhorn 2: Knights of the Lost Realm';
