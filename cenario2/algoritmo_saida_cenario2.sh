#!/usr/bin/env bash
# Algoritmo de saida - extrai as metricas dos logs gerados pela entrada
# Uso: ./algoritmo_saida_cenario.sh   (gera saida.csv)
export LC_ALL=C
soma() { awk -v k="$2" '$1==k":"{s+=$2} END{print s+0}' "$1"; }
echo "rep,ctx_voluntarias,ctx_involuntarias,tempo_time_s,tempo_ab_s,req_por_s,disco_leitura_kBs,disco_escrita_kBs" > saida.csv
for r in $(seq 1 10); do
  v=$(( $(soma logs/ctx_depois_r$r.txt voluntary_ctxt_switches) - $(soma logs/ctx_antes_r$r.txt voluntary_ctxt_switches) ))
  n=$(( $(soma logs/ctx_depois_r$r.txt nonvoluntary_ctxt_switches) - $(soma logs/ctx_antes_r$r.txt nonvoluntary_ctxt_switches) ))
  t=$(awk '/^real/{split($2,a,"m"); sub("s","",a[2]); print a[1]*60+a[2]}' logs/time_r$r.txt)
  tab=$(awk '/^Time taken for tests/{print $5}' logs/ab_r$r.txt)
  rps=$(awk '/^Requests per second/{print $4}' logs/ab_r$r.txt)
  rd=$(awk '/^Average:/ && $3 ~ /^[0-9]+$/{s+=$4} END{print s+0}' logs/pidstat_r$r.txt)
  wr=$(awk '/^Average:/ && $3 ~ /^[0-9]+$/{s+=$5} END{print s+0}' logs/pidstat_r$r.txt)
  echo "$r,$v,$n,$t,$tab,$rps,$rd,$wr" >> saida.csv
done
cat saida.csv
