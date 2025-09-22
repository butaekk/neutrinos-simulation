#!/usr/bin/env bash
# TAREA 2 — Simulación de Detección de Neutrinos

set -euo pipefail

now_ns() { date +%s%N; }                     # epoch ns
ts_iso() { date -u +%Y-%m-%dT%H:%M:%SZ; }    # ISO8601 UTC
diff_ms() { awk -v a="$1" -v b="$2" 'BEGIN{printf "%.3f", (b-a)/1e6}'; }

main() {
  : > results.txt
  : > performance.txt
  : > .ts_ns.tmp

  local t0 t1
  t0=$(now_ns)

  # 1) Generar 1000 archivos con timestamp y número aleatorio
  for i in $(seq -w 1 1000); do
    ts1=$(ts_iso)
    ns1=$(now_ns)
    count=$(( RANDOM % 11 ))               # 0..10
    printf "%s %d\n" "$ts1" "$count" > "${i}.txt"
    printf "%s\n" "$ns1" >> .ts_ns.tmp
  done

  t1=$(now_ns)

  # 2) Concatenar resultados en results.txt
  for i in $(seq -w 1 1000); do
    read -r ts count < "${i}.txt"
    printf "%s %s %s\n" "${i}.txt" "$ts" "$count" >> results.txt
  done

  # 3) Calcular promedio entre eventos
  avg_ms=$(awk 'NR==1{p=$1; next} {s+=($1-p)/1e6; p=$1; n++} END{if(n>0) printf "%.6f", s/n; else print "0.000000"}' .ts_ns.tmp)

  gen_ms=$(diff_ms "$t0" "$t1")
  tot_ms=$(diff_ms "$t0" "$(now_ns)")

  {
    echo "inicio_utc: $(ts_iso)"
    echo "archivos_generados: 1000"
    echo "promedio_entre_eventos_ms: $avg_ms"
    echo "tiempo_generacion_ms: $gen_ms"
    echo "tiempo_total_ms: $tot_ms"
  } > performance.txt

  rm -f .ts_ns.tmp
}

main "$@"
