# Code Map

Module map for [`src/`](../src/), bundled into [`main.luau`](../main.luau) using [`darklua`](../.darklua.json) (`retain_lines`) and formatted with [`stylua.toml`](../stylua.toml).

## Core & Bootstrap

| Module | Purpose |
| --- | --- |
| [`src/init.luau`](../src/init.luau) | Entry point; initializes `ctx`, aborts cleanly if `ui_window` exits early, and loads every module in order. |
| [`src/bootstrap.luau`](../src/bootstrap.luau) | Loading notification, `genv` helpers, `budgetYield()`, unified `ensureNamecallHook()`, `runAtGameIdentity`, `waitForGameUIReady`, and `safeRequire`. |
| [`src/ui_window.luau`](../src/ui_window.luau) | Executor detection, single-instance guard (`__FoxnameMM2Runtime` + `window.Destroyed` check), `ctx.resolveHttpRequest`, WindUI disk cache + in-memory patcher, `Window` and `Tabs` creation, Discord & UNC/sUNC tabs. |
| [`src/hub_state.luau`](../src/hub_state.luau) | Services, tracked connection manager (`trackConn`, `cleanupDeadConns`, `disconnectAllConns`), `Hub` defaults, `Hub.TouchButtons`, `Hub.AvoidMurderer`, `Hub.AutoMapVote`. |
| [`src/runtime.luau`](../src/runtime.luau) | `Window:OnDestroy` full session teardown, infinite jump, `Hub.ApplyAutoLoadConfig`, periodic cleanup loop, and welcome notification. |

## Coin Farm (`src/features/coinfarm/`)

| Module | Purpose |
| --- | --- |
| [`core.luau`](../src/features/coinfarm/core.luau) | Stats/XP sync, `StartXPFarmWait`, `ReleaseTravelNoclip`, `EnforceTravelNoclip`, `EnableUnder`/`DisableUnder`, `InterruptForManualTeleport`, `GetPlayableFloorAnchor`, `GetSafeHoverCFrame`, `MaintainPreCoinHover`, `Hub.GetLobbyCFrame`. |
| [`map_coins.luau`](../src/features/coinfarm/map_coins.luau) | Map resolution (`ResolveMap`), role sync, `IsLocalPlayerInRound`, map spawn helpers, coin indexing, nearest/contested coin selection, bag count tracking. |
| [`round.luau`](../src/features/coinfarm/round.luau) | End-round actions (shooting, sheriff fling, murderer fling), `OnRoundStarted`, `OnCoinsStarted`, round-end state resets. |
| [`lobby_farm.luau`](../src/features/coinfarm/lobby_farm.luau) | `Teleport`, `TouchCoin`, `GetTargetPosition`, `PrecalculateNextCoin`, `MoveToCoin`, `LobbyFarmCycle`, and `StealthFarmCycle` (underground safe-anchor pop-up farming). |
| [`worker.luau`](../src/features/coinfarm/worker.luau) | Main Coin Farm worker loop dispatching `CFrame`, `Tween`, `Lobby`, and `Stealth` modes with error recovery. |
| [`controls.luau`](../src/features/coinfarm/controls.luau) | Black screen overlay, 3D rendering toggle, server-hop resume state (`ApplyResume`), Coin Farm enable/disable lifecycle. |
| [`webhook.luau`](../src/features/coinfarm/webhook.luau) | Discord webhook embed formatting and dispatch for bag-full and server-hop reports. |

## Feature Modules (`src/features/`)

