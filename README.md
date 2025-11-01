# Herramienta Generadora de Certificados IKEv2 para StrongSwan y Validación sobre Docker Container

## Stack

[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![StrongSwan](https://img.shields.io/badge/StrongSwan-FF6F61?style=for-the-badge&logo=strongswan&logoColor=white)](https://www.strongswan.org/)

## Descripción

Esta herramienta permite generar certificados IKEv2 para StrongSwan y validarlos dentro de un contenedor Docker.

## Requisitos Previos

- Docker instalado en tu sistema.
- Conocimientos básicos de StrongSwan y certificados IKEv2.
- Acceso a la terminal o línea de comandos.
- Permisos para ejecutar comandos Docker.
- Certificados y claves necesarias para la configuración de StrongSwan. En este caso, utiliza un archivo con extensión *.p12* para importar los certificados. Tanto el certificado de la autoridad certificadora (CA) como el certificado del cliente deben estar incluidos en este archivo.
- Contraseña del archivo *.p12* para la importación de los certificados.

## Uso de la Herramienta (Validación en Contenedor Docker)

1. Clona este repositorio o descarga los archivos necesarios.
2. Navega hasta el directorio donde se encuentra la herramienta.
3. Si quieres hacer la validación dentro de un contenedor Docker, asegúrate de tener Docker en funcionamiento.
4. Ejecuta el siguiente comando para iniciar el contenedor Docker y montar el directorio actual:

```bash
docker build -t vpn-azure . --no-cache # Construir la imagen Docker
docker run --rm -v $(pwd)/vpn-data:/vpn-data vpn-azure # Iniciar el contenedor Docker
```

El contenedor ejecutará automáticamente el script de generación y validación de certificados IKEv2 utilizando los archivos montados en el directorio `/vpn-data`, deberá mostrar un mensaje indicando si la validación fue exitosa o no.

## Utilización de Script Manual (sin Docker)

Si prefieres ejecutar el script manualmente sin Docker, sigue estos pasos:

1. Asegúrate de tener instalado StrongSwan en tu sistema.
2. En este repositorio, obten el script ubicado en directorio `shell/`, con el nombre de `setup-vpn.sh`.
3. Al mismo nivel del script, debe estar el archivo *.p12* que contiene los certificados.
4. Modifica dentro del script las variables que aparecen al inicio del archivo, para que apunten a los archivos correctos y la contraseña del archivo *.p12*, así como cliente y otros metadatos necesarios.
5. Da permisos de ejecución al script:

```bash
chmod +x setup-vpn.sh
```

Ejecuta el script:

```bash
sudo ./setup-vpn.sh
```

El script generará y validará los certificados IKEv2 utilizando StrongSwan en tu sistema local. Además de agregar los alias necesarios para la conexión VPN. Los cuales son:

- `vpn-azure-start`: Inicia la conexión VPN.
- `vpn-azure-stop`: Detiene la conexión VPN.
- `vpn-azure-status`: Muestra el estado de la conexión VPN.

## Notas Adicionales

- Asegúrate de tener los permisos necesarios para ejecutar comandos Docker y modificar la configuración de StrongSwan.
- Revisa los logs del contenedor Docker o del script para solucionar cualquier problema que pueda surgir durante la generación o validación de los certificados.
- Esta herramienta está diseñada para entornos de desarrollo y pruebas. Asegúrate de seguir las mejores prácticas de seguridad al implementar en entornos de producción.

## Contribuciones

Las contribuciones son bienvenidas. Si deseas mejorar esta herramienta, por favor abre un issue o envía un pull request con tus cambios.

## Créditos

Desarrollado por L. Rodrigo Barba