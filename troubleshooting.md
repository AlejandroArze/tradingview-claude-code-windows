# Troubleshooting

Lista ampliada de errores comunes y cómo resolverlos.

---

## `cdp_connected: false` al correr `tv_health_check`

**Causa**: Chrome no está corriendo con CDP, o se cerró la ventana.

**Fix**:
1. Doble clic al `launch-tv.bat`.
2. Esperar que cargue TradingView.
3. Verificar abriendo `http://localhost:9222/json/version` en la misma ventana de Chrome → debe devolver JSON.
4. Volver a correr `tv_health_check` en Claude.

---

## `ECONNREFUSED` en cualquier tool del MCP

**Causa**: el puerto 9222 no está escuchando.

**Fix**: mismo que arriba — relanzar el `.bat`.

Si el `.bat` parece ejecutarse pero Chrome no abre:
- Abrir el `.bat` con Notepad y verificar que la ruta a `chrome.exe` sea correcta.
- Si Chrome está en otro lado, ajustar la línea `set CHROME=...`.
- Rutas comunes alternativas:
  - `C:\Program Files (x86)\Google\Chrome\Application\chrome.exe`
  - `%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe`

---

## El MCP `tradingview` no aparece en Claude Code

**Causa**: error de sintaxis en `%USERPROFILE%\.mcp.json`, o el path al server está mal.

**Fix**:

1. Abrir `%USERPROFILE%\.mcp.json` y copiar el contenido.
2. Pegarlo en https://jsonlint.com → "Validate JSON".
3. Si hay error de syntax, corregirlo (suele ser comas faltantes o barras simples).
4. Verificar que el path en `args` sea correcto y use **dobles barras** (`\\`):
   ```json
   "args": ["C:\\Users\\tu_user\\Desktop\\tradingview-mcp-jackson\\src\\server.js"]
   ```
5. Verificar que el archivo exista:
   ```cmd
   dir "C:\Users\tu_user\Desktop\tradingview-mcp-jackson\src\server.js"
   ```
6. Cerrar Claude Code completamente (bandeja del sistema → Quit) y reabrir.

---

## `Port 9222 already in use` o Chrome no abre

**Causa**: ya hay un proceso usando el puerto 9222.

**Fix**:

1. Cerrar todas las ventanas de Chrome.
2. Abrir Task Manager (Ctrl + Shift + Esc) y matar cualquier proceso `chrome.exe` residual.
3. En `cmd`, verificar que el puerto esté libre:
   ```cmd
   netstat -ano | findstr :9222
   ```
   Si devuelve algo, tomá el PID de la última columna y matalo:
   ```cmd
   taskkill /F /PID <el_numero>
   ```
4. Relanzar el `.bat`.

---

## `node: command not found` o `'node' is not recognized`

**Causa**: Node.js no está instalado, o el PATH no está refrescado.

**Fix**:
1. Cerrar el `cmd` actual y abrir uno **nuevo** (el PATH no se refresca en ventanas ya abiertas).
2. Si sigue sin andar: `where node` — si no devuelve path, Node no está instalado o no se agregó al PATH.
3. Reinstalar Node desde https://nodejs.org/ (versión LTS), asegurándose de dejar tildada la opción "Add to PATH".
4. Reiniciar la PC si después de reinstalar sigue fallando.

---

## `git: command not found`

Mismo diagnóstico que Node, pero con Git. Reinstalar desde https://git-scm.com/download/win.

---

## `npm install` falla con errores de permisos o network

**Causas comunes**:
- Antivirus bloquea la escritura en `node_modules`.
- Firewall corporativo filtra el registro npm.

**Fix**:
1. Desactivar temporalmente el antivirus y reintentar.
2. Si es una PC de trabajo con proxy corporativo:
   ```cmd
   npm config set proxy http://proxy.tu-empresa:puerto
   npm config set https-proxy http://proxy.tu-empresa:puerto
   ```
3. Si nada funciona, probar desde una red WiFi diferente (ej. hotspot del celular).

---

## Claude dice "MCP tradingview disconnected"

**Causa**: el proceso `node src/server.js` crasheó.

**Fix**:
1. Reiniciar Claude Code.
2. Si persiste, correr manualmente el server para ver el error:
   ```cmd
   cd %USERPROFILE%\Desktop\tradingview-mcp-jackson
   node src/server.js
   ```
   El error suele ser obvio (ej. "Cannot find module 'X'" → correr `npm install` de nuevo).

---

## TradingView me desloguea seguido

**Causa**: Windows está limpiando el perfil de Chrome por alguna razón.

**Fix**:
1. Verificar que el perfil esté en `%USERPROFILE%\tv-cdp-profile` (no en `%TEMP%`). Abrir el `.bat` y chequear la línea `set PROFILE=...`.
2. Excluir esa carpeta del Storage Sense de Windows si lo tenés activo.
3. Si usás limpiadores tipo CCleaner, agregá la carpeta del perfil a la lista de exclusiones.

---

## Las tools de Pine Script fallan

**Causa**: el panel de Pine Editor no está abierto.

**Fix**: desde Claude, correr primero:
```
Usá ui_open_panel con el panel "pine-editor" y state "open"
```

Después intentar las tools de Pine.

---

## No encuentro mi error acá

1. Corré el server manualmente para leer el error completo:
   ```cmd
   cd %USERPROFILE%\Desktop\tradingview-mcp-jackson
   node src/server.js
   ```
2. Abrí un issue en este repo con:
   - El mensaje de error exacto.
   - Qué comando de Claude estabas usando.
   - Output de `node --version`, `npm --version`, `git --version`.
