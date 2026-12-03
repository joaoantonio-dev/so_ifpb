#!/usr/bin/env bash
# Algoritmo de entrada - Cenario 1 (Nginx, pagina HTML pequena)
# Uso: sudo LC_ALL=C ./algoritmo_entrada_cenario1.sh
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
  ( time ab -n 10000 -c 100 http://localhost/pequeno.html > logs/ab_r$r.txt ) 2> logs/time_r$r.txt

  kill -INT $PS; wait $PS 2>/dev/null
  # trocas de contexto depois
  for p in $(pgrep -f "nginx: worker"); do grep ctxt_switches /proc/$p/status; done > logs/ctx_depois_r$r.txt
done
