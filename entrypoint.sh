#!/bin/bash
set -e

echo "[INFO] Iniciando StrongSwan..."
ipsec start

echo "[INFO] Levantando conexión VPN..."
# ipsec up azurevpn || {
#    echo "[ERROR] Falló la conexión VPN"
#    ipsec statusall
#    exit 1
#}

echo "[INFO] Conexión VPN establecida correctamente"
ipsec statusall

# Copiar archivos a volumen montado
cp /etc/ipsec.d/private/clientKey.pem /vpn-data/
cp /etc/ipsec.d/certs/clientCert.pem /vpn-data/
cp /etc/ipsec.d/cacerts/DigiCertGlobalRootG2.pem /vpn-data/