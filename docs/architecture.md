# Arquitectura

## Servicios

- postgres: base de datos principal de Nextcloud.
- redis: cache y handler de sesiones.
- nextcloud: aplicacion web.
- cron: tareas en segundo plano de Nextcloud.
- cloudflared: conector del tunnel.

## Redes Docker

- internal: postgres, redis, nextcloud, cron.
- tunnel: nextcloud, cloudflared.

Esto separa trafico interno del trafico de exposicion.

## Puertos

- nextcloud publica 8080 en host y atiende 80 dentro del contenedor.
- cloudflared no publica puertos al host.

## Rutas de acceso

Local:
- localhost:8080 -> nextcloud:80

Remoto:
- dominio -> Cloudflare -> tunnel -> nextcloud:80

## Persistencia

Bind mounts configurados en compose:
- ./postgres -> /var/lib/postgresql/data
- ./redis -> /data
- ./nextcloud -> /var/www/html
- ./data -> /var/www/html/data

La persistencia no depende del ciclo de vida del contenedor.
