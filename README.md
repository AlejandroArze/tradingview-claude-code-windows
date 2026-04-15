# TradingView + Claude Code en Windows

Guía para conectar **TradingView** a **Claude Code** en Windows, salteando el problema de la app de Microsoft Store.

> **TL;DR**: La app de TradingView en Windows viene por Microsoft Store y no acepta los flags de debugging que el MCP necesita. Solución: Chrome con la versión web. Funciona igual.

📺 **Video tutorial**: [link acá cuando subas]

---

## Qué vas a poder hacer

Una vez configurado, le hablás a Claude en español y controla TradingView:

- *"¿Qué ticker tengo abierto y cómo está el RSI?"*
- *"Cambiá a NASDAQ:AAPL en timeframe 1 hora"*
- *"Dame los niveles que dibujó mi indicador de Pine"*
- *"Sacame un screenshot del chart"*
- *"Corré un backtest en replay desde el 1 de marzo"*

68 tools disponibles — ver [lista completa](https://github.com/LewisWJackson/tradingview-mcp-jackson/blob/main/CLAUDE.md).

---

## Por qué no sirve la app de Microsoft Store

- TradingView Desktop por dentro es **Electron** (Chromium empaquetado).
- Claude la controla vía **Chrome DevTools Protocol (CDP)**, que requiere arrancar con `--remote-debugging-port=9222`.
- Las apps de **Microsoft Store (MSIX/UWP)** descartan esos flags al arrancar → la puerta nunca abre.
- El instalador `.exe` directo **ya no existe**: `tradingview.com/desktop` redirige a la Store.
- **Solución**: Chrome normal + TradingView web. El MCP no nota la diferencia — es el mismo JavaScript por debajo.

---

## Instalación (tardás 5 minutos)

### Lo único que tenés que hacer a mano

1. **Instalar Claude Code** si no lo tenés. Bajalo de la web oficial de Anthropic. Loguearte.
2. **Crear una cuenta gratis de TradingView** en https://www.tradingview.com — plan Free alcanza.

### Todo lo demás lo hace Claude

1. Abrí Claude Code.
2. Abrí el archivo [`PROMPT.md`](./PROMPT.md) de este repo.
3. **Copiá todo el bloque entre `---INICIO---` y `---FIN---`**.
4. Pegalo en Claude Code y mandá.
5. Claude va a:
   - Chequear qué tenés instalado (Chrome, Node.js, Git).
   - Instalar automáticamente lo que falte vía `winget`.
   - Clonar el servidor MCP en tu Escritorio.
   - Correr `npm install`.
   - Crear `launch-tv.bat` en tu Escritorio.
   - Configurar `%USERPROFILE%\.mcp.json`.

Cuando termine, te va a decir los últimos pasos manuales (logueo en TradingView + reinicio de Claude Code).

### Verificación final

1. **Doble clic a `launch-tv.bat`** (que Claude te creó en el Escritorio).
2. En la ventana de Chrome que se abre, **logueate en TradingView** (solo la primera vez) y abrí cualquier chart.
3. **Reiniciá Claude Code** por completo (bandeja del sistema → Quit → reabrir).
4. En un chat nuevo, escribí:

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

¡Listo, estás conectado!

---

## Uso diario

1. Prender la PC.
2. **Doble clic a `launch-tv.bat`** → se abre Chrome con TradingView (ya logueado).
3. Abrir Claude Code.
4. Listo.

**FAQ rápido**:

- *¿Tengo que dejar Chrome abierto?* → Sí, mientras uses el MCP.
- *¿Tengo que re-loguearme cada vez?* → No, el perfil se guarda en `%USERPROFILE%\tv-cdp-profile`.
- *¿Puedo usar mi Chrome normal en paralelo?* → Sí, son perfiles separados.

---

## Ejemplos de comandos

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

Ver todas las tools en el [CLAUDE.md del repo del MCP](https://github.com/LewisWJackson/tradingview-mcp-jackson/blob/main/CLAUDE.md).

---

## Fallbacks si algo falla

- **Setup automático con script** (sin usar Claude): doble clic a [`setup.bat`](./setup.bat).
- **Instalación 100% manual**: ver [MANUAL.md](./MANUAL.md).

---

## Troubleshooting

Ver [`troubleshooting.md`](./troubleshooting.md).

| Error | Fix rápido |
|-------|------------|
| `cdp_connected: false` | Doble clic al `launch-tv.bat` |
| `ECONNREFUSED` | Relanzar el `.bat` |
| MCP no aparece en Claude | Validar `%USERPROFILE%\.mcp.json` en https://jsonlint.com |
| `Port 9222 already in use` | Cerrar todos los Chrome, relanzar |
| Claude dice "no tengo permisos para winget" | Correr Claude Code como administrador |

---

## Créditos

- Servidor MCP: **[LewisWJackson/tradingview-mcp-jackson](https://github.com/LewisWJackson/tradingview-mcp-jackson)** — todo el código del MCP es de Lewis W. Jackson.
- Este repo: guía de instalación en Windows + prompt de setup + launcher.

## Licencia

[MIT](./LICENSE)
