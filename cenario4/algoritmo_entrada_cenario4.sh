#!/usr/bin/env bash
# Algoritmo de entrada - Cenario 4 (Apache, arquivo de 10 MB)
# Uso: sudo LC_ALL=C ./algoritmo_entrada_cenario4.sh
export LC_ALL=C
REPS=10
mkdir -p logs

# Somente o Apache ativo (porta 80)
systemctl stop nginx 2>/dev/null
systemctl start apache2

for r in $(seq 1 $REPS); do
  # trocas de contexto antes
  for p in $(pgrep -x apache2); do grep ctxt_switches /proc/$p/status; done > logs/ctx_antes_r$r.txt

  # disco em segundo plano durante o teste
  pidstat -d -C "apache2" 1 > logs/pidstat_r$r.txt &
  PS=$!

  # execucao medida
  ( time ab -n 500 -c 10 http://localhost/grande.bin > logs/ab_r$r.txt ) 2> logs/time_r$r.txt

  kill -INT $PS; wait $PS 2>/dev/null
  # trocas de contexto depois
  for p in $(pgrep -x apache2); do grep ctxt_switches /proc/$p/status; done > logs/ctx_depois_r$r.txt
done
