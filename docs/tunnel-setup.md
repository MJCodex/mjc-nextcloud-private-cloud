# Cloudflare Tunnel

## Concepto clave

Cloudflare Tunnel enruta trafico. No hace redireccion HTTP por defecto.
La redireccion 301 o 302 normalmente la emite la aplicacion (Nextcloud) o una regla de Cloudflare creada explicitamente.

## Configuracion en Zero Trust

1. Crear o seleccionar Tunnel.
2. Obtener token del conector y colocarlo en .env como TUNNEL_TOKEN.
3. Agregar Public Hostname:
   - Hostname: tu subdominio o dominio
   - Service: HTTP
   - URL: http://nextcloud:80

## Cuándo usar nextcloud:80 o localhost:8080

Usa http://nextcloud:80 si cloudflared corre en Docker junto a Nextcloud.
Usa http://localhost:8080 solo si cloudflared corre como servicio en tu host (fuera de Docker).

## Variable DOMAIN

DOMAIN no crea DNS ni compra dominio.
DOMAIN se usa para preconfigurar trusted domains de Nextcloud y evitar bloqueos de host no confiable cuando entres por el dominio.

## Validaciones utiles

- docker compose ps -a
- docker logs nextcloud-tunnel --tail 100
- docker logs nextcloud-app --tail 100
