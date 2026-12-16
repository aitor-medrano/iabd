USE otitia;

-- Informes del LLM sobre el cuadro de mandos
CREATE TABLE IF NOT EXISTS informes (
  id             BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  generado_en    DATETIME(3)   NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
  desde          DATETIME(3)   NOT NULL COMMENT 'Inicio del periodo analizado, UTC',
  hasta          DATETIME(3)   NOT NULL COMMENT 'Fin del periodo analizado, UTC',
  zona           VARCHAR(32)   NULL     COMMENT 'NULL = todas las zonas',
  informe        TEXT          NULL     COMMENT 'Markdown generado por el LLM',
  modelo         VARCHAR(64)   NULL,
  tokens_entrada INT UNSIGNED  NULL,
  tokens_salida  INT UNSIGNED  NULL,
  error          TEXT          NULL     COMMENT 'Motivo si la llamada falló',
  KEY idx_generado (generado_en)
) ENGINE=InnoDB;

GRANT SELECT, INSERT ON otitia.informes TO 'n8n'@'%';
GRANT SELECT ON otitia.informes TO 'grafana'@'%';
