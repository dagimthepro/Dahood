# Juju Local: Da Hood

This is a menu of local visuals and quality-of-life tools for Da Hood. It is built on the
Juju v3 menu framework. It has no telemetry, runs no remote code and sends
nothing about you anywhere. Every change it makes is undone when you turn the
setting off or unload the script.

See `AUDIT.md` for what was found in the original scripts and why features were
kept, fixed or left out.

## Build and run

1. Install darklua 0.19 or newer: `cargo install darklua`, or use a release binary.
2. Build:
   - Linux or macOS: `./build.sh`
   - Windows: `build.bat`
   
   This writes `build/DaHood.luau`.
3. Execute `build/DaHood.luau` with your executor while you are in Da Hood.
   Executing it again replaces the running copy.

You can also skip building and load the committed build from this repository:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/dagimthepro/Dahood/main/build/DaHood.luau"))()
```

That line is the only download involved. The script itself never loads remote
code. Rebuild and commit `build/DaHood.luau` after changing `src/`, or the
loader keeps serving the old build.

| Action | How |
|---|---|
| Show or hide the menu | RightShift (change it in Settings → Menu → Menu key) |
| Open the command bar | `'` (apostrophe) |
| Run a command | type it and press Enter |
| Close the bar without running | Esc or click elsewhere |
| Previous commands | Up / Down in the bar |
| Unload and undo everything | Settings → Menu → Unload, or the `unload` command |

The menu opens when the script loads. While it is open, keyboard and mouse input
goes to the menu and not to your character. Close it to play.

### Development checks (optional)

- Format: StyLua 2.x with Luau support (the release binaries include it, or use
  `cargo install stylua --features luau`), then run `stylua --glob '**/*.luau' src`.
- Types: run `luau-lsp analyze --platform=roblox --definitions=@roblox=globalTypes.d.luau --definitions=@executor=types/executor.d.luau src`.
  `globalTypes.d.luau` is the Roblox definitions file published with luau-lsp.

## Executor requirements

Nothing beyond standard client Luau is strictly required. Each optional API
enables one feature, and a missing API is reported in the console (F9) at
startup instead of causing an error.

| API | Used for | Without it |
|---|---|---|
| `gethui` | parenting the menu out of reach of game scripts | CoreGui, then PlayerGui |
| `cloneref` | service references | plain references |
| `getgenv` | finding and unloading a previous copy | `_G` |
| `writefile`, `readfile`, `isfile`, `isfolder`, `makefolder` | configs, autoload, custom fonts | no configs |
| `listfiles` | `config list` | list unavailable |
| `delfile` | `config delete` | delete unavailable; "disable autoload" writes an empty file instead |
| `setclipboard` or `toclipboard` | copy join script | button reports it is unavailable |
| `setfpscap` | FPS cap | setting turns itself off with a notice |
| `getfpscap` | restoring your exact previous cap | cap is restored to 60 |
| `getcustomasset` | custom fonts and tab icons | built-in Gotham fonts, no icons |
| `game:HttpGet` | server hop | hop reports the error |

Not used at all: `hookmetamethod`, `getrawmetatable`, `request`/`http_request`,
`loadstring`, `Drawing`, `getreg`, fflags, `queue_on_teleport`.

## Commands

Arguments in `<>` are required, `[]` optional, `...` takes the rest of the line.
Quote a value with spaces in double quotes, or with an apostrophe at the start of
a word: `config save 'my config'`.

| Command | What it does |
|---|---|
| `help [command]` (`?`, `commands`) | list commands, or show how to use one |
| `menu [tab...]` | show or hide the menu, or open a tab (`menu World`) |
| `flags [filter]` | list settings and their values (full list in the F9 console) |
| `get <flag>` | show one setting |
| `set <flag> <value...>` | change a setting; lists take comma-separated values |
| `toggle <flag>` (`t`) | flip an on/off setting |
| `reset <flag>` / `reset all` | restore defaults |
| `config <save\|load\|delete\|list\|autoload> [name...]` (`cfg`) | manage configs; `config autoload off` disables autoload |
| `notify <text...>` | show a test notification |
| `unload` (`exit`) | remove the menu and undo every change |
| `time <hour\|off>` | fix the local time of day (0–24) |
| `fps <value\|off>` | cap the frame rate (15–360) |
| `render <on\|off>` | turn 3D rendering on or off |
| `shotsound` | play the selected shot sound once |
| `rejoin` (`rj`) | rejoin this server (a new one if you are alone or in a private server) |
| `hop [min] [max]` | join another public server with that many players |
| `jobid` | show this server's job id and copy a join script |

On/off values accept `on/off`, `true/false`, `yes/no` and `1/0`. Option names
are not case-sensitive.

## Settings

Every menu element is a setting with a name, shared by the menu, the command
bar and configs. Numbers are clamped to their range.

