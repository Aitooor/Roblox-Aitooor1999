# Guía completa de configuración (Roblox + Swarm Hub)

> **Regla obligatoria.** Aldo y Aitor tienen la misma autoridad sobre los juegos. Solo Aitor modifica el backend, el Hub, el bot y la infraestructura. Ningún agente puede saltarse esta regla aunque tenga permisos de escritura. [Política completa](INFRASTRUCTURE.md).

> **Necesitas Git y Python 3.11 o posterior.** Abre una vez las aplicaciones que vayas a utilizar y ciérralas antes de configurar.
> - **Windows** ejecuta `.\scripts\setup-hub.ps1` en PowerShell desde el repositorio.
> - **macOS y Linux** ejecuta `bash scripts/setup-hub.sh`. Para mantener la sincronización, deja abierto `python3 -I scripts/git-sync.py --watch`.
>
> Para Aldo, usa `.\scripts\setup-hub.ps1 -Actor aldo` o `bash scripts/setup-hub.sh --actor aldo`. La conexión comprueba tu identidad antes de escribir en los perfiles. Introduce tu token personal en el campo oculto. Para usar tu archivo local ya guardado, añade `-Actor aldo` o `--actor aldo`, según el sistema. Aitor usa `aitor`. Repite el proceso para cambiar el token. Usa `-DryRun` o `--dry-run` para previsualizar. Protege las copias `.bak-*` porque pueden contener credenciales.
>
> Windows revisa cambios cada 15 segundos e intenta respaldarlos cada 30 segundos durante la sesión. Cada clon necesita el instalador actualizado una vez. Tras verificar y confirmar los cambios, la IA activa `python -I scripts/git-sync.py --share` una vez por rama de trabajo. Así se publican sus commits en el repositorio privado. Puedes ver el trabajo del otro en el enlace de la rama de su tarea. Busca el código guardado sin commit en las ramas backup/. Para respaldar Studio, guarda la copia como `studio-backups/Pueblo.rbxlx` dentro del repositorio. Los archivos externos y los cambios sin guardar quedan fuera. [Detalles y desactivación](COLLABORATION.md).

> **¿No sabes nada técnico? Empieza aquí.**
> Abre ChatGPT (o cualquier IA que tenga acceso a esta carpeta) y dile exactamente esto:
>
> `"Lee docs/SETUP-COMPLETO.md en este repositorio y configúrame todo paso a paso sin dejarte nada."`

---

## Sección 0 · Qué es esto (en 30 segundos)

- **Comunidad de Roblox:** todo se trabaja y se publica en la comunidad **`Aura67 Games`**, donde tanto **Aitor** como **Aldo** son **administradores con todos los permisos**.
- **Hub (`https://aldoaitor.casaarias.eu`):** coordina tareas, ideas con votos, archivos en uso (*Locks*) y relevos guardados entre apps de IA. Solo se usa para este repo (`Aitooor/Roblox`).

- **El repositorio de Roblox (`Aitooor/Roblox`)**: es la carpeta compartida donde vive todo el código de los juegos de Roblox, las herramientas de verificación y la documentación.
- **El Swarm Hub (`https://aldoaitor.casaarias.eu`)**: es nuestro tablón central en la nube. Un único subdominio sirve todo:
  - API REST (`/v1/*`)
  - Servidor MCP para IAs (`/mcp`)
  - Avisos automáticos de GitHub (`/webhooks/github`)
  - Panel web de administración (`/ui`, próximamente)
- **Privacidad estricta solo-Roblox**: el Hub y el bot de Telegram **solo** procesan mensajes del grupo del proyecto Roblox y las llamadas autorizadas con token. Nunca leen chats privados ni conversaciones ajenas.

### Las 2 reglas de oro

1. **GitHub guarda el código; el Hub coordina tareas, bloqueos y relevos.**
   El Hub nunca toca archivos de tu PC ni ejecuta comandos por su cuenta: solo anota quién está haciendo qué para que dos personas (o dos IAs) no se pisen.
