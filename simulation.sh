#!/bin/bash

now_ns() { date +%s%N; }
ts_iso() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }
rand_neutrinos() { echo $(( RANDOM % 11 )); }

main() {
  t0=$(now_ns)

  rm -f results.txt
  rm -f performance.txt

  for i in $(seq -w 0001 1000); do
    ts=$(ts_iso)
    n=$(rand_neutrinos)
    echo "$i.txt $ts $n" > "$i.txt"
    echo "$i.txt $ts $n" >> results.txt
  done

  t1=$(now_ns)

  diff_ms() { echo $(( ($2 - $1)/1000000 )); }
  gen_ms=$(diff_ms "$t0" "$t1")
  tot_ms=$(diff_ms "$t0" "$(now_ns)")
  avg_ms=$((gen_ms / 1000))

  {
    echo "inicio_utc: $(ts_iso)"
    echo "archivos_generados: 1000"
    echo "promedio_entre_eventos_ms: $avg_ms"
    echo "tiempo_generacion_ms: $gen_ms"
    echo "tiempo_total_ms: $tot_ms"
  } > performance.txt
}

main "$@"
