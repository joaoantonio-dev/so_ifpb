#!/usr/bin/env bash
# Algoritmo de entrada - Cenario 2 (Nginx, arquivo de 10 MB)
# Uso: sudo LC_ALL=C ./algoritmo_entrada_cenario2.sh
export LC_ALL=C
REPS=10
mkdir -p logs

# Somente o Nginx ativo (porta 80)
systemctl stop apache2 2>/dev/null
systemctl start nginx

for r in $(seq 1 $REPS); do
  # trocas de contexto antes
  for p in $(pgrep -f "nginx: worker"); do grep ctxt_switches /proc/$p/status; done > logs/ctx_antes_r$r.txt

  # disco em segundo plano durante o teste
  pidstat -d -C "nginx" 1 > logs/pidstat_r$r.txt &
  PS=$!

  # execucao medida
  ( time ab -n 500 -c 10 http://localhost/grande.bin > logs/ab_r$r.txt ) 2> logs/time_r$r.txt

  kill -INT $PS; wait $PS 2>/dev/null
  # trocas de contexto depois
  for p in $(pgrep -f "nginx: worker"); do grep ctxt_switches /proc/$p/status; done > logs/ctx_depois_r$r.txt
done
