# TradingView + Claude Code en Windows

Guía completa para conectar **TradingView** a **Claude Code** en Windows, salteando el problema de la app de Microsoft Store.

> **TL;DR**: La app de TradingView en Windows viene por Microsoft Store y no acepta los flags de debugging que el MCP necesita. Solución: usamos Chrome con la versión web de TradingView. Funciona igual.

📺 **Video tutorial**: [link acá cuando subas]

---

## Qué vas a poder hacer

Una vez configurado, podés hablarle a Claude en lenguaje natural y controlar TradingView:

- *"¿Qué ticker tengo abierto y cómo está el RSI?"*
- *"Cambiá a NASDAQ:AAPL en timeframe 1 hora"*
- *"Dame los niveles de soporte y resistencia que dibujó mi indicador de Pine"*
- *"Sacame un screenshot del chart"*
- *"Corré un backtest en replay desde el 1 de marzo"*

El MCP expone **68 tools** para leer y controlar el chart vía Chrome DevTools Protocol (CDP).

---

## Por qué no sirve la app de Microsoft Store

- TradingView Desktop por dentro es **Electron** (Chromium empaquetado).
- Para que Claude pueda controlarla, hay que arrancarla con `--remote-debugging-port=9222`, lo que abre una puerta CDP.
- Las apps de **Microsoft Store (MSIX/UWP)** descartan silenciosamente esos flags al arrancar → la puerta nunca abre.
- El instalador `.exe` directo **ya no está disponible**: `tradingview.com/desktop` redirige a la Store.

**Solución**: usar Chrome normal con la versión web de TradingView. Por dentro, la web y la app corren el mismo JavaScript, así que el MCP no nota la diferencia.

---

## Requisitos

Necesitás 4 cosas instaladas. Si ya tenés alguna, salteá ese paso.

### 1. Google Chrome

- Descargar: https://www.google.com/chrome/
- Instalación: Siguiente, Siguiente, Finalizar.

### 2. Node.js

Motor que corre el servidor del MCP.

- Descargar: https://nodejs.org/ → clic en el botón **LTS** (izquierda).
- Se baja un `.msi`. Doble clic.
- Instalación: dejar todo por defecto. En "Tools for Native Modules" dejar la casilla **desmarcada**.
- Verificar en terminal nueva (`Windows + R` → `cmd`):

  ```cmd
  node --version
  npm --version
  ```

  Deben devolver `v20.x.x` y `10.x.x`.

### 3. Git

Para descargar el código del MCP.

- Descargar: https://git-scm.com/download/win
- Instalación: **Next en todas las pantallas** hasta Install → Finish.
- Verificar:

  ```cmd
  git --version
  ```

### 4. Claude Code

- Descargar e instalar desde la web oficial de Anthropic.
- Loguearte con tu cuenta.

### 5. Cuenta de TradingView

- Registrarte en https://www.tradingview.com/ (Free alcanza).

### Checkpoint

Abrir un `cmd` **nuevo** y correr:

```cmd
node --version
npm --version
git --version
```

Si los 3 responden con una versión, estás listo.

---

## Instalación paso a paso

### Paso 1 — Descargar y preparar el MCP

Abrir `cmd`:

```cmd
cd %USERPROFILE%\Desktop
git clone https://github.com/LewisWJackson/tradingview-mcp-jackson.git
cd tradingview-mcp-jackson
npm install
copy rules.example.json rules.json
```

`npm install` tarda 30-60 segundos. `rules.json` se personaliza después con tu watchlist — por ahora dejalo así.

### Paso 2 — Bajar el launcher de Chrome

Descargá [`launch-tv.bat`](./launch-tv.bat) de este repo y ponelo en tu Escritorio (o en cualquier carpeta cómoda).

O creá el archivo manualmente con este contenido:

```batch
@echo off
set CHROME="C:\Program Files\Google\Chrome\Application\chrome.exe"
set PROFILE=%USERPROFILE%\tv-cdp-profile

start "" %CHROME% --remote-debugging-port=9222 --user-data-dir="%PROFILE%" --no-first-run --no-default-browser-check "https://www.tradingview.com/chart/"
```

Qué hace cada línea:

- `CHROME=...` → ruta a Chrome. Cambiala si lo instalaste en otro lado.
- `PROFILE=...` → perfil separado de Chrome donde se guarda tu login de TradingView. En `%USERPROFILE%` (no `%TEMP%`) para que Windows no lo borre.
- `--remote-debugging-port=9222` → abre CDP.
- `--user-data-dir=...` → usa el perfil separado, no toca tu Chrome normal.
- La URL → abre directo un chart.

