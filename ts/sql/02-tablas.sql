-- Base de datos y usuario de Node-RED (ejecutar como root)
CREATE DATABASE IF NOT EXISTS otitia
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE otitia;

-- Lecturas con columnas tipadas: escritura directa desde Node-RED
CREATE TABLE IF NOT EXISTS lecturas (
  id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  ts          DATETIME(3)   NOT NULL COMMENT 'Instante de la lectura, en UTC',
  zona        VARCHAR(32)   NOT NULL,
  dispositivo VARCHAR(32)   NOT NULL,
  magnitud    VARCHAR(32)   NOT NULL,
  valor       DECIMAL(8,2)  NOT NULL,
  unidad      VARCHAR(8)    NOT NULL,
  bateria     DECIMAL(4,1)  NULL COMMENT '%; NULL si el dispositivo no tiene batería',
  KEY idx_serie_ts (zona, dispositivo, magnitud, ts)
) ENGINE=InnoDB;

-- Capa bronce: el mensaje MQTT tal como llegó
CREATE TABLE IF NOT EXISTS bronce_mqtt (
  id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  recibido_en DATETIME(3)   NOT NULL DEFAULT (UTC_TIMESTAMP(3)) COMMENT 'Llegada al suscriptor, UTC',
  topic       VARCHAR(255)  NOT NULL,
  payload     JSON          NOT NULL,
  -- Columnas generadas a partir del topic: MySQL las calcula al insertar
  zona        VARCHAR(32) AS (SUBSTRING_INDEX(SUBSTRING_INDEX(topic, '/', 2), '/', -1)) STORED,
  dispositivo VARCHAR(32) AS (SUBSTRING_INDEX(SUBSTRING_INDEX(topic, '/', 3), '/', -1)) STORED,
  magnitud    VARCHAR(32) AS (SUBSTRING_INDEX(topic, '/', -1)) STORED,
  KEY idx_serie_recibido (zona, dispositivo, magnitud, recibido_en)
) ENGINE=InnoDB;

-- Usuario con permisos mínimos: solo insertar (y consultar) en estas tablas
CREATE USER IF NOT EXISTS 'nodered'@'%' IDENTIFIED BY 'nodered';
GRANT SELECT, INSERT ON otitia.lecturas    TO 'nodered'@'%';
GRANT SELECT, INSERT ON otitia.bronce_mqtt TO 'nodered'@'%';
