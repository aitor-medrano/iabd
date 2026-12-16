#!/bin/sh
# Escenario de incidentes del reto 4.
# Uso, desde la carpeta del repositorio:
#   docker cp incidentes.sh otitia-mosquitto:/tmp/
#   docker exec otitia-mosquitto sh /tmp/incidentes.sh 36 38
# Los dos argumentos son vuestros umbrales de aviso y crítico para la temperatura del núcleo de la colmena.

AVISO=${1:-36}
CRITICO=${2:-38}
TOPIC=otitia/bocairent/pruebas/temperatura_nucleo
PAUSA=${PAUSA:-5}          # segundos entre lecturas

suma() { awk "BEGIN { print $1 + $2 }"; }

pub() {   # pub <valor> <bateria> <comentario>
  ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  mosquitto_pub -u otitia -P otitia -q 1 -t "$TOPIC" \
    -m "{\"ts\":\"$ts\",\"valor\":$1,\"unidad\":\"°C\",\"bateria\":$2}"
  echo "$ts  $1 °C  bat $2 %  $3"
  sleep "$PAUSA"
}

echo "== Fase 1: normalidad"
for i in 1 2 3; do pub "$(suma "$AVISO" -3)" 90 "normal"; done

echo "== Fase 2: ruido alrededor del umbral de aviso"
for d in -0.2 0.2 -0.1 0.3 -0.2 0.1; do pub "$(suma "$AVISO" "$d")" 90 "umbral $d"; done

echo "== Fase 3: subida a crítico"
pub "$(suma "$CRITICO" 0.5)" 90 "crítico"
pub "$(suma "$CRITICO" 1)" 90 "crítico"

echo "== Fase 4: recuperación"
for i in 1 2; do pub "$(suma "$AVISO" -2)" 90 "recuperación"; done

echo "== Fase 5: lectura imposible"
pub 85 90 "¿colmena en llamas o sensor roto?"
for i in 1 2; do pub "$(suma "$AVISO" -3)" 90 "normal"; done

echo "== Fase 6: batería agotándose"
for b in 14 12 9; do pub "$(suma "$AVISO" -3)" "$b" "batería baja"; done

echo "== Fin del escenario"
