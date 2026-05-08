# Nextcloud Private Cloud

Stack autocontenido para desplegar Nextcloud con PostgreSQL, Redis y Cloudflare Tunnel en Docker.

## Objetivo

- Acceso local directo por puerto 8080.
- Acceso remoto por Cloudflare Tunnel con dominio propio.
- Persistencia de datos fuera de los contenedores.
- Configuracion centralizada por .env.

## Estado de la arquitectura

- Local: http://localhost:8080
- Publico (cuando configures DNS + Tunnel): https://TU_DOMINIO

Flujo:
Internet -> Cloudflare -> cloudflared (contenedor) -> nextcloud:80 (red Docker)

Flujo local:
Navegador local -> localhost:8080 -> nextcloud:80

## Despliegue rapido

1. Copia y ajusta variables:
   - copy .env.example .env
   - Editar .env
2. Levanta todo:
   - .\setup.ps1
3. Verifica:
   - docker compose ps -a

## Variables importantes en .env

- DOMAIN: dominio esperado para entrada remota y trusted domain.
- TUNNEL_TOKEN: token del conector generado en Cloudflare Zero Trust.
- POSTGRES_PASSWORD, REDIS_PASSWORD, NEXTCLOUD_ADMIN_PASSWORD: credenciales.

## Donde configurar el Tunnel

En Cloudflare Zero Trust, Public Hostname debe apuntar a:
- Service URL: http://nextcloud:80

Usa localhost:8080 solo si el conector cloudflared corre fuera de Docker en tu host.

## Documentacion tecnica

- docs/architecture.md
- docs/tunnel-setup.md
- docs/operations.md
- docs/troubleshooting.md

## Persistencia

Los datos persisten en carpetas locales del proyecto:
- postgres/
- redis/
- nextcloud/
- data/

Si borras contenedores, los datos permanecen. Si borras esas carpetas, pierdes datos.