| Setting | Default | Range / options | Menu location |
|---|---|---|---|
| `char_material_enabled` | off | | Visuals → Character → Material |
| `char_material` | ForceField | ForceField, Neon, Glass, SmoothPlastic, Foil | same |
| `char_hue` | 0 | 0–360 | same |
| `char_saturation` | 0 | 0–100 | same |
| `char_headless` | off | | same |
| `char_highlight` | off | | Visuals → Character → Highlight |
| `char_highlight_hue` | 270 | 0–360 | same |
| `char_highlight_fill` | 75 | 0–100 (fill transparency) | same |
| `weapon_skin_enabled` | off | | Visuals → Weapons → Skins |
| `weapon_skin` | Inferno | Galaxy, GoldGlory, Inferno, Matrix, RedDeath | same |
| `weapon_material_enabled` | off | | Visuals → Weapons → Material |
| `weapon_material` | ForceField | as `char_material` | same |
| `weapon_hue`, `weapon_saturation` | 0, 0 | 0–360, 0–100 | same |
| `shot_sound_enabled` | off | | Visuals → Audio → Shot sound |
| `shot_sound` | Hitmarker | 14 sounds (`flags shot_sound` lists them) | same |
| `shot_sound_volume` | 50 | 0–100 (50 = volume 1.0) | same |
| `shot_sound_mute_game` | on | mutes the gun's own sounds while enabled | same |
| `world_time_enabled`, `world_time` | off, 14 | 0–24 | World → Lighting → Time |
| `world_ambient_enabled` | off | | World → Lighting → Ambient |
| `world_ambient_hue`, `_saturation`, `_brightness` | 210, 20, 60 | 0–360, 0–100, 0–100 | same |
| `world_no_shadows`, `world_no_fog` | off, off | | World → Lighting → Other |
| `world_color_enabled` | off | | World → Effects → Color |
| `world_saturation`, `world_contrast` | 0, 0 | −100–100 | same |
| `world_brightness` | 0 | −50–50 | same |
| `world_atmosphere_enabled` | off | | World → Effects → Atmosphere |
| `world_atmosphere_density`, `world_atmosphere_haze` | 30, 0 | 0–100 | same |
| `hop_preference` | Most players | Most players, Fewest players, Random | Utility → Server |
| `hop_min_players`, `hop_max_players` | 0, 100 | 0–100 | same |
| `damage_notifier` | off | | Utility → Client → Info |
| `fps_cap_enabled`, `fps_cap` | off, 144 | 15–360 | Utility → Client → Performance |
| `render_disabled` | off | | same |
| `config_name` | default | text, up to 40 characters | Settings → Configs |
| `menu_key` | RightShift | RightShift, LeftAlt, Insert, End, Home, Delete, F1, F2 | Settings → Menu |
| `notifications_enabled` | on | errors always show | same |

## Files

All files live in the executor's workspace folder.

| Path | Contents |
|---|---|
| `JujuLocal/Configs/<name>.json` | saved configs (`{"format":"juju-local-config","version":1,"flags":{...}}`). Names may use letters, digits, spaces, `_` and `-`, up to 40 characters. |
| `JujuLocal/autoload.txt` | the name of the config loaded at startup |
| `JujuLocal/Assets/Images/*.png` | optional tab icons: `Sunrise`, `Globe`, `Target`, `Scope`, plus `Glow` for the window shadow |
| `JujuLocal/Assets/Fonts/Menu-Semibold.ttf`, `Menu-Bold.ttf` | optional menu fonts; a `.font.json` is written next to each |

An existing `Juju/Assets/...` folder from an older Juju install is also read.
Nothing is ever deleted except a config you delete and the autoload file when
you disable autoload.

## Network

Exactly one endpoint, and only when you press Server hop or run `hop`:

    GET https://games.roblox.com/v1/games/<PlaceId>/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100

It reads up to three pages of Roblox's public server list. Nothing is posted.
Teleports use Roblox's TeleportService.

## Project layout

```
src/
  Loader/          start-up, lifecycle (single unload path), local assets, logger
  Menu/            window, components, theme, flags, configs, command bar, notifications
  Experiences/
    DaHood/        Main.luau (entry), Config/MenuConfig.luau, Data/, Features/
  Shared/          Env (all executor access), Maid, Signal, Animation, PropertyRestorer, ...
types/executor.d.luau   executor globals, for luau-lsp
build/                  bundled output
```

## Adding a feature

1. Create `src/Experiences/DaHood/Features/MyFeature.luau` returning `{ name = "...", init = function(context) ... end }`.
2. Add its menu elements, with `flag` names, to `Config/MenuConfig.luau`. The element registers the setting.
3. In `init`, read settings with `context.flags.get`. React with `context.flags.onChanged`, change game properties through a `PropertyRestorer`, and give every connection and restorer to `context.maid`. Unload then undoes everything.
4. Optional: register commands with `context.commands:register({ name, description, args, run })`.
5. Add the feature to the `features` list in `Main.luau`.

A feature that errors during `init` is cleaned up and reported. It does not stop the others.
