USE otitia;

-- Registro de eventos de alarma: una fila por cada cambio de nivel de una serie
CREATE TABLE IF NOT EXISTS alarmas (
  id             BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  ts             DATETIME(3)   NOT NULL COMMENT 'Instante de la lectura que provocó el cambio, UTC',
  zona           VARCHAR(32)   NOT NULL,
  dispositivo    VARCHAR(32)   NOT NULL,
  magnitud       VARCHAR(32)   NOT NULL,
  nivel_anterior VARCHAR(16)   NOT NULL COMMENT 'normal | aviso | critico',
  nivel          VARCHAR(16)   NOT NULL COMMENT 'normal | aviso | critico',
  valor          DECIMAL(8,2)  NOT NULL,
  umbral         DECIMAL(8,2)  NULL     COMMENT 'Umbral que se cruzó',
  -- Clasificación del LLM (NULL si no se pidió o si falló)
  llm_nivel      VARCHAR(16)   NULL,
  llm_causa      TEXT          NULL,
  llm_accion     TEXT          NULL,
  llm_modelo     VARCHAR(64)   NULL,
  llm_tokens_entrada INT UNSIGNED NULL,
  llm_tokens_salida  INT UNSIGNED NULL,
  llm_error      TEXT          NULL     COMMENT 'Motivo si la llamada o el parseo fallaron',
  registrada_en  DATETIME(3)   NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
  KEY idx_serie_ts (zona, dispositivo, magnitud, ts),
  KEY idx_nivel_ts (nivel, ts)
) ENGINE=InnoDB;

-- Usuario de n8n: insertar y consultar alarmas
CREATE USER IF NOT EXISTS 'n8n'@'%' IDENTIFIED BY 'n8n';
GRANT SELECT, INSERT ON otitia.alarmas TO 'n8n'@'%';
