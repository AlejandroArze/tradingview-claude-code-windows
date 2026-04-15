# Instalación manual

Usá esto solo si `setup.bat` falló o no querés correrlo. Si el script automático funcionó, salteate este archivo.

---

## 1. Instalar dependencias

### Google Chrome
- https://www.google.com/chrome/ → Descargar → Siguiente, Siguiente, Finalizar.

### Node.js
- https://nodejs.org/ → botón **LTS** → bajar el `.msi` → doble clic → dejar todo por defecto → Finish.
- Verificar en `cmd` nuevo:
  ```cmd
  node --version
  npm --version
  ```

### Git
- https://git-scm.com/download/win → ejecutar → **Next** en todas las pantallas → Install → Finish.
- Verificar:
  ```cmd
  git --version
  ```

### Claude Code
- Descargar de la web oficial de Anthropic. Loguearte.

### Cuenta TradingView
- https://www.tradingview.com → Get Started → registrar (Free alcanza).

---

## 2. Clonar el MCP

```cmd
cd %USERPROFILE%\Desktop
git clone https://github.com/LewisWJackson/tradingview-mcp-jackson.git
cd tradingview-mcp-jackson
npm install
copy rules.example.json rules.json
```

---

## 3. Crear el launcher de Chrome

Creá `launch-tv.bat` en tu Escritorio con este contenido:

```batch
@echo off
set CHROME="C:\Program Files\Google\Chrome\Application\chrome.exe"
set PROFILE=%USERPROFILE%\tv-cdp-profile

start "" %CHROME% --remote-debugging-port=9222 --user-data-dir="%PROFILE%" --no-first-run --no-default-browser-check "https://www.tradingview.com/chart/"
```

Si Chrome está en otra ruta, ajustá `CHROME=...`. Rutas alternativas:
- `C:\Program Files (x86)\Google\Chrome\Application\chrome.exe`
- `%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe`

Doble clic al `.bat` para probarlo. Debería abrir Chrome con TradingView.

Verificar CDP: en la misma ventana, ir a `http://localhost:9222/json/version` → debe devolver JSON.

---

## 4. Registrar el MCP

```cmd
notepad %USERPROFILE%\.mcp.json
```

Pegar (o mergear con lo que ya haya):

```json
{
  "mcpServers": {
    "tradingview": {
      "command": "node",
      "args": ["C:\\Users\\TU_USUARIO\\Desktop\\tradingview-mcp-jackson\\src\\server.js"]
    }
  }
}
```

Reemplazar `TU_USUARIO` por `echo %USERNAME%`. Las barras en JSON deben ser dobles (`\\`).

---

## 5. Primer uso

1. Reiniciar Claude Code (cerrarlo desde la bandeja del sistema, reabrir).
2. Asegurarse que `launch-tv.bat` esté corriendo.
3. En Claude: *"Usá tv_health_check"*.

Si `cdp_connected: true`, listo.
