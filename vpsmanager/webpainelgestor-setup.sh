#!/bin/bash
# ============================================================
#  WebPainel Gestor 1.0 - Instalador
#  Repositorio: https://github.com/Alefsousa5/painel-web-plus
#  Baseado no projeto VPS Manager 2.0 de marceloccms
#  (https://github.com/marceloccms/ssh) - creditos ao autor.
# ============================================================
REPO_USER="Alefsousa5"
REPO_NAME="painel-web-plus"
REPO_BRANCH="main"
BASE_URL="https://raw.githubusercontent.com/$REPO_USER/$REPO_NAME/$REPO_BRANCH/vpsmanager"

tput setaf 7 ; tput setab 4 ; tput bold ; printf '%35s%s%-20s\n' "WebPainel Gestor 1.0 (versao gratuita)" ; tput sgr0
tput setaf 3 ; tput bold ; echo "" ; echo "Este script ira:" ; echo ""
echo "* Instalar e configurar o proxy squid nas portas 80, 3128, 8080 e 8799" ; echo "  para permitir conexoes SSH para este servidor"
echo "* Configurar o OpenSSH para rodar nas portas 22 e 443"
echo "* Instalar um conjunto de scripts como comandos do sistema para o gerenciamento de usuarios" ; tput sgr0
echo ""
tput setaf 3 ; tput bold ; read -n 1 -s -p "Aperte qualquer tecla para continuar..." ; echo "" ; echo "" ; tput sgr0
tput setaf 2 ; tput bold ; echo "	Termos de Uso" ; tput sgr0
echo ""
echo "Ao utilizar esta versao GRATUITA do 'WebPainel Gestor' voce concorda com os seguintes termos de uso:"
echo ""
echo "1. Voce pode:"
echo "a. Instalar e usar o 'WebPainel Gestor' no(s) seu(s) servidor(es)."
echo "b. Criar, gerenciar e remover um numero ilimitado de usuarios atraves desse conjunto de scripts."
echo ""
tput setaf 3 ; tput bold ; read -n 1 -s -p "Aperte qualquer tecla para continuar..." ; echo "" ; echo "" ; tput sgr0
echo "2. Voce nao pode:"
echo "a. Editar, modificar, compartilhar ou redistribuir (gratuitamente ou comercialmente)"
echo "esse conjunto de scripts sem autorizacao do desenvolvedor."
echo "b. Modificar ou editar o conjunto de scripts para fazer voce parecer o desenvolvedor dos scripts."
echo ""
echo "3. Voce aceita que:"
echo "a. Esta copia GRATUITA do WebPainel Gestor nao inclui NENHUM tipo garantia ou suporte promocional."
echo "b. O usuario desse conjunto de scripts e o unico responsavel por qualquer tipo de implicacao"
echo "etica ou legal causada pelo uso desse conjunto de scripts para qualquer tipo de finalidade."
echo ""
tput setaf 3 ; tput bold ; read -n 1 -s -p "Aperte qualquer tecla para continuar..." ; echo "" ; echo "" ; tput sgr0
echo "4. Voce concorda que o desenvolvedor nao se responsabilizara por nenhum tipo de problemas ocorridos durante o uso dessa versao GRATUITA do WebPainel Gestor."
echo ""
echo "Creditos: projeto original VPS Manager 2.0 por marceloccms (https://github.com/marceloccms/ssh)."
echo ""
tput setaf 3 ; tput bold ; read -n 1 -s -p "Aperte qualquer tecla para continuar..." ; echo "" ; echo "" ; tput sgr0
IP=$(ip addr | grep 'inet' | grep -v inet6 | grep -vE '127\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | grep -o -E '[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}' | head -1)
if [[ "$IP" = "" ]]; then
		IP=$(wget -qO- ipv4.icanhazip.com)
fi
read -p "Para continuar confirme o IP deste servidor: " -e -i $IP ipdovps
if [ -z "$ipdovps" ]
then
	tput setaf 7 ; tput setab 1 ; tput bold ; echo "" ; echo "" ; echo " Voce nao digitou o IP deste servidor. Tente novamente. " ; echo "" ; echo "" ; tput sgr0
	exit 1
fi
tput setaf 7 ; tput setab 4 ; tput bold ; echo "" ; echo "Aguarde a configuracao automatica" ; echo "" ; tput sgr0
sleep 3
apt-get update -y
apt-get upgrade -y
rm /bin/criarusuario /bin/expcleaner /bin/sshlimiter /bin/addhost /bin/listar /bin/sshmonitor /bin/ajuda > /dev/null
rm /root/ExpCleaner.sh /root/CriarUsuario.sh /root/sshlimiter.sh > /dev/null
apt-get install squid3 bc screen nano unzip dos2unix wget -y
killall apache2
apt-get purge apache2 -y
if [ -d "/etc/squid3/" ]
then
	wget "$BASE_URL/squid1.text" -O /tmp/sqd1
	echo "acl url3 dstdomain -i $ipdovps" > /tmp/sqd2
	wget "$BASE_URL/squid2.text" -O /tmp/sqd3
	cat /tmp/sqd1 /tmp/sqd2 /tmp/sqd3 > /etc/squid3/squid.conf
	wget "$BASE_URL/payload.text" -O /etc/squid3/payload.txt
	echo " " >> /etc/squid3/payload.txt
	grep -v "^Port 443" /etc/ssh/sshd_config > /tmp/ssh && mv /tmp/ssh /etc/ssh/sshd_config
	echo "Port 443" >> /etc/ssh/sshd_config
	wget "$BASE_URL/addhost.sh" -O /bin/addhost
	chmod +x /bin/addhost
	wget "$BASE_URL/alterarsenha.sh" -O /bin/alterarsenha
	chmod +x /bin/alterarsenha
	wget "$BASE_URL/criarusuario2.sh" -O /bin/criarusuario
	chmod +x /bin/criarusuario
	wget "$BASE_URL/delhost.sh" -O /bin/delhost
	chmod +x /bin/delhost
	wget "$BASE_URL/expcleaner2.sh" -O /bin/expcleaner
	chmod +x /bin/expcleaner
	wget "$BASE_URL/mudardata.sh" -O /bin/mudardata
	chmod +x /bin/mudardata
	wget "$BASE_URL/remover.sh" -O /bin/remover
	chmod +x /bin/remover
	wget "$BASE_URL/sshlimiter2.sh" -O /bin/sshlimiter
	chmod +x /bin/sshlimiter
	wget "$BASE_URL/alterarlimite.sh" -O /bin/alterarlimite
	chmod +x /bin/alterarlimite
	wget "$BASE_URL/ajuda.sh" -O /bin/ajuda
	chmod +x /bin/ajuda
	wget "$BASE_URL/sshmonitor2.sh" -O /bin/sshmonitor
	chmod +x /bin/sshmonitor
	if [ ! -f "/etc/init.d/squid3" ]
	then
		service squid3 reload > /dev/null
	else
		/etc/init.d/squid3 reload > /dev/null
	fi
	if [ ! -f "/etc/init.d/ssh" ]
	then
		service ssh reload > /dev/null
	else
		/etc/init.d/ssh reload > /dev/null
	fi	
fi
if [ -d "/etc/squid/" ]
then
	wget "$BASE_URL/squid1.text" -O /tmp/sqd1
	echo "acl url3 dstdomain -i $ipdovps" > /tmp/sqd2
	wget "$BASE_URL/squid.text" -O /tmp/sqd3
	cat /tmp/sqd1 /tmp/sqd2 /tmp/sqd3 > /etc/squid/squid.conf
	wget "$BASE_URL/payload.text" -O /etc/squid/payload.txt
	echo " " >> /etc/squid/payload.txt
	grep -v "^Port 443" /etc/ssh/sshd_config > /tmp/ssh && mv /tmp/ssh /etc/ssh/sshd_config
	echo "Port 443" >> /etc/ssh/sshd_config
	wget "$BASE_URL/2/addhost.sh" -O /bin/addhost
	chmod +x /bin/addhost
	wget "$BASE_URL/alterarsenha.sh" -O /bin/alterarsenha
	chmod +x /bin/alterarsenha
	wget "$BASE_URL/criarusuario2.sh" -O /bin/criarusuario
	chmod +x /bin/criarusuario
	wget "$BASE_URL/2/delhost.sh" -O /bin/delhost
	chmod +x /bin/delhost
	wget "$BASE_URL/expcleaner2.sh" -O /bin/expcleaner
	chmod +x /bin/expcleaner
	wget "$BASE_URL/mudardata.sh" -O /bin/mudardata
	chmod +x /bin/mudardata
	wget "$BASE_URL/remover.sh" -O /bin/remover
	chmod +x /bin/remover
	wget "$BASE_URL/sshlimiter2.sh" -O /bin/sshlimiter
	chmod +x /bin/sshlimiter
	wget "$BASE_URL/alterarlimite.sh" -O /bin/alterarlimite
	chmod +x /bin/alterarlimite
	wget "$BASE_URL/ajuda.sh" -O /bin/ajuda
	chmod +x /bin/ajuda
	wget "$BASE_URL/sshmonitor2.sh" -O /bin/sshmonitor
	chmod +x /bin/sshmonitor
	if [ ! -f "/etc/init.d/squid" ]
	then
		service squid reload > /dev/null
	else
		/etc/init.d/squid reload > /dev/null
	fi
	if [ ! -f "/etc/init.d/ssh" ]
	then
		service ssh reload > /dev/null
	else
		/etc/init.d/ssh reload > /dev/null
	fi
fi
echo ""
tput setaf 7 ; tput setab 4 ; tput bold ; echo "Proxy Squid Instalado e rodando nas portas: 80, 3128, 8080 e 8799" ; tput sgr0
tput setaf 7 ; tput setab 4 ; tput bold ; echo "OpenSSH rodando nas portas 22 e 443" ; tput sgr0
tput setaf 7 ; tput setab 4 ; tput bold ; echo "Scripts para gerenciamento de usuario instalados" ; tput sgr0
tput setaf 7 ; tput setab 4 ; tput bold ; echo "WebPainel Gestor instalado com sucesso!" ; tput sgr0
tput setaf 7 ; tput setab 4 ; tput bold ; echo "Leia a documentacao para evitar duvidas e problemas!" ; tput sgr0
tput setaf 7 ; tput setab 4 ; tput bold ; echo "Para ver os comandos disponiveis use o comando: ajuda" ; tput sgr0
echo ""
awk -F : '$3 >= 500 { print $1 " 1" }' /etc/passwd | grep -v '^nobody' > /root/usuarios.db
exit 0
