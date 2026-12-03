# so_ifpb

# Comparação de servidores Web: Nginx x Apache (Debian)
Trabalho de Sistemas Operacionais - IFPB
Equipe: João Antônio Costa Rodrigues (Nginx, cenários 1 e 2) e Carlos Kauan Lima do Amaral (Apache, cenários 3 e 4)

## Preparação
sudo apt install nginx apache2 apache2-utils sysstat
echo '<h1>Teste</h1>' | sudo tee /var/www/html/pequeno.html
sudo dd if=/dev/urandom of=/var/www/html/grande.bin bs=1M count=10

## Execução
sudo LC_ALL=C ./algoritmo_entrada_cenarioN.sh
./algoritmo_saida_cenarioN.sh
