#!/usr/bin/env bash
# Medição dos Cenários 1 e 2 (Nginx) - João Antônio Costa Rodrigues
# Uso: sudo ./medir_nginx.sh        (resultado em resultados_nginx.csv e pasta logs/)
set -u
REPS=10
OUT=resultados_nginx.csv
mkdir -p logs

# Só o Nginx ativo (porta 80)
systemctl stop apache2 2>/dev/null
systemctl start nginx
sleep 2

ctx_total() {  # soma voluntary e nonvoluntary de todos os workers
  local v=0 n=0 pid a b
  for pid in $(pgrep -f "nginx: worker"); do
    a=$(awk '/^voluntary_ctxt_switches/{print $2}' /proc/$pid/status 2>/dev/null)
    b=$(awk '/^nonvoluntary_ctxt_switches/{print $2}' /proc/$pid/status 2>/dev/null)
    v=$((v + ${a:-0})); n=$((n + ${b:-0}))
  done
  echo "$v $n"
}

echo "cenario,rep,ctx_voluntarias,ctx_involuntarias,tempo_time_s,tempo_ab_s,req_por_s,disco_leitura_kBs,disco_escrita_kBs" > "$OUT"

rodar() {  # $1=cenario  $2="-n .. -c .."  $3=url
  local cen=$1 args=$2 url=$3 r
  for r in $(seq 1 $REPS); do
    read v0 n0 < <(ctx_total)

    LC_ALL=C pidstat -d -C "nginx" 1 > logs/pidstat_c${cen}_r${r}.txt &
    local PSPID=$!

    TIMEFORMAT=%R
    local t
    t=$( { time ab $args "$url" > logs/ab_c${cen}_r${r}.txt 2>&1; } 2>&1 )

    kill -INT $PSPID; wait $PSPID 2>/dev/null
    read v1 n1 < <(ctx_total)

    local tab rps rd wr
    tab=$(awk '/^Time taken for tests/{print $5}' logs/ab_c${cen}_r${r}.txt)
    rps=$(awk '/^Requests per second/{print $4}' logs/ab_c${cen}_r${r}.txt)
    rd=$(awk '/^Average:/ && $3 ~ /^[0-9]+$/{s+=$4} END{print s+0}' logs/pidstat_c${cen}_r${r}.txt)
    wr=$(awk '/^Average:/ && $3 ~ /^[0-9]+$/{s+=$5} END{print s+0}' logs/pidstat_c${cen}_r${r}.txt)

    echo "$cen,$r,$((v1-v0)),$((n1-n0)),$t,$tab,$rps,$rd,$wr" | tee -a "$OUT"
  done
}

rodar 1 "-n 10000 -c 100" http://localhost/pequeno.html
rodar 2 "-n 500 -c 10"    http://localhost/grande.bin

echo; echo "Pronto: $OUT"