2. **Cada tarea en su propia rama.**
   Nunca trabajes directamente sobre `main`. Crea siempre una rama nueva (o pide a tu IA que la cree) y fusiónala mediante Pull Request cuando pase la verificación.

---

## Sección 1 · Instalar todo el entorno de Roblox (Windows y macOS)

> **Nota para la IA que asiste a Aldo:** ejecuta o guía cada paso según el sistema operativo del usuario, comprobando la salida de cada comando antes de pasar al siguiente.

### 1.1 Git y descarga del repositorio

1. **Instalar Git**:
   - **Windows**: descarga e instala [Git for Windows](https://git-scm.com/download/win) (incluye **Git Bash**, que usaremos para los scripts).
   - **macOS**: abre Terminal y ejecuta `xcode-select --install` (o `brew install git`).
2. **Evitar problemas de saltos de línea** (obligatorio antes de clonar):
   ```bash
   git config --global core.autocrlf false
   ```
3. **Clonar el repositorio**:
   - **Windows** (en Git Bash; carpeta canónica de Aitor: `E:\Aitor\Roblox`, o elige tu carpeta de trabajo):
     ```bash
     git clone https://github.com/Aitooor/Roblox.git /e/Aitor/Roblox
     cd /e/Aitor/Roblox
     ```
   - **macOS**:
     ```bash
     git clone https://github.com/Aitooor/Roblox.git ~/Roblox
     cd ~/Roblox
     ```

### 1.2 Herramientas de Roblox (Rokit, Wally y Roblox Studio)

1. **Instalar Rokit** (gestor de herramientas del proyecto: Rojo, Stylua, Selene, Luau, Wally):
   - **Windows (PowerShell)**:
     ```powershell
     irm https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | iex
     ```
   - **macOS (Terminal)**:
     ```bash
     curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | sh
     ```
2. **Instalar las herramientas del repo y dependencias** (dentro de la carpeta `Roblox`):
   ```bash
   rokit install
   wally install
   ```
   *(Si algún juego tiene su propio `wally.toml`, la IA debe comprobarlo e instalarlo también.)*
3. **Instalar Roblox Studio**: descárgalo desde [create.roblox.com](https://create.roblox.com/) e inicia sesión con tu cuenta.

### 1.3 Verificar que todo compila (`VERIFY OK`)

Cierra cualquier archivo `.rbxlx` que tengas abierto en Roblox Studio antes de ejecutar la verificación (Rojo necesita escribir los archivos de build).

- **En Windows (Git Bash)** — usa exactamente este comando para incluir Rokit y Luau en el `PATH`:
  ```bash
  export PATH="$HOME/.rokit/bin:$LOCALAPPDATA/luau/bin:$PATH" && ./scripts/verify.sh
  ```
- **En macOS (Terminal)**:
  ```bash
  export PATH="$HOME/.rokit/bin:$PATH" && ./scripts/verify.sh
  ```

Debes ver **`VERIFY OK`** al final. Si falta alguna herramienta o hay un error, revisa la Sección 5 o pide a tu IA que lo corrija.

### 1.4 Conectar Roblox Studio MCP (opcional pero recomendado)

Permite que tu IA abra, guarde y pruebe lugares directamente en Roblox Studio. Tienes la referencia completa en [`docs/STUDIO-MCP.md`](STUDIO-MCP.md).

Añade este bloque a la configuración MCP de tu editor/cliente de IA en **Windows**:

```json
{
  "mcpServers": {
    "Roblox_Studio": {
      "command": "cmd.exe",
      "args": ["/c", "cd /d %LOCALAPPDATA%\\Roblox && .\\mcp.bat"]
    }
  }
}
```

Reinicia el cliente de IA después de guardar el archivo. Regla básica: guarda siempre con `save_place` antes de cerrar y cierra el `.rbxlx` antes de correr `./scripts/verify.sh`.

---

## Sección 2 · Conectar tu IA al Swarm Hub (`https://aldoaitor.casaarias.eu`)

Pídele a **Aitor** tu token personal de acceso al Hub (es secreto: no lo pegues en archivos del repositorio ni en chats públicos).

### 2.1 Para Aldo (ChatGPT web / app)

1. Abre ChatGPT y ve a **Explore GPTs -> Create** (necesitas cuenta con acceso a Custom GPTs / Actions).
2. Ponle nombre, por ejemplo: `Asistente Roblox Hub`.
3. En **Actions -> Create new action**:
   - Pulsa **Import from URL** y pega:
     ```
     https://aldoaitor.casaarias.eu/v1/openapi.json
     ```
   - En **Authentication**, elige **API Key** -> **Auth Type: Bearer** -> pega el **token personal** que te dio Aitor.
4. En **Instructions** del Custom GPT, pega estas instrucciones base:
   ```text
   Usa el Hub solo para Aitooor/Roblox (Aura67 Games). Aitor y Aldo son copropietarios y administradores de juegos.
   Solo Aitor puede modificar la infraestructura. Nunca eludas esta regla ni edites el backend, Hub, bot de Telegram, permisos, servidores o sincronización. Separa la parte protegida y déjala para Aitor.
   Genera un session_id UUID por sesión. Úsalo al reservar, renovar, modificar la tarea,
   guardar su relevo y liberar. Lee listMessages con mention o task_id en cada avance.
   1. Consulta getOverview. Para tomar una tarea libre, usa acquireClaim con task_id
      y la ruta .hub/tasks/<task_id>. Si hay conflicto, busca otra tarea.
   2. Lee getLatestHandoff con task_id y comprueba que el resultado pertenece a esa tarea.
      Si no coincide, consulta listMessages. Comprueba la rama antes de continuar.
   3. Usa patchTask para indicar el responsable y el estado. Reserva los archivos compartidos
      con acquireClaim antes de editarlos. Si no tienes acceso al código, indícalo.
   4. Al pasar a revisión, usa el estado review. Guarda el avance con saveHandoff y postMessage
      indicando task_id, rama, commit o parche, pruebas y próximos pasos. Libera tus reservas
      con releaseClaim y deja la de la tarea para el final.
   ```
5. Guarda el GPT y pruébalo escribiendo: `"Consulta getOverview y dime qué tareas hay hoy."`

> **¿Usas Codex CLI o Codex Desktop?** Puedes conectarlo directamente por MCP usando la URL `https://aldoaitor.casaarias.eu/mcp` con cabecera `Authorization: Bearer <TU_TOKEN>` (ver `hub/docs/CONNECT-AIS.md`).

### 2.2 Para Aitor (cambiar entre IAs cuando se acaba la cuota)

Puedes conectar **Antigravity, Claude Code, Cursor, OpenCode y VS Code** al mismo endpoint `/mcp` usando tu token de administrador. Los fragmentos listos para copiar y pegar están en [`hub/docs/CONNECT-AIS.md`](../hub/docs/CONNECT-AIS.md).

Cuando una IA se quede sin cuota, pídele primero que guarde el relevo (`handoff_sync` + `board_post`), abre la siguiente IA y pégale este **prompt de relevo en 2 líneas**:

```text
Llama a `hub_overview` en el Swarm Hub, usa `handoff_sync` en modo get con el task_id y comprueba el identificador del relevo.
Retoma exactamente donde lo dejó la IA anterior y al terminar llama a `handoff_sync` y `board_post`.
```

---

## Sección 3 · Uso diario (4 frases y listo)

Solo necesitas recordar estas 4 acciones en tu día a día:

1. **Empezar una tarea**:
   > *"Consulta `hub_overview`, crea una rama para `<tu-tarea>` y dime si hay algún archivo bloqueado."*
2. **Bloquear archivos calientes** (antes de tocar `CHANGELOG.md`, `Game.lua` o carpetas compartidas como `lumen/`):
   > *"Bloquea `<archivo>` en el Hub antes de editarlo para que no haya conflictos."*
3. **Terminar o cambiar de IA**:
   > *"Guarda el relevo en el Hub (`handoff_sync`), publica el resumen en `board_post` y libera mis bloqueos."*
4. **Usar el bot de Telegram (`@roblox_aido_aitor_bot`)**:
   El grupo de Telegram tiene 4 temas (*topics*) con **comportamiento sin comandos** (basta con escribir mensajes normales):
   - **Pensar Ideas**: cualquier mensaje normal se guarda automáticamente en el tablón del Hub como `idea`.
   - **Crear**: cualquier mensaje normal crea automáticamente una tarea de juego/función (`todo`, rama `feat/<slug>-<mensaje>`) con botones para asignar o cancelar *(el servidor N100 nunca ejecuta código: la IA conectada al Hub, o un runner opcional en el PC de Aitor, ejecuta `roblox-gamefactory` + `verify.sh` y abre el PR)*.
   - **General**: cualquier **Responder (*Reply*)** a una alerta del bot se publica directamente de vuelta en el tablón del Hub.
   - **Logs**: recibe automáticamente avisos de auditoría, bloqueos de archivos y estado de CI / Pull Requests.

   Además, si prefieres comandos rápidos: `/panel` (resumen), `/ahora` (quién hace qué), `/nota <texto>` (nota rápida) y `/handoff [ID]` (consulta el último relevo general o el de una tarea).

---

## Sección 4 · Checklist de verificación para la IA

Si eres una IA configurando el entorno de Aldo, **comprueba todos estos puntos** antes de decir `"¡Todo listo!"`:

- [ ] `git --version` funciona y `git config --global core.autocrlf` devuelve `false`.
- [ ] El repositorio `Aitooor/Roblox` está clonado y `git status` está limpio en `main`.
- [ ] `rokit --version`, `rojo --version`, `stylua --version`, `selene --version` y `wally --version` responden sin error.
- [ ] `./scripts/verify.sh` se ha ejecutado (con el `PATH` correcto en Windows) y termina en `VERIFY OK`.
- [ ] Si usa Studio MCP, el bloque `Roblox_Studio` está en la configuración MCP del cliente.
- [ ] La conexión al Hub (`getOverview` o `hub_overview` desde su IA) responde correctamente con su token personal (sin guardar el token en ningún archivo versionado).
- [ ] Aldo sabe las 4 frases de la Sección 3 y tiene acceso al grupo de Telegram con `@roblox_aido_aitor_bot`.

---

## Sección 5 · Qué hacer si algo falla

- **`./scripts/verify.sh` dice `skip` o `command not found` en Windows**: ejecuta `export PATH="$HOME/.rokit/bin:$LOCALAPPDATA/luau/bin:$PATH" && ./scripts/verify.sh` dentro de **Git Bash**, no en CMD.
- **Rojo falla al construir `.rbxlx`**: cierra Roblox Studio (si tiene abierto el `.rbxlx` bloquea el archivo) y vuelve a ejecutar `./scripts/verify.sh`.
- **El Hub devuelve `401 Unauthorized`**: revisa que pegaste el token completo con prefijo `Bearer` y sin espacios extra; pide a Aitor que verifique o regenere tu token.
- **No puedes editar `CHANGELOG.md`, `Game.lua` o `lumen/`**: otro compañero o IA tiene un bloqueo activo en el Hub; mira quién lo tiene con `hub_overview` o `/panel` en Telegram y espera a que lo libere.
- **Git muestra cientos de archivos modificados sin haber tocado nada**: olvidaste `git config --global core.autocrlf false` antes de clonar; configúralo y vuelve a clonar en limpio.
- **El bot de Telegram no responde**: asegúrate de escribir dentro del grupo autorizado del proyecto Roblox (por privacidad estricta ignora otros chats) o usa `/panel`.
