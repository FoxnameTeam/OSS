# Foxname - Murder Mystery 2

Open-source Roblox executor script for **Murder Mystery 2**, built on WindUI.

## Features

| Tab | Highlights |
| --- | --- |
| Visuals | Player / Gun / Nametag / Line / 360 ESP, bullet tracer, XRay, shaders, skybox, fog, snow |
| Crosshair | Custom crosshair styles, RGB, custom cursor |
| Combat | Aimlock, silent aim, FOV circle, prediction, sheriff auto shoot |
| Player | WalkSpeed, speed glitch, noclip, fly, infinite jump, anti fling, invisibility |
| Farm | Coin farm (`CFrame`, `Tween`, `Lobby`, `Stealth`), auto prestige, auto claim, server hop, anti bot, webhook, event boxes |
| Anims | In-game emote / item sync, custom emotes, instant gun pickup |
| Radio | Local and FE radio |
| Teleports | Lobby, map, murderer |

Full details: [docs/README.md](docs/README.md).

## Usage

Run [`main.luau`](main.luau) in a Roblox executor. Requires `getgenv`, `loadstring`, `game:HttpGet`, `writefile`/`readfile`, and `request`. Supports `DrawingImmediate` (Potassium) and `Drawing` for hardware-accelerated overlays.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/FoxnameTeam/OSS/main/Murder-Mystery-2/main.luau"))()
```

## Development

Source modules live in [`src/`](src/) and bundle into [`main.luau`](main.luau) using [darklua](https://github.com/seaofvoices/darklua) and [StyLua](https://github.com/JohnnyMorganz/StyLua):

```bash
darklua process -c .darklua.json src/init.luau main.luau
stylua --config-path stylua.toml src main.luau
luau-compile --binary main.luau > /dev/null
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

Community: https://discord.gg/v8ZPq4y2nD
