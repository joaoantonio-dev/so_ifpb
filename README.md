# so_ifpb

# Comparação de servidores Web: Nginx x Apache (Debian)

Trabalho de Sistemas Operacionais - IFPB

**Equipe:** João Antônio Costa Rodrigues (Nginx, cenários 1 e 2) e Carlos Kauan Lima do Amaral (Apache, cenários 3 e 4).

---

# COMO EXECUTAR O CENÁRIO 1

## CENÁRIO 1 - NGINX
**10.000 requisições / 100 simultâneas**

### 1. Atualizar o sistema

```bash
sudo apt update
```

### 2. Instalar os programas necessários

```bash
sudo apt install nginx apache2 apache2-utils sysstat
```

### 3. Criar a página HTML pequena

```bash
echo '<h1>Teste</h1>' | sudo tee /var/www/html/pequeno.html
```

### 4. Criar o arquivo grande de 10 MB

```bash
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10
```

### 5. Ativar somente o Nginx

```bash
sudo systemctl stop apache2
sudo systemctl start nginx
```

### 6. Verificar se a página está funcionando

```bash
curl http://localhost/pequeno.html
```

### 7. Criar pasta para guardar os resultados

```bash
mkdir -p ~/cenario1
cd ~/cenario1
```

### 8. Executar 10 repetições do Cenário 1

```bash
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
```

### 9. Mostrar os arquivos gerados

```bash
ls -lh ~/cenario1
```

---

# COMO EXECUTAR O CENÁRIO 2

## CENÁRIO 2 - NGINX

**500 requisições / 10 simultâneas**

**Arquivo grande de 10 MB**

### 1. Atualizar o sistema

```bash
sudo apt update
```

### 2. Instalar os programas necessários

```bash
sudo apt install -y nginx apache2 apache2-utils sysstat
```

### 3. Garantir que o arquivo grande tenha 10 MB

```bash
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10
```

### 4. Ativar somente o Nginx

```bash
sudo systemctl stop apache2
sudo systemctl start nginx
```

### 5. Verificar se o arquivo está acessível

```bash
ls -lh /var/www/html/grande.bin
curl -I http://localhost/grande.bin
```

### 6. Criar pasta para guardar os resultados

```bash
mkdir -p ~/cenario2
cd ~/cenario2
```

### 7. Executar 10 repetições do Cenário 2

```bash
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
```

### 8. Mostrar os arquivos gerados

```bash
ls -lh ~/cenario2
```

---

# COMO EXECUTAR O CENÁRIO 3

## CENÁRIO 3 - APACHE

**10.000 requisições / 100 simultâneas**

**Responsável:** Carlos Kauan Lima do Amaral.

### 1. Atualizar o sistema e instalar os programas

```bash
sudo apt update
sudo apt install -y nginx apache2 apache2-utils sysstat
```

### 2. Criar a página HTML pequena

```bash
echo '<h1>Teste</h1>' | sudo tee /var/www/html/pequeno.html
```

### 3. Ativar somente o Apache

```bash
sudo systemctl stop nginx
sudo systemctl start apache2
```

### 4. Verificar se a página está funcionando

```bash
curl -I http://localhost/pequeno.html
```

O resultado deve mostrar `200 OK`.

### 5. Criar pasta para guardar os resultados

```bash
mkdir -p ~/cenario3
cd ~/cenario3
```

### 6. Executar 10 repetições do Cenário 3

```bash
for i in $(seq 1 10); do

    echo "===== REPETICAO $i ====="

    # Registrar trocas de contexto antes do teste
    for pid in $(pgrep -x apache2); do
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
    for pid in $(pgrep -x apache2); do
        if [ -r "/proc/$pid/status" ]; then
            echo "PID: $pid"
            grep -E '^(voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' /proc/$pid/status
        fi
    done | tee contexto_depois_$i.txt

    echo "===== FIM DA REPETICAO $i ====="
    sleep 2

done
```

### 7. Mostrar os arquivos gerados

```bash
ls -lh ~/cenario3
```

---

# COMO EXECUTAR O CENÁRIO 4

## CENÁRIO 4 - APACHE

**500 requisições / 10 simultâneas**

**Arquivo grande de 10 MB**

**Responsável:** Carlos Kauan Lima do Amaral.

### 1. Garantir que o arquivo grande tenha 10 MB

```bash
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10
```

### 2. Ativar somente o Apache

```bash
sudo systemctl stop nginx
sudo systemctl start apache2
```

### 3. Verificar se o arquivo está acessível

```bash
ls -lh /var/www/html/grande.bin
curl -I http://localhost/grande.bin
```

O resultado deve mostrar `200 OK` e o tamanho de 10 MB.

### 4. Criar pasta para guardar os resultados

```bash
mkdir -p ~/cenario4
cd ~/cenario4
```

### 5. Executar 10 repetições do Cenário 4

```bash
for i in $(seq 1 10); do

    echo "===== REPETICAO $i ====="

    # Registrar trocas de contexto antes do teste
    for pid in $(pgrep -x apache2); do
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
    for pid in $(pgrep -x apache2); do
        if [ -r "/proc/$pid/status" ]; then
            echo "PID: $pid"
            grep -E '^(voluntary_ctxt_switches|nonvoluntary_ctxt_switches):' /proc/$pid/status
        fi
    done | tee contexto_depois_$i.txt

    echo "===== FIM DA REPETICAO $i ====="
    sleep 2

done
```

### 6. Mostrar os arquivos gerados

```bash
ls -lh ~/cenario4
```

---

# ORGANIZAÇÃO DOS RESULTADOS

Ao finalizar, cada integrante deverá ter suas pastas de resultados.

**João Antônio - Nginx:**
- `~/cenario1`
- `~/cenario2`

**Carlos Kauan - Apache:**
- `~/cenario3`
- `~/cenario4`

Cada pasta deverá conter:

- `resultado_1.txt` até `resultado_10.txt`
- `disco_1.txt` até `disco_10.txt`
- `contexto_antes_1.txt` até `contexto_antes_10.txt`
- `contexto_depois_1.txt` até `contexto_depois_10.txt`

Os arquivos serão utilizados para calcular as médias e realizar a comparação entre Nginx e Apache.
