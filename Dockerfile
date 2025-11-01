# Etapa 1: Generación de claves y certificados
FROM ubuntu:22.04 AS certgen

RUN apt update && apt install -y openssl

# Variables para nombre base
# Cambia estos valores según sea necesario
ENV CLIENT_NAME=client
ENV CLIENT_PASS=password123

WORKDIR /certs
COPY ${CLIENT_NAME}.p12 .

# Extraer clave privada y certificado
RUN openssl pkcs12 -in ${CLIENT_NAME}.p12 -nocerts -nodes -out ${CLIENT_NAME}Key.pem -passin pass:${CLIENT_PASS}
RUN openssl pkcs12 -in ${CLIENT_NAME}.p12 -clcerts -nokeys -out ${CLIENT_NAME}Cert.pem -passin pass:${CLIENT_PASS}

# Validar que coincidan
RUN openssl x509 -noout -modulus -in ${CLIENT_NAME}Cert.pem | openssl md5 > cert.md5 && \
    openssl rsa -noout -modulus -in ${CLIENT_NAME}Key.pem | openssl md5 > key.md5 && \
    diff cert.md5 key.md5

# Etapa 2: Configuración de VPN
FROM ubuntu:22.04

ENV CLIENT_NAME=client

RUN apt update && apt install -y strongswan strongswan-pki libcharon-extra-plugins wget iproute2

# Crear directorios estándar
RUN mkdir -p /etc/ipsec.d/{private,certs,cacerts}

# Copiar certificados desde etapa anterior
COPY --from=certgen /certs/${CLIENT_NAME}Key.pem /etc/ipsec.d/private/
COPY --from=certgen /certs/${CLIENT_NAME}Cert.pem /etc/ipsec.d/certs/
RUN chmod 600 /etc/ipsec.d/private/${CLIENT_NAME}Key.pem

# Importar certificado raíz DigiCert
RUN wget https://dl.cacerts.digicert.com/DigiCertGlobalRootG2.crt.pem -O /etc/ipsec.d/cacerts/DigiCertGlobalRootG2.pem

# Copiar configuración
COPY ipsec.conf /etc/ipsec.conf
COPY ipsec.secrets /etc/ipsec.secrets

# Script de entrada
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Alias para facilitar uso interactivo
RUN echo "alias vpn-status='ipsec statusall'" >> /root/.bashrc

VOLUME ["/vpn-data"]
WORKDIR /vpn-data

ENTRYPOINT ["/entrypoint.sh"]