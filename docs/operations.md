# Operaciones

## Servicios del stack

| Servicio | Imagen | Funcion |
|---|---|---|
| postgres | postgres:16 | Base de datos principal |
| redis | redis:7-alpine | Cache y sesiones |
| nextcloud | nextcloud:latest | Aplicacion web |
| cron | nextcloud:latest | Tareas de fondo |
| cloudflared | cloudflare/cloudflared:latest | Exposicion por tunnel |

## Healthchecks

El compose define healthchecks para postgres, redis y nextcloud.
Los servicios dependientes usan depends_on con condition: service_healthy.

Implicaciones operativas:
- Si nextcloud aun no esta healthy, cron y cloudflared pueden quedar en estado Created.
- Cuando nextcloud pase a healthy, ejecuta docker compose up -d para completar arranque de dependientes.

## Levantar stack

- .\setup.ps1

El setup tambien intenta aplicar idioma por defecto en Nextcloud segun .env:
- NEXTCLOUD_DEFAULT_LANGUAGE (ejemplo: es)
- NEXTCLOUD_DEFAULT_LOCALE (ejemplo: es_ES)

## Ver estado

- docker compose ps -a

## Ver logs

- docker logs nextcloud-app --tail 100
- docker logs nextcloud-tunnel --tail 100
- docker logs nextcloud-cron --tail 100

## Reiniciar servicios

- docker compose restart nextcloud
- docker compose restart cloudflared

## Actualizar imagenes

- docker compose pull
- docker compose up -d

## Backup minimo

1. docker compose stop
2. Copiar carpetas: postgres, redis, nextcloud, data
3. docker compose start

## Restauracion en otra maquina

1. Copiar el proyecto completo
2. Configurar .env
3. Levantar con .\setup.ps1

## Requisitos en Windows

- Docker Desktop con WSL2 habilitado.
- Virtualization habilitada en BIOS.
- PowerShell 5.1 o superior.

## Mejoras futuras sugeridas

- Backups automaticos con Restic o Borg.
- Integrar Collabora u OnlyOffice.
- Monitoreo y alertas sobre healthchecks.
- Script de restore automatizado.