**Probarlo**: doble clic al `.bat`.

1. Se abre una ventana de Chrome.
2. Loguearte en TradingView (sólo la primera vez).
3. Abrir cualquier chart.

**Verificar CDP**: en la misma ventana de Chrome, ir a:

```
http://localhost:9222/json/version
```

Si ves JSON con `"Browser": "Chrome/..."`, CDP está vivo.

### Paso 3 — Registrar el MCP en Claude Code

Abrir el archivo de config de MCPs:

```cmd
notepad %USERPROFILE%\.mcp.json
```

Si Notepad pregunta "¿crear archivo?", decile **Sí**.

Pegar (o mergear con lo que ya tengas):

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

Reemplazar `TU_USUARIO` por tu nombre de usuario Windows. Para saberlo:

```cmd
echo %USERNAME%
```

> **Importante**: las barras tienen que ser **dobles** (`\\`) en JSON. Una sola rompe el archivo.

Si ya tenés otros MCPs en ese archivo, agregá sólo la entrada `"tradingview": {...}` dentro del `mcpServers` existente, separándola con coma.

Ver [`mcp-config-example.json`](./mcp-config-example.json) como referencia.

### Paso 4 — Primer uso

1. **Reiniciar Claude Code** del todo (clic derecho en el ícono de la bandeja del sistema → Quit, y reabrir). Los MCPs sólo cargan al arrancar.
2. Asegurate que el `.bat` esté corriendo (ventana de Chrome con TradingView abierta).
3. En Claude Code, abrir un chat nuevo y escribir:

   > **Usá tv_health_check**

   Esperás algo así:

   ```json
   {
     "success": true,
     "cdp_connected": true,
     "chart_symbol": "BINANCE:BTCUSDT",
     "api_available": true
   }
   ```

Si ves `cdp_connected: true`, ¡estás conectado!

---

## Uso diario

1. Prender la PC.
2. **Doble clic al `launch-tv.bat`** → se abre Chrome logueado con TradingView.
3. Abrir Claude Code.
4. Listo.

**FAQ rápido**:

- *¿Tengo que dejar Chrome abierto?* → Sí, mientras uses el MCP.
- *¿Tengo que re-loguearme cada vez?* → No, el perfil guarda la sesión.
- *¿Puedo usar mi Chrome normal en paralelo?* → Sí, son perfiles separados.

---

## Ejemplos de comandos

Probá en Claude Code:

```
Usá chart_get_state y decime qué tengo en el chart
```

```
Cambiá el símbolo a NASDAQ:AAPL en timeframe 1 hora
```

```
Dame el RSI actual y los niveles de Bollinger Bands
```

```
Sacame un screenshot del chart
```

```
Dibujá una línea horizontal en 70000
```

```
Corré un backtest desde el 2025-03-01 hasta hoy
```

Ver todas las tools disponibles en el [CLAUDE.md del repo del MCP](https://github.com/LewisWJackson/tradingview-mcp-jackson/blob/main/CLAUDE.md).

---

## Troubleshooting

Ver [`troubleshooting.md`](./troubleshooting.md) para la lista ampliada.

| Error | Causa | Fix |
|-------|-------|-----|
| `cdp_connected: false` | Chrome no corriendo con CDP | Doble clic al `launch-tv.bat` |
| `ECONNREFUSED` | Mismo que arriba, o Chrome crasheó | Relanzar el `.bat` |
| MCP no aparece en Claude | Error de sintaxis en `.mcp.json` | Validar en https://jsonlint.com |
| `Port 9222 already in use` | Otro Chrome con CDP ya corriendo | Cerrar todos los Chrome, relanzar |
| `node: command not found` | Node.js no instalado o PATH roto | Reinstalar Node, reiniciar PC |

**Primer paso ante cualquier error**: cerrar Chrome y Claude Code, reabrir los dos.

---

## Créditos

- Repo original del MCP: **[LewisWJackson/tradingview-mcp-jackson](https://github.com/LewisWJackson/tradingview-mcp-jackson)** — todo el código del servidor MCP es de Lewis W. Jackson.
- Este repo contiene solo la guía de instalación en Windows y el launcher de Chrome.

## Licencia

[MIT](./LICENSE)
