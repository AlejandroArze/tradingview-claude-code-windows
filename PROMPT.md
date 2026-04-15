# Prompt único para Claude Code

Copiá **todo el bloque de abajo** (desde `---INICIO---` hasta `---FIN---`) y pegalo en Claude Code. Claude hace todo solo: verifica qué tenés instalado, instala lo que falte, clona el MCP, configura todo.

---INICIO---

Quiero conectar TradingView con Claude Code en Windows. Necesito que hagas todo el setup automáticamente. Seguí estos pasos en orden:

**1. Verificar dependencias**

Corré estos comandos y decime qué está instalado y qué no:

```
where chrome
where node
where npm
where git
winget --version
```

**2. Instalar lo que falte vía winget**

Si alguno de Chrome, Node.js o Git no está, instalalo con:

- Chrome: `winget install --id Google.Chrome --accept-package-agreements --accept-source-agreements --silent -e`
- Node.js LTS: `winget install --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements --silent -e`
- Git: `winget install --id Git.Git --accept-package-agreements --accept-source-agreements --silent -e`

Después de instalar, refrescá el PATH en la sesión actual o decime que abra un `cmd` nuevo para que los comandos estén disponibles.

**3. Clonar el servidor MCP**

Clonar `https://github.com/LewisWJackson/tradingview-mcp-jackson.git` en `%USERPROFILE%\Desktop\tradingview-mcp-jackson`. Si ya existe, no reclones.

Después corré `npm install` dentro de ese directorio.

Copiá `rules.example.json` a `rules.json` si no existe ya.

**4. Crear el launcher de Chrome**

Creá el archivo `%USERPROFILE%\Desktop\launch-tv.bat` con este contenido, **detectando la ruta real de chrome.exe** primero (probá en este orden: `%ProgramFiles%\Google\Chrome\Application\chrome.exe`, `%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe`, `%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe`):

```batch
@echo off
set CHROME="RUTA_REAL_DE_CHROME_EXE"
set PROFILE=%USERPROFILE%\tv-cdp-profile
start "" %CHROME% --remote-debugging-port=9222 --user-data-dir="%PROFILE%" --no-first-run --no-default-browser-check "https://www.tradingview.com/chart/"
```

**5. Registrar el MCP en `.mcp.json`**

Editar `%USERPROFILE%\.mcp.json`. Si el archivo existe, parseá el JSON y agregá/actualizá sólo la entrada `tradingview` dentro de `mcpServers`, sin borrar otras entradas que haya. Si el archivo no existe, creá uno nuevo.

La entrada a agregar:

```json
"tradingview": {
  "command": "node",
  "args": ["C:\\Users\\MI_USUARIO\\Desktop\\tradingview-mcp-jackson\\src\\server.js"]
}
```

Usá mi nombre de usuario real de Windows (detectalo con `echo %USERNAME%`). Las barras en el path deben ser dobles (`\\`) porque es JSON.

**6. Instrucciones finales**

Cuando termines todo, imprimí estos pasos para que yo los haga a mano (no podés hacerlos vos):

1. Doble clic a `launch-tv.bat` en el Escritorio.
2. Loguearme en TradingView en la ventana de Chrome que se abre (solo la primera vez).
3. Abrir cualquier chart.
4. Cerrar Claude Code por completo (bandeja del sistema → Quit) y reabrirlo.
5. En un chat nuevo, escribir: "Usá tv_health_check" — deberías ver `cdp_connected: true`.

Arrancá con el paso 1 y reportá lo que encontrás.

---FIN---
