<#
.SYNOPSIS
  Setup automatizado para Nextcloud Private Cloud con Cloudflare Tunnel (token mode).
.DESCRIPTION
  1. Copia .env.example → .env (si no existe)
  2. Valida que las variables estén configuradas
  3. Levanta los contenedores
.NOTES
  El túnel se crea y configura desde el dashboard de Cloudflare Zero Trust.
  El token del túnel va en .env como TUNNEL_TOKEN.
#>

param(
    [switch]$SkipUp
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "`n===== Nextcloud Private Cloud - Setup =====" -ForegroundColor Cyan

# ── 1. Archivo .env ──────────────────────────────────────────
if (-not (Test-Path ".env")) {
    if (-not (Test-Path ".env.example")) {
        Write-Error ".env.example no encontrado. Abortando."
        exit 1
    }
    Copy-Item ".env.example" ".env"
    Write-Host "[1/3] .env creado desde .env.example" -ForegroundColor Green
    Write-Host "      >>> EDITA .env con tus valores reales antes de continuar <<<" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "      Necesitas:" -ForegroundColor Yellow
    Write-Host "        - DOMAIN        → tu dominio (ej: drive.midominio.com)" -ForegroundColor Yellow
    Write-Host "        - TUNNEL_TOKEN  → desde Cloudflare Zero Trust → Tunnels → Install connector" -ForegroundColor Yellow
    Write-Host "        - Passwords     → cambia todas las passwords por defecto" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "      Ejecuta este script otra vez cuando hayas editado .env" -ForegroundColor Yellow
    exit 0
} else {
    Write-Host "[1/3] .env ya existe" -ForegroundColor Green
}

# ── 2. Validar variables ────────────────────────────────────
$envVars = @{}
Get-Content ".env" | ForEach-Object {
    $line = $_.Trim()
    if ($line -and -not $line.StartsWith("#")) {
        $parts = $line -split "=", 2
        if ($parts.Count -eq 2) {
            $envVars[$parts[0].Trim()] = $parts[1].Trim()
        }
    }
}

$errors = @()
if (-not $envVars["DOMAIN"] -or $envVars["DOMAIN"] -eq "drive.midominio.com") {
    $errors += "DOMAIN no configurado"
}
if (-not $envVars["TUNNEL_TOKEN"] -or $envVars["TUNNEL_TOKEN"] -match "pega-aqui") {
    $errors += "TUNNEL_TOKEN no configurado"
}
if ($envVars["POSTGRES_PASSWORD"] -match "CAMBIA") {
    $errors += "POSTGRES_PASSWORD tiene valor por defecto"
}
if ($envVars["REDIS_PASSWORD"] -match "CAMBIA") {
    $errors += "REDIS_PASSWORD tiene valor por defecto"
}
if ($envVars["NEXTCLOUD_ADMIN_PASSWORD"] -match "CAMBIA") {
    $errors += "NEXTCLOUD_ADMIN_PASSWORD tiene valor por defecto"
}

if ($errors.Count -gt 0) {
    Write-Host "[2/3] Errores en .env:" -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "      - $_" -ForegroundColor Red }
    Write-Host ""
    Write-Host "      Edita .env y vuelve a ejecutar este script." -ForegroundColor Yellow
    exit 1
}

$domain = $envVars["DOMAIN"]
$defaultLanguage = if ($envVars["NEXTCLOUD_DEFAULT_LANGUAGE"]) { $envVars["NEXTCLOUD_DEFAULT_LANGUAGE"] } else { "es" }
$defaultLocale = if ($envVars["NEXTCLOUD_DEFAULT_LOCALE"]) { $envVars["NEXTCLOUD_DEFAULT_LOCALE"] } else { "es_ES" }
Write-Host "[2/3] Configuración validada (dominio: $domain)" -ForegroundColor Green

# ── 3. Verificar Docker ─────────────────────────────────────
if (-not (Get-Command "docker" -ErrorAction SilentlyContinue)) {
    Write-Error "Docker no encontrado. Instala Docker Desktop con WSL2."
    exit 1
}

$dockerInfo = docker info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error "Docker no está corriendo. Inicia Docker Desktop."
    exit 1
}
Write-Host "[3/3] Docker disponible" -ForegroundColor Green

# ── Levantar contenedores ────────────────────────────────────
if (-not $SkipUp) {
    Write-Host "`n===== Levantando contenedores =====" -ForegroundColor Cyan
    docker compose up -d
    Write-Host ""
    Write-Host "===== Estado =====" -ForegroundColor Cyan
    docker compose ps

    Write-Host ""
    Write-Host "===== Idioma por defecto =====" -ForegroundColor Cyan
    $health = docker inspect --format "{{.State.Health.Status}}" nextcloud-app 2>$null
    if ($LASTEXITCODE -eq 0 -and $health -eq "healthy") {
        docker exec -u www-data nextcloud-app php occ config:system:set default_language --value=$defaultLanguage | Out-Null
        docker exec -u www-data nextcloud-app php occ config:system:set default_locale --value=$defaultLocale | Out-Null
        Write-Host "[OK] Idioma por defecto aplicado: $defaultLanguage / $defaultLocale" -ForegroundColor Green
    } else {
        Write-Host "[WARN] Nextcloud aun no esta healthy. Aplica luego:" -ForegroundColor Yellow
        Write-Host "  docker exec -u www-data nextcloud-app php occ config:system:set default_language --value=$defaultLanguage" -ForegroundColor Yellow
        Write-Host "  docker exec -u www-data nextcloud-app php occ config:system:set default_locale --value=$defaultLocale" -ForegroundColor Yellow
    }
} else {
    Write-Host "`nPara levantar: docker compose up -d" -ForegroundColor Yellow
}

Write-Host "`n[OK] Acceso local: http://localhost:8080" -ForegroundColor Green
Write-Host "[OK] Acceso por dominio (cuando lo configures): https://$domain" -ForegroundColor Green
Write-Host "     (La primera carga puede tardar 1-2 minutos mientras se inicializa)" -ForegroundColor DarkGray
Write-Host ""
Write-Host "IMPORTANTE: Configura el hostname en Cloudflare Zero Trust:" -ForegroundColor Yellow
Write-Host "  Zero Trust → Networks → Tunnels → tu túnel → Public Hostname" -ForegroundColor Yellow
Write-Host "  Hostname: $domain → Service: http://nextcloud:80" -ForegroundColor Yellow
Write-Host "  Nota: usa localhost:8080 solo si cloudflared corre fuera de Docker." -ForegroundColor Yellow
Write-Host ""
