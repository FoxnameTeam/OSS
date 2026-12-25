# External Services, Remotes and Hooks

All network destinations, game remotes, hooks, and hardware overlay APIs used across [`src/`](../src/) (bundled into [`main.luau`](../main.luau)).

## Network

| Target | Module | Purpose |
| --- | --- | --- |
| WindUI Mirror Fallbacks (`raw.githubusercontent.com`, `fastly.jsdelivr.net`, `cdn.jsdelivr.net`, `github.com releases`) | `src/ui_window.luau` | UI library loader with multi-source download retries and raw-source disk caching (`Foxname/WindUI_cache.lua`). Only reached if local cache is absent or corrupt. |
| `raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua` | `src/features/visual_helpers.luau`, `src/features/xray_icons.luau` | Lucide icon module (`loadstring`). |
| `raw.githubusercontent.com/FoxnameTeam/OSS/main/Murder-Mystery-2/icons/<file>` | `src/features/xray_icons.luau` | Mobile touch button PNG icons (stored in [icons/](../icons)). Guarded by local disk validation (`isfile` + PNG magic byte check). |
| `raw.githubusercontent.com/FoxnameTeam/OSS/main/Murder-Mystery-2/main.luau` | `src/features/server_hop.luau` | Script re-execution URL for server hops and kick recovery (`queue_on_teleport`). |
| `discord.com/api/v10/invites/v8ZPq4y2nD` | `src/ui_window.luau` | Community member counts and guild metadata. |
| `cdn.discordapp.com/icons/<id>/<icon>.png?size=1024` | `src/ui_window.luau` | Discord server icon displayed on the community tab paragraph. |
| `games.roblox.com/v1/games/<id>/servers/Public` | `src/features/server_hop.luau` | Public server browser API for server hopping and kick recovery (via `ctx.resolveHttpRequest`). |
| `roblox.com/headshot-thumbnail/...` | `src/features/coinfarm/webhook.luau` | Avatar preview for Discord webhook embeds. |
| User-configured Discord Webhook | `src/features/coinfarm/webhook.luau`, `src/tabs/combat_and_farm.luau` | Optional coin farm status notifications. |

## Hardware Overlays (Potassium / Drawing APIs)

| API | Module | Purpose |
| --- | --- | --- |
| `DrawingImmediate.GetPaint` / `DrawingImmediate.Line` | `src/features/movement_fling.luau` | Direct GPU hardware rendering for ESP snaplines without GuiObject allocations or ScreenGui canvas dirtying. |
| `DrawingImmediate.GetPaint` / `DrawingImmediate.Circle` | `src/features/aim.luau` | Direct GPU hardware rendering for Aimlock FOV circle with smooth rainbow color cycling. |
| `Drawing.new("Line")` / `Drawing.new("Circle")` | `src/features/movement_fling.luau`, `src/features/aim.luau` | Standard executor Drawing fallback when `DrawingImmediate` is unavailable. |
| GuiObject `Frame` + `UIStroke` | `src/features/movement_fling.luau`, `src/features/aim.luau` | Universal fallback for executors without native Drawing APIs. |

## Removed External Calls & Checks

- **Ban list & HWID telemetry**: Stripped. The script does not read `gethwid()` or query ban lists.
- **Inventory rarity scanner / payload loader**: Stripped. Remote inventory payload queries have been deleted.
- **Admin action tracking**: `Hub.ProcessedAdminActions` and third-party release URLs replaced with standard open-source repository endpoints.

## Game Remotes

| Path | Module | Purpose |
| --- | --- | --- |
| `ReplicatedStorage.Remotes.Inventory.GetProfileData` | `src/features/progression.luau` | Read player level and profile XP. |
| `ReplicatedStorage.Remotes.Inventory.Prestige` | `src/features/progression.luau` | Auto Prestige event trigger. |
| `ReplicatedStorage.Remotes.*.CoinCollected` | `src/features/roles_and_esp.luau` | Coin collection listener in farm engine. |
| `ReplicatedStorage.Remotes.*.LoadingMap` | `src/features/roles_and_esp.luau` | Map change detection. |
| Fake Bomb `.Remote` | `src/features/touch_buttons.luau` | Bomb Jump launch impulse. |
| `playSong` | `src/features/animations.luau` | FE Radio playback remote. |
| `ReplicatedStorage.GetIcons` (instantiated by script) | `src/ui_window.luau` | Client-side icon resolution bridge. |

## Metamethod Hooks

| Module | Hook | Purpose |
| --- | --- | --- |
| `src/bootstrap.luau` | `hookmetamethod(game, "__namecall", ...)` | Single unified `__namecall` hook installed once per session via `ensureNamecallHook()` (`foxnameMM2Runtime.namecallHooked`), with an `inHook` re-entrancy guard, zero-allocation fast path, and `setnamecallmethod` restoration. |
| `src/features/animations.luau` | `namecallHandlers.emote` | Emote synchronization (`PlayEmote`, `PlayEmoteAndGetAnimTrackById`) routed through the unified hook. |
| `src/features/aim.luau` | `namecallHandlers.shoot` | Silent aim `Shoot:FireServer` redirection routed through the unified hook. Active only when `silentAimSupported` and `Hub.AimEnabled` are true. |

The unified dispatcher guards re-entrancy and skips executor calls via `checkcaller()` on silent aim and emote ID interception.
