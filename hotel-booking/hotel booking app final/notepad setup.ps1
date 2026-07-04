# ============================================================
# PLANET JOB — Setup (Versión Reparada)
# ============================================================
$ProjectName = "planet-job"
$root = Get-Location # Usará la carpeta donde ya estás

function Write-Step { param($msg) Write-Host "`n🚀 $msg" -ForegroundColor Cyan }
function Write-Done { param($msg) Write-Host "  ✅ $msg" -ForegroundColor Green }
function Write-File {
    param([string]$RelPath, [string]$Content)
    $full = Join-Path $root $RelPath
    $dir  = Split-Path $full -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Set-Content -Path $full -Value $Content -Encoding UTF8
}

Write-Step "Creando estructura en $root..."

# Crear carpetas básicas
$dirs = @("frontend/app", "frontend/components", "frontend/lib", "backend/src", "infra/migrations")
foreach ($d in $dirs) { New-Item -ItemType Directory -Path (Join-Path $root $d) -Force | Out-Null }

# Crear archivos mínimos para probar
Write-File "README.md" "# Planet Job Project"
Write-File "frontend/package.json" '{"name": "frontend", "version": "1.0.0"}'
Write-File "backend/package.json" '{"name": "backend", "version": "1.0.0"}'

Write-Done "¡Estructura base creada con éxito!"
Write-Host "`nAhora puedes ver las carpetas con el comando: dir" -ForegroundColor Yellow