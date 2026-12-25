# Murder Mystery 2 – Script Docs

Documentation for `Murder-Mystery-2`, a modular Luau script built on [WindUI](https://github.com/Footagesus/WindUI). Source modules live in [`src/`](../src/) and bundle into [`main.luau`](../main.luau) via [darklua](https://github.com/seaofvoices/darklua) and [StyLua](https://github.com/JohnnyMorganz/StyLua).

| Doc | What it covers |
| --- | --- |
| [code-map.md](code-map.md) | Module layout across `src/` and what each file owns |
| [features.md](features.md) | Every UI option, per tab, with its source module |
| [configuration.md](configuration.md) | Flags, configs, touch buttons, themes, and asset caching |
| [external-services.md](external-services.md) | Network calls, game remotes, metamethod hooks, and hardware overlay APIs |

## Requirements

An executor that provides:

| Needed for | Globals |
| --- | --- |
| Loading UI and assets | `loadstring`, `game:HttpGet` |
| Webhook, server hop, compatibility report | `request` / `http_request` / `syn.request` |
| Configs & asset cache | `readfile`, `writefile`, `isfile`, `makefolder` |
| Clipboard | `setclipboard` (or `setrbxclipboard`) |
| Silent aim, emote sync | `hookmetamethod`, `getnamecallmethod`, `checkcaller`, `newcclosure` |
| Server hop persistence | `queue_on_teleport` |
| Hardware overlays (optional) | `DrawingImmediate` (Potassium) or `Drawing` |
| Safe GUI container (optional) | `gethui` |

Missing hook functions disable only the features that need them. The **UNC / sUNC** tab shows what your executor supports. Xeno is detected by name and is treated as hook-unsupported.

## How the script runs

1. [`src/init.luau`](../src/init.luau) initializes the shared `ctx` table and loads modules in order.
2. [`src/bootstrap.luau`](../src/bootstrap.luau) shows a "Script is loading" notification and sets up frame budgeting, identity helpers, and the unified `__namecall` hook.
3. [`src/ui_window.luau`](../src/ui_window.luau) guards against double execution through `genv.__FoxnameMM2Runtime`. Minimizing keeps the instance active; closing (destroying) the window tears down the session via `Window:OnDestroy` so the script can be re-executed cleanly.
4. Loads raw upstream WindUI from disk cache (`Foxname/WindUI_cache.lua`, bypassing legacy pre-patched caches via `isRawWindUI`), falling back to multi-mirror network requests only if local cache is absent or corrupt.
5. Preloads core assets (fonts, glass spritesheets, squircles, and window backgrounds) asynchronously via `ContentProvider:PreloadAsync` and patches WindUI in memory before compiling.
6. Builds the window and all tabs using a cooperative frame budget (`budgetYield`).
7. Initializes `Hub` state ([`src/hub_state.luau`](../src/hub_state.luau)), feature modules (`src/features/`), and tab UIs (`src/tabs/`).
8. [`src/runtime.luau`](../src/runtime.luau) wires `Window:OnDestroy` cleanup, restores config values via `Hub.ApplyAutoLoadConfig`, starts background loops, and shows "Welcome user!" once startup data is ready.

## Editing & building

- Always edit modules under `src/`, never hand-edit `main.luau`.
- Rebuild, format, and syntax-check from `Murder-Mystery-2/`:
  ```bash
  darklua process -c .darklua.json src/init.luau main.luau
  stylua --config-path stylua.toml src main.luau
  luau-compile --binary main.luau > /dev/null
  ```
- Search by UI `Title = "..."` or `Flag = "..."` across `src/` to jump straight to any control.
