-- Esquema de Explora Oaxaca para una base MySQL existente en Railway.
-- Ejecutar sobre la base indicada por MYSQLDATABASE (normalmente railway),
-- usando el usuario MYSQLUSER. No crea ni selecciona una base nueva.
-- Para la instalación local sigue usando schema.sql.

CREATE TABLE IF NOT EXISTS destinos (
  id VARCHAR(100) NOT NULL,
  nombre VARCHAR(150) NOT NULL,
  municipio VARCHAR(150) NOT NULL,
  ubicacion VARCHAR(150) NOT NULL,
  categoria VARCHAR(100) NOT NULL,
  descripcion TEXT NOT NULL,
  historia TEXT NOT NULL,
  actividades JSON NOT NULL,
  recomendaciones JSON NOT NULL,
  imagen VARCHAR(2048) NOT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_destinos_nombre (nombre),
  INDEX idx_destinos_categoria (categoria)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS resenas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  destino_id VARCHAR(100) NOT NULL,
  nombre VARCHAR(100) NOT NULL,
  comentario TEXT NOT NULL,
  calificacion TINYINT UNSIGNED NOT NULL,
  creada_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_resenas_destino (destino_id),
  CONSTRAINT fk_resenas_destinos
    FOREIGN KEY (destino_id)
    REFERENCES destinos (id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT chk_resenas_calificacion
    CHECK (calificacion BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Datos iniciales tomados de assets/data/destinos.json.
-- INSERT IGNORE permite volver a ejecutar el script sin duplicar los IDs.
INSERT IGNORE INTO destinos (
  id, nombre, municipio, ubicacion, categoria, descripcion, historia,
  actividades, recomendaciones, imagen
) VALUES
(
  'hierve-el-agua',
  'Hierve el Agua',
  'San Lorenzo Albarradas',
  'Oaxaca',
  'Formación natural',
  'Formaciones naturales de agua mineral y vistas panorámicas de las montañas.',
  'Hierve el Agua es un sitio natural de Oaxaca conocido por sus formaciones rocosas que semejan cascadas petrificadas. Estas estructuras se originaron por la acumulación de minerales depositados por el agua de manantiales a lo largo del tiempo.',
  JSON_ARRAY(
    'Observar las cascadas petrificadas y las formaciones geológicas.',
    'Contemplar el paisaje montañoso.',
    'Visitar las pozas naturales, respetando las indicaciones del sitio.'
  ),
  JSON_ARRAY(
    'Llevar agua potable, protector solar y sombrero.',
    'Usar calzado cómodo y adecuado para caminar.',
    'Respetar las áreas señalizadas y las indicaciones locales.'
  ),
  'https://traveltooaxaca.com/wp-content/uploads/2022/06/hierve-el-agua-FEAURED.jpg'
),
(
  'monte-alban',
  'Monte Albán',
  'Oaxaca de Juárez',
  'Oaxaca',
  'Zona arqueológica',
  'Zona arqueológica zapoteca con plazas, pirámides y una gran riqueza histórica.',
  'Monte Albán fue una de las principales ciudades de la antigua civilización zapoteca y tuvo un papel importante en la historia de los Valles Centrales de Oaxaca. Su zona arqueológica conserva plazas, plataformas y edificios prehispánicos que permiten conocer parte de la historia de sus antiguos habitantes.',
  JSON_ARRAY(
    'Recorrer las estructuras arqueológicas abiertas al público.',
    'Observar la Plaza Principal y la arquitectura prehispánica.',
    'Conocer la historia y el legado de la cultura zapoteca.'
  ),
  JSON_ARRAY(
    'Llevar agua, sombrero y protector solar.',
    'Usar calzado cómodo para caminar por el recinto.',
    'Respetar las estructuras arqueológicas y las restricciones de acceso.'
  ),
  'https://th.bing.com/th/id/R.b62b88900421075d3fe6feb517f09bb5?rik=pjqhMGQtd%2bo5oQ&riu=http%3a%2f%2fwww.thehistoryhub.com%2fwp-content%2fuploads%2f2015%2f02%2fMonte-Alban-Pictures.jpg&ehk=QvWDe2FrmHLQ%2fGltSwQP8P1Nbt6Ag8uxRNzjTb0S8RY%3d&risl=&pid=ImgRaw&r=0'
),
(
  'santo-domingo',
  'Santo Domingo de Guzmán',
  'Oaxaca de Juárez',
  'Oaxaca',
  'Templo histórico',
  'Templo histórico destacado por su arquitectura y ornamentación.',
  'El templo de Santo Domingo de Guzmán forma parte del patrimonio histórico de la ciudad de Oaxaca y está vinculado a la presencia de la orden dominicana. Es reconocido por su arquitectura barroca y su ornamentación. El antiguo conjunto conventual alberga el Museo de las Culturas de Oaxaca.',
  JSON_ARRAY(
    'Admirar la arquitectura y la ornamentación del templo.',
    'Conocer el entorno histórico del conjunto conventual.',
    'Visitar el Museo de las Culturas de Oaxaca cuando esté abierto al público.'
  ),
  JSON_ARRAY(
    'Consultar los horarios de visita antes de acudir.',
    'Respetar las actividades religiosas y las indicaciones del recinto.',
    'Mantener una conducta respetuosa durante la visita.'
  ),
  'https://tzmedia.b-cdn.net/media/images/mx/place/max/afb48af5594be5bbbea7ec17c9746b3a.jpg?1582270511'
);

-- Comprobación rápida de la carga inicial.
SELECT id, nombre, municipio, categoria FROM destinos ORDER BY nombre;
SELECT COUNT(*) AS total_destinos FROM destinos;
SELECT COUNT(*) AS total_resenas FROM resenas;
