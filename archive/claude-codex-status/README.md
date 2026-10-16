# Claude / Codex sketchybar status (archived)

Este directorio guarda todo lo necesario para volver a mostrar el estado de
Claude Code y Codex CLI (trabajando / esperando atención / terminado) como
íconos en sketchybar, con notificaciones de macOS incluidas.

Se sacó del sistema el 2026-08-15 porque CodeIsland ya cubre esa función.
Nada de esto se borró para siempre: seguí los pasos de abajo para
reimplementarlo tal cual estaba.

## Qué hay acá

- `plugins/` — los 13 scripts (`claude_status_*.sh`, `codex_status_*.sh`)
  que antes vivían en `.config/sketchybar/plugins/`.
- `sketchybarrc.snippet` — el bloque que agregaba los items `claude_gap`,
  `claude_icon`, `claude_alert`, `claude_card` y sus equivalentes de codex
  a `sketchybarrc`.
- `claude-settings-hooks.json` — los hooks de `~/.claude/settings.json`
  que llamaban a los scripts de arriba (incluye las notificaciones de
  macOS "Claude necesita tu atención" / "Claude terminó su tarea").
- `codex-hooks.json` — lo mismo para `~/.codex/hooks.json`.

## Cómo restaurarlo

1. **Scripts**: copiar todo `plugins/*.sh` de vuelta a
   `~/.dotfiles/.config/sketchybar/plugins/` (o hacer symlink si preferís).

   ```bash
   cp archive/claude-codex-status/plugins/*.sh \
      .config/sketchybar/plugins/
   ```

2. **sketchybarrc**: abrir `.config/sketchybar/sketchybarrc` y pegar el
   contenido de `sketchybarrc.snippet` justo antes de la línea:

   ```
   sketchybar --add bracket spaces.internal '/space\.internal\..*/' \
   ```

   (ese era el lugar exacto de donde se sacó). Después:

   ```bash
   /opt/homebrew/bin/sketchybar --reload
   ```

3. **Hooks de Claude**: fusionar `claude-settings-hooks.json` dentro de
   `~/.claude/settings.json`, dentro de la clave `"hooks"`. Cada evento
   (`Notification`, `PreToolUse`, `Stop`, `UserPromptSubmit`) ya existe en
   tu `settings.json` actual con otras entradas (AgentPeek, OpenIsland,
   CodeIsland, vibe-island) — **agregá los objetos de acá a esas listas,
   no reemplaces el array entero**. Por ejemplo, para `Notification`, el
   array final debe tener tanto las entradas que ya estaban como las dos
   de este archivo (`permission_prompt` e `idle_prompt`).

   Podés editarlo a mano, o con `jq`:

   ```bash
   jq -s '
     .[0] as $settings | .[1].hooks as $restore |
     $settings | .hooks.Notification += $restore.Notification
               | .hooks.PreToolUse += $restore.PreToolUse
               | .hooks.Stop += $restore.Stop
               | .hooks.UserPromptSubmit += $restore.UserPromptSubmit
   ' ~/.claude/settings.json \
     archive/claude-codex-status/claude-settings-hooks.json \
     > /tmp/settings.json.new
   mv /tmp/settings.json.new ~/.claude/settings.json
   ```

4. **Hooks de Codex**: mismo procedimiento con `codex-hooks.json` sobre
   `~/.codex/hooks.json` (eventos `PermissionRequest`, `Stop`,
   `UserPromptSubmit`, `PreToolUse`).

   ```bash
   jq -s '
     .[0].hooks as $hooks | .[1].hooks as $restore |
     {hooks: (
       $hooks | .PermissionRequest += $restore.PermissionRequest
              | .Stop += $restore.Stop
              | .UserPromptSubmit += $restore.UserPromptSubmit
              | .PreToolUse += $restore.PreToolUse
     )}
   ' ~/.codex/hooks.json \
     archive/claude-codex-status/codex-hooks.json \
     > /tmp/hooks.json.new
   mv /tmp/hooks.json.new ~/.codex/hooks.json
   ```

5. Reiniciar cualquier sesión de Claude Code / Codex CLI abierta para que
   tomen los hooks nuevos.

## Notas

- Los scripts usan `$TMPDIR/claude-sketchybar.state` (y el equivalente de
  codex) para no mostrar dos veces la notificación de "terminado" después
  de un estado de "atención". Si restaurás solo una parte (por ejemplo
  los íconos sin las notificaciones), replicá esa lógica si te importa
  ese comportamiento.
- `claude_status_tick.sh` / `codex_status_tick.sh` no estaban conectados
  a ningún hook activo al momento de archivar esto — quedaron ahí porque
  ya estaban en el repo antes.
