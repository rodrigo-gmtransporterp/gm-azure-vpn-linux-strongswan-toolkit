#!/bin/bash
set -e

# Configuration Variables
# THIS SECTION MUST BE MODIFIED BY THE USER BEFORE RUNNING THE SCRIPT
CLIENT_NAME="client"               # Set your client name (used for filenames and identifiers)
P12_FILE="./${CLIENT_NAME}.p12"    # Path to your .p12 certificate bundle
P12_PASS="password123"             # Password for the .p12 file
VPN_ALIAS_NAME="azurevpn"          # Alias prefix for convenience
OUTPUT_DIR="./vpn-output"          # Directory to store extracted files
SHELL_FILE=".bashrc"               # Shell configuration file to add aliases

# Modules / Functions

install_dependencies() {
    echo "[INFO] Installing required packages..."
    sudo apt update
    sudo apt install -y strongswan strongswan-pki libcharon-extra-plugins openssl wget
}

prepare_directories() {
    echo "[INFO] Creating StrongSwan directories..."
    sudo mkdir -p /etc/ipsec.d/{private,certs,cacerts}
    mkdir -p "$OUTPUT_DIR"
}

extract_certificates() {
    echo "[INFO] Extracting private key and certificate from .p12..."
    openssl pkcs12 -in "$P12_FILE" -nocerts -nodes -out "${OUTPUT_DIR}/${CLIENT_NAME}Key.pem" -passin pass:"$P12_PASS"
    openssl pkcs12 -in "$P12_FILE" -clcerts -nokeys -out "${OUTPUT_DIR}/${CLIENT_NAME}Cert.pem" -passin pass:"$P12_PASS"
}

validate_key_match() {
    echo "[INFO] Validating that certificate and key match..."
    local cert_hash key_hash
    cert_hash=$(openssl x509 -noout -modulus -in "${OUTPUT_DIR}/${CLIENT_NAME}Cert.pem" | openssl md5)
    key_hash=$(openssl rsa -noout -modulus -in "${OUTPUT_DIR}/${CLIENT_NAME}Key.pem" | openssl md5)

    if [[ "$cert_hash" != "$key_hash" ]]; then
        echo "[ERROR] Certificate and private key do not match."
        exit 1
    fi
}

import_root_certificate() {
    echo "[INFO] Downloading DigiCert root certificate required by Azure..."
    sudo wget https://dl.cacerts.digicert.com/DigiCertGlobalRootG2.crt.pem -O /etc/ipsec.d/cacerts/DigiCertGlobalRootG2.pem
}

copy_certificates_to_strongswan() {
    echo "[INFO] Copying certificates and key to StrongSwan directories..."
    sudo cp "${OUTPUT_DIR}/${CLIENT_NAME}Cert.pem" /etc/ipsec.d/certs/
    sudo cp "${OUTPUT_DIR}/${CLIENT_NAME}Key.pem" /etc/ipsec.d/private/
    sudo chmod 600 /etc/ipsec.d/private/${CLIENT_NAME}Key.pem
}

configure_ipsec_conf() {
    echo "[INFO] Writing /etc/ipsec.conf configuration..."
    sudo tee /etc/ipsec.conf > /dev/null <<EOF
config setup
    charondebug="ike 2, cfg 2, net 2, esp 2, dmn 2"

conn azurevpn
    keyexchange=ikev2
    auto=add
    left=%defaultroute
    leftsourceip=%config
    leftauth=pubkey
    leftcert=${CLIENT_NAME}Cert.pem
    leftid=@${CLIENT_NAME}
    right=azuregateway-4a100030-0586-4941-b93e-21428b295928-0fd4d950cd0a.vpn.azure.com
    rightid=%any
    rightsubnet=0.0.0.0/0
    rightauth=pubkey
    ike=aes256-sha256-modp2048,aes256-sha1-modp1024!
    esp=aes256-sha256,aes256-sha1!
    dpdaction=restart
    dpddelay=30s
    dpdtimeout=120s
EOF
}

configure_ipsec_secrets() {
    echo "[INFO] Writing /etc/ipsec.secrets..."
    sudo tee /etc/ipsec.secrets > /dev/null <<EOF
: RSA ${CLIENT_NAME}Key.pem
EOF
}

restart_and_connect_vpn() {
    echo "[INFO] Restarting StrongSwan and initiating VPN connection..."
    sudo ipsec restart
    sudo ipsec up azurevpn || {
        echo "[ERROR] VPN connection failed."
        sudo ipsec statusall
        exit 1
    }
    echo "[INFO] VPN connection established successfully."
    sudo ipsec statusall
}

add_shell_aliases() {
    echo "[INFO] Adding shell aliases for VPN control..."
    echo "alias ${VPN_ALIAS_NAME}-up='sudo ipsec up azurevpn'" >> ~/${SHELL_FILE}
    echo "alias ${VPN_ALIAS_NAME}-down='sudo ipsec down azurevpn'" >> ~/${SHELL_FILE}
    echo "alias ${VPN_ALIAS_NAME}-status='sudo ipsec statusall'" >> ~/${SHELL_FILE}
    source ~/${SHELL_FILE}
}

# Main Execution Flow
install_dependencies
prepare_directories
extract_certificates
validate_key_match
import_root_certificate
copy_certificates_to_strongswan
configure_ipsec_conf
configure_ipsec_secrets
restart_and_connect_vpn
add_shell_aliases

# Final Output
echo "[OK] VPN setup complete. Extracted files are available in: $OUTPUT_DIR"
echo "[INFO] Extracted files:"
echo " - ${OUTPUT_DIR}/${CLIENT_NAME}Key.pem"
echo " - ${OUTPUT_DIR}/${CLIENT_NAME}Cert.pem"
echo " - /etc/ipsec.d/cacerts/DigiCertGlobalRootG2.pem"
echo "[INFO] Use the following aliases to manage your VPN connection:"
echo " - ${VPN_ALIAS_NAME}-up      : To bring up the VPN connection"
echo " - ${VPN_ALIAS_NAME}-down    : To bring down the VPN connection"
echo " - ${VPN_ALIAS_NAME}-status  : To check the VPN connection status"