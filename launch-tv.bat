@echo off
REM Launcher de Chrome con CDP para conectar TradingView web a Claude Code.
REM Doble clic para arrancar. Dejá la ventana abierta mientras uses el MCP.

set CHROME="C:\Program Files\Google\Chrome\Application\chrome.exe"
set PROFILE=%USERPROFILE%\tv-cdp-profile

start "" %CHROME% --remote-debugging-port=9222 --user-data-dir="%PROFILE%" --no-first-run --no-default-browser-check "https://www.tradingview.com/chart/"
