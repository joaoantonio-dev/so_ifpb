# so_ifpb

# Comparação de servidores Web: Nginx x Apache (Debian)
Trabalho de Sistemas Operacionais - IFPB
Equipe: João Antônio Costa Rodrigues (Nginx, cenários 1 e 2) e Carlos Kauan Lima do Amaral (Apache, cenários 3 e 4)

# COMO EXECUTAR CENARIO 1

# ==========================================
# CENARIO 1 - NGINX
# 10.000 requisicoes / 100 simultaneas
# ==========================================

# 1. Atualizar o sistema
sudo apt update

# 2. Instalar os programas necessarios
sudo apt install nginx apache2 apache2-utils sysstat

# 3. Criar a pagina HTML pequena
echo '<h1>Teste</h1>' | sudo tee /var/www/html/pequeno.html

# 4. Criar o arquivo grande de 10 MB
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10

# 5. Ativar somente o Nginx
sudo systemctl stop apache2
sudo systemctl start nginx

# 6. Verificar se a pagina esta funcionando
curl http://localhost/pequeno.html

# 7. Criar pasta para guardar os resultados
mkdir -p ~/cenario1
cd ~/cenario1

# 8. Executar 10 repeticoes do Cenario 1
for i in $(seq 1 10); do

    echo "===== REPETICAO $i ====="

    # Registrar trocas de contexto antes do teste
    for pid in $(pgrep -f 'nginx: worker'); do
        if [ -r "/proc/$pid/status" ]; then
            echo "PID: $pid"
            grep -E '^(voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' /proc/$pid/status
        fi
    done | tee contexto_antes_$i.txt

    # Iniciar monitoramento de disco
    pidstat -d -C "nginx|apache2" 1 > disco_$i.txt &
    MONITOR_PID=$!

    # Executar ApacheBench e medir o tempo
    { time ab -n 10000 -c 100 http://localhost/pequeno.html; } 2>&1 | tee resultado_$i.txt

    # Encerrar monitoramento
    kill $MONITOR_PID 2>/dev/null
    wait $MONITOR_PID 2>/dev/null

    # Registrar trocas de contexto depois do teste
    for pid in $(pgrep -f 'nginx: worker'); do
        if [ -r "/proc/$pid/status" ]; then
            echo "PID: $pid"
            grep -E '^(voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' /proc/$pid/status
        fi
    done | tee contexto_depois_$i.txt

    echo "===== FIM DA REPETICAO $i ====="
    sleep 2

done

# 9. Mostrar os arquivos gerados
ls -lh ~/cenario1

# COMO EXECUTAR CENARIO 2


# ==========================================
# CENARIO 2 - NGINX
# 500 requisicoes / 10 simultaneas
# Arquivo grande de 10 MB
# ==========================================

# 1. Atualizar o sistema
sudo apt update

# 2. Instalar os programas necessarios
sudo apt install -y nginx apache2 apache2-utils sysstat

# 3. Garantir que o arquivo grande tenha 10 MB
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10

# 4. Ativar somente o Nginx
sudo systemctl stop apache2
sudo systemctl start nginx

# 5. Verificar se o arquivo esta acessivel
ls -lh /var/www/html/grande.bin
curl -I http://localhost/grande.bin

# 6. Criar pasta para guardar os resultados
mkdir -p ~/cenario2
cd ~/cenario2

# 7. Executar 10 repeticoes do Cenario 2
for i in $(seq 1 10); do

    echo "===== REPETICAO $i ====="

    # Registrar trocas de contexto antes do teste
    for pid in $(pgrep -f 'nginx: worker'); do
        if [ -r "/proc/$pid/status" ]; then
            echo "PID: $pid"
            grep -E '^(voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' /proc/$pid/status
        fi
    done | tee contexto_antes_$i.txt

    # Iniciar monitoramento de disco
    pidstat -d -C "nginx|apache2" 1 > disco_$i.txt &
    MONITOR_PID=$!

    # Executar ApacheBench e medir o tempo
    { time ab -n 500 -c 10 http://localhost/grande.bin; } 2>&1 | tee resultado_$i.txt

    # Encerrar monitoramento
    kill $MONITOR_PID 2>/dev/null
    wait $MONITOR_PID 2>/dev/null

    # Registrar trocas de contexto depois do teste
    for pid in $(pgrep -f 'nginx: worker'); do
        if [ -r "/proc/$pid/status" ]; then
            echo "PID: $pid"
            grep -E '^(voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' /proc/$pid/status
        fi
    done | tee contexto_depois_$i.txt

    echo "===== FIM DA REPETICAO $i ====="
    sleep 2

done

# 8. Mostrar os arquivos gerados
ls -lh ~/cenario2


------------------------------------------------------------------------------------------------------------------------------------------------------------

# Passo a passo resumido (Apache, ambientes 3 e 4)
Etapa 1: Instalar
sudo apt update
sudo apt install nginx apache2 apache2-utils sysstat
Etapa 2: Criar os arquivos de teste
echo '<h1>Teste</h1>' | sudo tee /var/www/html/pequeno.html
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10
Etapa 3: Deixar só o Apache ligado
sudo systemctl stop nginx
sudo systemctl start apache2
curl -I http://localhost/pequeno.html
O resultado deve mostrar 200 OK.

Etapa 4: Medir uma rodada
1. Troca de contexto ANTES (anote os números):

for p in $(pgrep -x apache2); do grep ctxt_switches /proc/$p/status; done
2. Ligar o pidstat em segundo plano (mede o disco):

pidstat -d -C "nginx|apache2" 1 > pidstat.txt &
3. Rodar o teste com tempo:

# Ambiente 3 (página pequena)
time ab -n 10000 -c 100 http://localhost/pequeno.html

# Ambiente 4 (arquivo grande)
time ab -n 500 -c 10 http://localhost/grande.bin
4. Parar o pidstat:

kill %1
5. Troca de contexto DEPOIS: repita o comando do item 1 e calcule depois − antes.
