import duckdb

con = duckdb.connect('retail_db.duckdb')

# Empezamos siempre con la dimensión vacía, para poder repetir la carga
con.execute("DROP TABLE IF EXISTS dim_cliente_hist")
con.execute("CREATE OR REPLACE SEQUENCE seq_sk START 1")
con.execute("""
    CREATE TABLE dim_cliente_hist (
        cliente_sk   INTEGER DEFAULT nextval('seq_sk'),
        cliente_id   INTEGER, nombre VARCHAR, ciudad VARCHAR, provincia VARCHAR,
        valido_desde DATE, valido_hasta DATE, es_actual BOOLEAN)""")

fechas = [f for (f,) in con.execute(
    "SELECT DISTINCT extract_date FROM clientes_historico ORDER BY 1").fetchall()]

# Para cada fecha, caducamos las versiones vigentes que han cambiado y añadimos las nuevas
for i, f in enumerate(fechas):
    con.execute(f"""
        CREATE OR REPLACE TEMP TABLE lote AS
        SELECT customer_id AS cliente_id,
               customer_fname || ' ' || customer_lname AS nombre,
               customer_city AS ciudad,
               customer_state AS provincia
        FROM clientes_historico WHERE extract_date = DATE '{f}'""")

    if i > 0:                                  # la primera carga no caduca nada
        con.execute(f"""
            UPDATE dim_cliente_hist d
            SET valido_hasta = DATE '{f}' - INTERVAL 1 DAY, es_actual = false
            FROM lote l
            WHERE d.cliente_id = l.cliente_id AND d.es_actual
              AND (d.nombre, d.ciudad, d.provincia)
                  IS DISTINCT FROM (l.nombre, l.ciudad, l.provincia)""")

    # Insertamos las versiones nuevas y las altas
    con.execute(f"""
        INSERT INTO dim_cliente_hist
            (cliente_id, nombre, ciudad, provincia, valido_desde, valido_hasta, es_actual)
        SELECT l.cliente_id, l.nombre, l.ciudad, l.provincia,
               DATE '{f}', DATE '9999-12-31', true
        FROM lote l
        WHERE NOT EXISTS (SELECT 1 FROM dim_cliente_hist d
                          WHERE d.cliente_id = l.cliente_id AND d.es_actual)""")

con.close()