| Module | Purpose |
| --- | --- |
| [`progression.luau`](../src/features/progression.luau) | Auto prestige (`Remotes.Inventory.Prestige`) and automatic seasonal reward claiming. |
| [`touch_style.luau`](../src/features/touch_style.luau) | Shared styling and layout helpers for mobile touch buttons. |
| [`visual_helpers.luau`](../src/features/visual_helpers.luau) | Safe GUI parent (`getSafeGuiParent`), ESP role colors, Lucide cursor helpers. |
| [`movement_fling.luau`](../src/features/movement_fling.luau) | 3-tier hardware overlay line renderer (`DrawingImmediate` -> `Drawing` -> `Frame`), noclip, and fling routines. |
| [`roles_and_esp.luau`](../src/features/roles_and_esp.luau) | Role state listeners (`CoinCollected`, `LoadingMap`), player/gun/coin ESP lifecycle, mobile round timer. |
| [`server_hop.luau`](../src/features/server_hop.luau) | `queue_on_teleport` persistence, `FetchServerCandidates`, `TryServerTeleport`, low-player/timer/anti-bot hopping, and Invalid Position (Error Code 267) + `ErrorPrompt` auto-reconnect. |
| [`xray_icons.luau`](../src/features/xray_icons.luau) | XRay transparency toggle and cached icon loader from `icons/`. |
| [`touch_buttons.luau`](../src/features/touch_buttons.luau) | Floating draggable mobile action buttons (`Aimlock`, `XRay`, `Fly`, `Noclip`, `Wall Glitch`, `Get Gun`, `Bomb Jump`, `Throw Knife`, `Auto Shoot`). |
| [`invisibility.luau`](../src/features/invisibility.luau) | Seat-offset invisibility routine. |
| [`animations.luau`](../src/features/animations.luau) | Emote list merging, emote sync (`namecallHandlers.emote`), speed slider, instant gun pickup. |
| [`esp_render.luau`](../src/features/esp_render.luau) | Per-frame ESP rendering loop (boxes, tracers, nametags, 360 arrows, gun ESP). |
| [`movement.luau`](../src/features/movement.luau) | WalkSpeed, JumpPower, speed glitch, flight controller, anti-fling, jerk. |
| [`teleports_and_vote.luau`](../src/features/teleports_and_vote.luau) | Quick teleports (with `InterruptForManualTeleport`), `runAutoMapVoteCycle`, Throw Knife (`Behind Walls` raycast origin), Teleports tab UI. |
| [`aim.luau`](../src/features/aim.luau) | 3-tier hardware overlay FOV circle, smooth camera aimlock, and silent aim (`namecallHandlers.shoot`). |
| [`auto_shoot.luau`](../src/features/auto_shoot.luau) | Sheriff auto-shoot prediction, target part selection, reload retry, and safezone return. |

## Tab UIs (`src/tabs/`)

| Module | Purpose |
| --- | --- |
| [`radio.luau`](../src/tabs/radio.luau) | Radio tab UI (FE / local audio playback, search, volume). |
| [`esp.luau`](../src/tabs/esp.luau) | Visuals tab ESP controls and colorpickers. |
| [`world_visuals.luau`](../src/tabs/world_visuals.luau) | Crosshair tab and Visuals tab world effects (XRay, shaders, skybox, fog, snow). |
| [`combat_and_farm.luau`](../src/tabs/combat_and_farm.luau) | Combat tab (Aim & Sheriff) and Farm tab (Coin Farm modes, speed, targeting, end-round, server hop, webhook). |
| [`event_box.luau`](../src/tabs/event_box.luau) | Farm tab seasonal event box auto-buyer. |
| [`localplayer.luau`](../src/tabs/localplayer.luau) | Player tab UI (movement, noclip, fly, infinite jump, invisibility). |
| [`misc_and_combat.luau`](../src/tabs/misc_and_combat.luau) | Misc tab and Combat Murderer section (spinbot, hitbox expander, avoid murderer, fling, knife aura, Throw Knife button). |
| [`settings.luau`](../src/tabs/settings.luau) | Settings tab UI (auto execute, auto save/load, config manager, button theme, WindUI themes, custom background). |

## Removed in OSS Release

1. **Placeholder globals**: Dummy anti-tamper functions stripped.
2. **Ban list subsystem**: Obfuscated HWID hashing, expiration checking, and background kick loops removed.
3. **Startup inventory scanner / payload executor**: Removed external payload scanning.
4. **Admin globals**: Removed `Hub.ProcessedAdminActions` and hardcoded `ownerUserId` bypasses.
5. **Decoupled assets**: Mobile button icons pull directly from the repository's `icons/` folder.
