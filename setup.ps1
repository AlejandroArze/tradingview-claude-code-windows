# Setup automatico: TradingView + Claude Code en Windows.
# Instala Chrome, Node.js, Git. Clona el MCP, configura .mcp.json,
# genera launch-tv.bat en el Escritorio.

$ErrorActionPreference = "Stop"

function Write-Step($msg) {
    Write-Host ""
    Write-Host ">>> $msg" -ForegroundColor Cyan
}

function Write-Ok($msg) {
    Write-Host "  [OK] $msg" -ForegroundColor Green
}

function Write-Warn($msg) {
    Write-Host "  [!]  $msg" -ForegroundColor Yellow
}

function Write-Err($msg) {
    Write-Host "  [X]  $msg" -ForegroundColor Red
}

# --- 1. Verificar winget ---------------------------------------------------
Write-Step "Verificando winget (gestor de paquetes de Windows)"
try {
    $null = Get-Command winget -ErrorAction Stop
    Write-Ok "winget disponible"
} catch {
    Write-Err "winget no esta disponible."
    Write-Host "    Actualiza Windows o instala 'App Installer' desde Microsoft Store."
    exit 1
}

# --- 2. Instalar dependencias ---------------------------------------------
function Install-IfMissing($name, $cmd, $wingetId) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        Write-Ok "$name ya instalado"
        return
    }
    Write-Host "  Instalando $name..."
    winget install --id $wingetId --accept-package-agreements --accept-source-agreements --silent -e
    if ($LASTEXITCODE -ne 0) {
        Write-Err "Fallo la instalacion de $name. Instalalo manualmente y relanza."
        exit 1
    }
    Write-Ok "$name instalado"
}

Write-Step "Instalando Google Chrome"
Install-IfMissing "Chrome" "chrome.exe" "Google.Chrome"

Write-Step "Instalando Node.js LTS"
Install-IfMissing "Node.js" "node" "OpenJS.NodeJS.LTS"

Write-Step "Instalando Git"
Install-IfMissing "Git" "git" "Git.Git"

# Refrescar PATH para que node/git/npm esten disponibles en esta sesion
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" +
            [System.Environment]::GetEnvironmentVariable("Path","User")

# --- 3. Clonar el MCP ------------------------------------------------------
$mcpDir = Join-Path $env:USERPROFILE "Desktop\tradingview-mcp-jackson"

Write-Step "Descargando el servidor MCP"
if (Test-Path $mcpDir) {
    Write-Ok "Repo ya existe en $mcpDir (no se reclona)"
} else {
    git clone https://github.com/LewisWJackson/tradingview-mcp-jackson.git $mcpDir
    if ($LASTEXITCODE -ne 0) { Write-Err "git clone fallo."; exit 1 }
    Write-Ok "Clonado en $mcpDir"
}

# --- 4. npm install --------------------------------------------------------
Write-Step "Instalando dependencias del MCP (npm install)"
Push-Location $mcpDir
try {
    & npm install --silent 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Warn "npm install tuvo warnings, reintentando sin --silent..."
        & npm install
        if ($LASTEXITCODE -ne 0) { Write-Err "npm install fallo."; exit 1 }
    }
    Write-Ok "Dependencias instaladas"

    # Copiar rules.example.json a rules.json si no existe
    $rulesPath = Join-Path $mcpDir "rules.json"
    $rulesExample = Join-Path $mcpDir "rules.example.json"
    if (-not (Test-Path $rulesPath) -and (Test-Path $rulesExample)) {
        Copy-Item $rulesExample $rulesPath
        Write-Ok "rules.json creado (personalizalo despues con tu watchlist)"
    }
} finally {
    Pop-Location
}

# --- 5. Crear launch-tv.bat en el Escritorio ------------------------------
Write-Step "Creando launcher de Chrome en el Escritorio"

$desktop = [Environment]::GetFolderPath("Desktop")
$launcherPath = Join-Path $desktop "launch-tv.bat"

