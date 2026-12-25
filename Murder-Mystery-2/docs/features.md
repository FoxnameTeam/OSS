# Features

Reference for all in-game options per tab.

## Discord / UNC / sUNC (`src/ui_window.luau`)

| Option | Notes |
| --- | --- |
| Foxname Community | Real-time member count, presence count, and server icon from Discord invite API. |
| Copy Discord Invite / Refresh Info | Copies community invite link and refreshes stats. |
| Executor & Feature Support | Diagnostic table displaying which executor environment APIs are supported. |

## Visuals (`src/tabs/esp.luau`, `src/tabs/world_visuals.luau`)

| Option | Notes |
| --- | --- |
| Player ESP & ESP Style | Highlights character models by match role (Innocent, Sheriff, Murderer, Zombie). |
| Line ESP, Nametag ESP, 360 ESP | Tracers (3-tier hardware overlay: `DrawingImmediate` -> `Drawing` -> `Frame`), player name tags with distance, screen-edge indicators. |
| Gun ESP, Dropped Gun Notify | Highlights dropped Sheriff gun and sends UI notifications. |
| Bullet Tracer | Colored tracers with custom duration. |
| Coin ESP | Highlight outline for spawned coins (`ESP_Coin`). |
| XRay | Makes obstruction parts semi-transparent (`xrayTransparency = 0.72`). Includes mobile button. |
| Shaders & Atmosphere | Shader presets, specular scale, skybox, snowflake density, and fog density. |

## Crosshair (`src/tabs/world_visuals.luau`)

Custom crosshair rendering with Lucide icon cursor support, size adjustment, and RGB color cycles.

## Combat (`src/tabs/combat_and_farm.luau`, `src/tabs/misc_and_combat.luau`)

### Aim
- **Aim Style**: Smooth camera tracking or silent aim metamethod interception.
- **Controls**: FOV circle slider (3-tier hardware overlay: `DrawingImmediate` -> `Drawing` -> `Frame`), wall check toggle, role constraint ("Only Aim While Sheriff"), prediction factor.
- **Mobile Action**: Dedicated Aimlock touch button with draggable positioning.

### Sheriff
- Auto-shoot trigger with customizable target body part (Head/Torso), multi-attempt reload retry, clear-shot fallback, and safezone return.
- On-screen touch button and keyboard keybind activation.

### Murderer
- **Throw Knife Button**: On-screen action touch button with draggable positioning, direct toggle synchronization, and `Behind Walls` raycast-validated throw origin aiming.
- **Combat Aids**: Knife Aura, Hitbox Expander, and Kill All automation.

## Player (`src/tabs/localplayer.luau`)

| Option | Notes |
| --- | --- |
| WalkSpeed / JumpPower | Humanoid property modifiers. |
| Speed Glitch | Jump-assisted forward propulsion multiplier. |
| Noclip | Step-bound part collision suppression with touch button toggle. |
| Anti Fling | Velocity cancellation protecting against physics griefing. |
| Flight | Directional velocity controller with configurable speed slider. |
| Infinite Jump | `JumpRequest` connection bypass with 0.2s debounce and non-`Jumping` state check. |
| Invisibility | Seat-based character offset technique. |
| Jerk | Custom character motion simulation. |

## Farm (`src/tabs/combat_and_farm.luau`, `src/tabs/event_box.luau`, `src/features/coinfarm/`)

- **Progression**: Auto-prestige via `Remotes.Inventory.Prestige` (with player attribute fallback and 15s server timeout) and automatic seasonal reward claiming.
- **Coin Farm Core**:
  - Farm Modes:
    - `CFrame`: Step-based movement with active position stabilization (`FoxnameCoinFarmStabilizer`) and `CFrame` hold during Normal Stop-and-Go delays.
    - `Tween`: Linear `TweenService` travel between coins.
    - `Lobby`: Stays in Lobby between coins with a safe delay, syncs position before touching the coin/candy, and returns to Lobby.
    - `Stealth`: Hides at a per-map underground safe anchor (lying flat below the playable floor), smoothly eases (`Sine InOut`) upright underneath the target coin to collect it, then eases back underground.
  - Targeting Methods: Advanced (optimal cluster pathing with 3D competitor contest analysis) or Simple (nearest coin).
  - Movement Modes: Stop and Go (step intervals) or Continuous (steady navigation).
  - End Round Modes: `Normal (shooting)`, `Shoot only if Gun Dropped`, `Fling Murderer`, or `Fling All`, plus safezone XP waiting.
  - Safety & Evasion: Playable-floor hover anchoring (`GetPlayableFloorAnchor`, avoiding bounding-box void/sky offsets), murderer avoidance radius, safezone teleports, black screen CPU throttling, rendering suppression.
  - Automation: Anti-bot server hopping, low-player server hopping, scheduled hop timer, Invalid Position (Error Code 267) / `ErrorPrompt` auto-reconnect, Discord webhook statistics dispatch.
  - Event Boxes: Auto-buy seasonal crates with selectable currencies.

## Anims (`src/features/animations.luau`)

- Emote browser with synchronization hooks.
- Custom animation player and playback speed multiplier.
- Instant gun pickup helper.

## Radio (`src/tabs/radio.luau`)

- Client-side and FE audio playback.
- Track search, custom Sound ID input, and volume normalization.

## Teleports (`src/features/teleports_and_vote.luau`)

- Instant location presets: Murderer, Sheriff, Dropped Gun, Safezone, Lobby, Game Arena, Voting Board (interrupts active Coin Farm travel/hover cleanly via `InterruptForManualTeleport` so the character does not snap back).
- Lobby Map Voting: Automated voting board interaction (`runAutoMapVoteCycle`, checking `RegularLobby` and `VotePad1`–`VotePad3`) with configurable board target.

## Settings (`src/tabs/settings.luau`)

- Configuration manager: Save, load, and auto-restore profiles (`WindUI/Foxname_MM2/config/`).
- Mobile action button customization: Shape, size, and accent styling.
- Interface themes: Built-in presets and custom background image URLs.
- Automation toggles: Auto execute on teleport, auto save (60s timer), and auto load on startup.
- Window lifecycle: Closing (destroying) the window cleanly unloads the session so the script can be re-executed; minimizing keeps it running.
