# Troubleshooting

## localhost redirige a dominio que no existe

Causa tipica: valores overwrite guardados en la configuracion interna de Nextcloud.

Comandos:
- docker exec -u www-data nextcloud-app php occ config:system:delete overwritehost
- docker exec -u www-data nextcloud-app php occ config:system:delete overwriteprotocol
- docker exec -u www-data nextcloud-app php occ config:system:delete overwrite.cli.url

## Trusted domain error

Agregar dominios locales y dominio publico:
- docker exec -u www-data nextcloud-app php occ config:system:set trusted_domains 1 --value="localhost"
- docker exec -u www-data nextcloud-app php occ config:system:set trusted_domains 2 --value="127.0.0.1"
- docker exec -u www-data nextcloud-app php occ config:system:set trusted_domains 3 --value="localhost:8080"

## nextcloud en unhealthy durante bootstrap

Primera inicializacion puede tardar varios minutos.
Verificar:
- docker logs nextcloud-app --tail 200
- docker exec nextcloud-app curl -f http://localhost/status.php

## tunnel en Created y no Up

Pasa cuando nextcloud aun no estaba healthy.
Levantar nuevamente:
- docker compose up -d

## no acceso por dominio

Checklist:
- Public Hostname configurado en Zero Trust.
- Service URL correcta segun donde corre cloudflared.
- DNS del dominio correctamente delegado en Cloudflare.
- Contenedor nextcloud-tunnel en estado Up.