# Detectar ruta real de chrome.exe (puede estar en Program Files o (x86))
$chromeCandidates = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
)
$chromeExe = $chromeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chromeExe) {
    Write-Warn "No se encontro chrome.exe en las rutas estandar. El .bat usara la ruta por defecto; editalo si falla."
    $chromeExe = "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
}

$bat = @"
@echo off
REM Launcher de Chrome con CDP para TradingView + Claude Code.
REM Dejar esta ventana abierta mientras uses el MCP.

set CHROME="$chromeExe"
set PROFILE=%USERPROFILE%\tv-cdp-profile

start "" %CHROME% --remote-debugging-port=9222 --user-data-dir="%PROFILE%" --no-first-run --no-default-browser-check "https://www.tradingview.com/chart/"
"@
Set-Content -Path $launcherPath -Value $bat -Encoding ASCII
Write-Ok "Creado: $launcherPath"

# --- 6. Configurar .mcp.json ----------------------------------------------
Write-Step "Registrando el MCP en Claude Code"

$mcpConfigPath = Join-Path $env:USERPROFILE ".mcp.json"
$serverJsPath = (Join-Path $mcpDir "src\server.js") -replace "\\","\\"

# Cargar JSON existente o crear uno nuevo, sin destruir otros MCPs
if (Test-Path $mcpConfigPath) {
    try {
        $config = Get-Content $mcpConfigPath -Raw | ConvertFrom-Json
    } catch {
        Write-Warn ".mcp.json existe pero tiene JSON invalido. Se hara backup y se recreara."
        Copy-Item $mcpConfigPath "$mcpConfigPath.bak"
        $config = [pscustomobject]@{ mcpServers = [pscustomobject]@{} }
    }
} else {
    $config = [pscustomobject]@{ mcpServers = [pscustomobject]@{} }
}

# Asegurar que exista la propiedad mcpServers
if (-not $config.PSObject.Properties.Name.Contains("mcpServers")) {
    $config | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{})
}

# Agregar/actualizar entrada tradingview
$tvEntry = [pscustomobject]@{
    command = "node"
    args    = @((Join-Path $mcpDir "src\server.js"))
}

if ($config.mcpServers.PSObject.Properties.Name.Contains("tradingview")) {
    $config.mcpServers.tradingview = $tvEntry
    Write-Ok "Entrada 'tradingview' actualizada en .mcp.json"
} else {
    $config.mcpServers | Add-Member -NotePropertyName tradingview -NotePropertyValue $tvEntry
    Write-Ok "Entrada 'tradingview' agregada a .mcp.json"
}

$config | ConvertTo-Json -Depth 10 | Set-Content -Path $mcpConfigPath -Encoding UTF8
Write-Ok "Guardado: $mcpConfigPath"

# --- 7. Final --------------------------------------------------------------
Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host "  Setup completado" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Te falta solo esto (que requiere accion humana):"
Write-Host ""
Write-Host "  1. Tener Claude Code instalado y logueado."
Write-Host "     Si no lo tenes, bajalo de la web oficial de Anthropic."
Write-Host ""
Write-Host "  2. Tener una cuenta gratis de TradingView."
Write-Host "     Registrate en https://www.tradingview.com si no tenes."
Write-Host ""
Write-Host "Despues:"
Write-Host ""
Write-Host "  a. Doble clic en 'launch-tv.bat' (esta en tu Escritorio)."
Write-Host "     Se abre una ventana de Chrome. Logueate en TradingView"
Write-Host "     (solo la primera vez) y abri cualquier chart."
Write-Host ""
Write-Host "  b. Reinicia Claude Code por completo (cerralo desde la"
Write-Host "     bandeja del sistema, abrilo de nuevo)."
Write-Host ""
Write-Host "  c. En Claude, escribi: 'Usa tv_health_check'"
Write-Host "     Deberias ver cdp_connected: true."
Write-Host ""
