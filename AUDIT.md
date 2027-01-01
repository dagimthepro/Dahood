# Audit of the uploaded scripts and the Juju repository

This report covers the four uploads (`juju-freed-main.zip`, `stando sniper bot.lua`,
`deobfuscated (14).lua`, `deobfuscated (15).lua`) and explains how this project
(`juju-local`) was built from them. Line numbers refer to the uploaded files as
they were received.

Webhook tokens are redacted everywhere in this report. Discord user ids and
the account names found in the scripts are not repeated here; the line numbers
point to them.

## 0. How the inspection was done, and how far it went

Nothing was executed. Every file was read as text. Remote dependencies that
were still reachable were downloaded as text into an isolated folder and read,
never run. Python helpers ran in isolated mode (`python3 -I`).

| File | Coverage |
|---|---|
| `deobfuscated (15).lua` (10,723 lines) | Read in full. |
| `stando sniper bot.lua` (3,473 lines) | Lines 1–700 and 3000–3473 read in full. Lines 700–3000 (combat and follow logic) checked by pattern search only. |
| `deobfuscated (14).lua` (16,888 lines, control-flow flattened) | Read by region: 77 windows, 2,073 lines around 328 hits for network, webhook, kick, shutdown, chat, file, hook, fflag, premium, promo, group and integrity patterns, plus the full config-key list, the command list and every named function. **Not read line by line.** Something that matches none of those patterns could have been missed. |
| `2025/da hood (1).lua` (25,714 lines) and the other large Juju scripts | Indicator scans plus extraction of the sections relevant to each feature. Not read line by line. |
| `2025/v3-dev/src` and `build/Universal.luau` | Menu source read in full; `Shared/` (missing from `src`) recovered from the bundle and read; build lines 4966–5645 (Menu, protection, secure load, logger, assets, loader) read. |

Remote content I could not inspect:
- Every `https://i.e-z.host/...` URL (premium lists, webhook URLs, kill-switch flag, `pscpu7q8bg`). The sandbox's network proxy blocked the host (HTTP 403), so I cannot say what these serve.
- `github.com/xander-999/juju/.../api.lua` (404 today), so the code the main Juju script runs is unknown.
- `yuvic123/Unthinkable-Present/UP` was downloaded (34,445 bytes) but it is VM-obfuscated, so its behaviour cannot be verified by reading.

## 1. What each original file contains

### Uploads

| File | What it is |
|---|---|
| `deobfuscated (15).lua` | "SkidoV3.4", a Da Hood hub. It runs two remote scripts before anything else (lines 5–6), then builds a window with the remote `ui3` library (line 16). Features: aim lock, silent aim, triggerbot, hitbox expander, anti-lock resolver, auto kill, god mode, CFrame speed, velocity fly, noclip, auto weigh/skinny farming, white character/guns, gun skins, headless, hit sounds, status HUD, aim viewer, rejoin, server hop, the remote Animation Pack, and `FallenPartsDestroyHeight = NaN` (line 37). |
| `deobfuscated (14).lua` | "XK5NG STAND V6.0". Turns the account into a "stand" bot that follows an owner and obeys chat commands, with premium, shield and exclusive tiers loaded as remote code. It includes webhooks, a remote kill switch, auto cash drop, mod detection and kicks. The whole program is duplicated into two near-identical AM/PM code paths. |
| `stando sniper bot.lua` | A "sniper bot" on the same XK5NG infrastructure: six remote libraries, chat commands with a `>` prefix for owner and premium users, a remote allowlist, startup webhook, kill switch, mod kicks, fflag changes and metatable hooks. |
| `juju-freed-main.zip` | The Juju repository. Its README says "No license, no nothing. Use as you please." |

### Juju repository

| Path | What it is |
|---|---|
| `2025/da hood (1).lua` | **The main, newest Da Hood script** ("juju recode", 25,714 lines). |
| `2025/da hood copies (1).lua` | An older or alternate snapshot of the same script (90.9% of its lines are shared with the main one). |
| `2025/juju v2 - da hood.lua`, `juju v2 - da hood copies.lua` | The previous generation: 94.8% shared with each other, 2.2% with the recode. |
| `2025/v3-dev/` | An unfinished modular rewrite (Loader / Menu / Experiences / Shared, built with darklua). `src/Shared` is missing; those modules exist only inside `build/Universal.luau`. Its asset URLs return 404, so it cannot finish loading on a fresh install. This is the structure and UI this project is based on. |
| `2025/v3-dev/darklua.exe` | A bundled darklua binary. Not run; the crates.io release was used instead. |
| `2025/phantom forces.lua`, `2025/aaa (1).rbxl` | Another game's script and a binary place file. |
| `2024/*`, `2023-2024 misc/*` | Older scripts for other games, a Luarmor loader (`2024/loader.lua`) and images. |

## 2. Security and privacy problems

### 2.1 Juju v3-dev (`2025/v3-dev/build/Universal.luau`)

- **Exposed webhook credential.** Line 451 contains a full Discord webhook URL with its token (`discord.com/api/webhooks/1448995041014976552/<TOKEN-REDACTED>`). Anyone holding this file can post to that channel. The owner should delete or regenerate the webhook.
- **User data collected for reporting.** Lines 424–441 gather Luarmor data (premium status, linked Discord id, total executions, seconds left, user note), the Roblox username, UserId and account age, and `gethwid()`. The webhook embed (lines 450–496) sends the key, script name, Roblox name, Discord id, a country flag, the HWID and the execution count.
- **Reporting on every execution.** `ProtectionService.init` (lines 5349–5357) posts "New Execution" when the build is obfuscated.
- **Destructive tamper response.** When any check trips (`ProtectionService.flag`, lines 5397–5415) it posts `@everyone` plus the reason, runs `pcall(delfolder, "juju")` (deleting the user's juju folder), then crashes the client.
- **Anti-analysis checks** (lines 5068–5300): antiHook, antiCopy, antiDex, antiInfoTamper, antiEnvLog.
- **Kick on error.** The logger kicks the player when an error happens in an obfuscated build (the kick function is at line 5492).
- In `src`, `ProtectionService.init()` is commented out (`SecureLoadUnload.luau` line 35), so a plain dev build does not report. The credential is still shipped in the build file.

### 2.2 `deobfuscated (14).lua` (XK5NG stand)

- **Exposed webhook credential.** Line 1011 has a hard-coded webhook with token (`.../webhooks/1276519716504076288/<TOKEN-REDACTED>`). The kill switch (lines 951–1125) posts "Shutdown logs" to it with the executor name, username, display name and more, and mentions a hard-coded Discord user.
- **Startup reporting.** Lines 16488, 16532 and 16785 fetch a webhook URL from `i.e-z.host/p/raw/h7fa8969dk` and post: executor, time, ping, the usernames, display names, UserIds and account ages of both the stand account and the owner, join links and a profile link.
- **Remote kill switch.** Lines 951–1106 poll `i.e-z.host/p/raw/tas56qhe0m` and, when it says "Yes", kick the player with a message fetched from GitHub (`Shutdown-Message`).
- **Remote code execution.** `InitPremiumSystem` (lines 7775–7948) runs three remote lists through `loadstring(game:HttpGet(...))` (line 7779). Line 475 also runs one of those lists (`b1faveyein`) at startup. Announcements (lines 16460, 16716) and promo codes (line 4562) are loadstring-ed as well.
- **Third-party control of your account.** Users on those remote lists can run chat commands on you: rejoin, reset, bring, kick, exit, crash, drop cash, ban, dance, say, betray, allow, disable, steal and unsteal.
- **Hidden chat channel.** Line 1829 sends an empty chat message with metadata (`<owner>_init`) that other copies detect (lines 1919, 9933).
- **Kicks and shutdowns.** A remote integrity check (line 459), mod detection by group membership (lines 7729–7730), blocked users present (line 7715), a UserId property change (line 16378) and typing "/mute" (line 16474) all kick. `game:Shutdown()` runs when the owner leaves (line 4616).
- **Persistent changes to your Roblox settings.** Line 480 sets `UserGameSettings.MasterVolume = 0`, which Roblox saves across sessions, and line 481 lowers the rendering quality level.
- **Other:** an `S2PhysicsSenderRate` fflag (line 6809), a `hookmetamethod` `__index` CFrame spoof (lines 1402–1412), auto-entered promo codes (line 4575) and automatic `DropMoney 15000` (lines 5149, 7156).

### 2.3 `stando sniper bot.lua`

- **Remote code execution.** Lines 9–14 run six remote libraries with `loadstring(game:HttpGet(...))`: `XK5NG/Handler`, `Promo`, and four `i.e-z.host` pastes. The three premium lists are fetched and run again periodically (lines 3281–3283). The downloaded `Handler` contains its own HttpGet→loadstring loader, `SendWebhook` and chat helpers.
- **Remote allowlist with owner rights.** `FetchBannedAccounts` (lines 399–412) downloads `Banned_Account.json` from GitHub. Despite the name, accounts on that list pass the same check as the owner for every command (lines 596, 629, 694). It currently names 4 accounts.
- **Premium commands against you** (lines 3171–3184): kick ("Kicked by premium …"), `game:Shutdown()`, drop cash, "PERMA-BAN" kick.
- **Startup webhook** (lines 3377–3381): URL fetched from `i.e-z.host/p/raw/z5uohbithj`; posts executor plus owner information and join links.
- **Kill switch** (lines 3416–3423): kicks on "Yes" and posts "Shutdown logs" mentioning a hard-coded Discord user.
- **Kicks:** remote integrity check (lines 16–17), mod detection (lines 488, 527), missing hook APIs (line 3045), invalid modes, and `Kick` plus `game:Shutdown()` at line 1292.
- **Other:** fflag changes (lines 1230–1250, 2462, 3347), `__index`/`__newindex` metatable hooks (lines 3052–3091), auto-entered promo codes (line 3470), and whitelist file IO in `sniper bot/` (lines 212–213, 1540–1558).

### 2.4 `deobfuscated (15).lua` (Skido)

- **Unverifiable remote code first.** Line 5 runs `yuvic123/Unthinkable-Present/UP`, 34 KB of VM-obfuscated Luau, before anything else. It could do anything, including reporting. Line 6 runs `YuvicHaha/batoon/bat`, which is `print()` today but can be changed by its owner at any time.
- **Remote UI and add-ons.** `ui3` (line 16) was inspected: 104 KB, no HTTP, a "Skido" config folder, and a local plugin loader that runs files with `loadstring`. The Animation Pack (line 2823) was inspected: 13 KB with no indicators, but it is downloaded and run on every use.
- **World change:** `workspace.FallenPartsDestroyHeight = NaN` (line 37) disables the void kill plane on your client.
- No webhook or HWID code appears in the readable part.

### 2.5 Juju 2025 main script (`2025/da hood (1).lua`)

- **Remote code from a deleted repository.** Line 362 downloads `api.lua` from `github.com/xander-999/juju` and line 424 runs it with `loadstring(readfile(...))`. That repository now returns 404. If anyone registers that GitHub name, every fresh install would run their code (repo-jacking). Lines 363–388 download the sounds, images, `.rbxm` models, `spam.json` and `default.th` from the same place.
- **Discord id sent to a third party.** At load (lines 25387–25391) the script sends the Luarmor-linked Discord id, or a hard-coded default id, to `discord-lookup-api-pied.vercel.app` with spoofed browser headers. It does the same for config authors (line 7863). That service receives the id together with your IP address.
- **Third-party scrape:** `gamerant.com` is fetched for promo codes (line 10458).
- **Kicks:** when the game has updated (line 44, after a `getreg()` anti-cheat bypass at line 23), anti-staff (line 10413), self-kicks before rejoin and hop (lines 10575, 10605), and "Please rejoin." (line 19296).
- **Hooks:** `getrawmetatable(game)` hooks (lines 12676, 14906), a Lighting metatable spoof, and `setrawmetatable` (line 24597).
- Configs are "encrypted" with a fixed key (lines 6150, 6267). That is obfuscation, not protection.
- An addon loader runs local files with `loadstring`.

### 2.6 Older repository scripts

- Remote `loadstring` of Quenty's NevermoreEngine `Signal` and Blissful4992's "3D Drawing Api": `2023-2024 misc/bad business.lua` lines 60–61, `da hood.lua` lines 6, 3167 and 3766, `energy assault.lua` lines 5, 3143 and 3415, `ready 2 die.lua` lines 52–53, `da hood luraph.lua` lines 7 and 3500.
- `2025/juju v2 - da hood copies.lua` lines 19 and 42 load `jujudotlol/.../solara_drawing.lua`, which now returns 404.
- `2024/loader.lua` lines 31–35 run Luarmor loaders with `script_key` through `run_on_actor`.

### 2.7 What this project does instead

- No webhooks, HWID, executor name, Discord id, account data or IP leaves the client. Nothing is reported anywhere.
- No `loadstring`, no remote code, no kill switch, no remote lists and no remote control.
- No kicks, no shutdowns, no crash, no `delfolder`, no fflags, no metatable hooks, no changes to saved Roblox settings.
- The only network request is the Roblox public server list, fetched when you press Server hop or run `hop` (see README, "Network").

## 3. Features worth preserving, and where they went

| Feature | Taken from | Now in |
|---|---|---|
| Menu framework: window, tabs, sections, subsections, toggle, slider, dropdown, button, input, label, theme, animations | Juju v3-dev `Menu` | `src/Menu/**` |
| Settings store shared by the menu, commands and configs | new; v3 had no working value storage | `Menu/Services/Flags` |
| Config save, load, delete, list and autoload (plain JSON, validated on load) | replaces Juju 2025's fixed-key "encrypted" configs | `Menu/Services/Config` |
| Local command bar on the apostrophe key | replaces the chat-command systems of the stand scripts | `Menu/Services/Commands` |
| Toast notifications | file 15 "StandaloneLogs" and the stand `Notify` | `Menu/Services/Notifications` |
| Character material and colour, outline highlight, client-side headless | file 15 "White Character" and "Headless"; Juju 2025 character material and highlight | `Features/CharacterVisuals.luau` |
| Gun skins (texture swap), tool material and colour | file 15 skin changer and "White Guns"; Juju 2025 tool material | `Features/WeaponVisuals.luau`, `Data/SkinTextures.luau` |
| Custom shot sound | file 15 "Hit Sound" (it reacts to your own shots, so it was renamed) | `Features/ShotSound.luau`, `Data/ShotSounds.luau` |
| "Hit by …" notifications | file 15 toasts | `Features/DamageNotifier.luau` |
| Time of day, ambient, colour correction, atmosphere, shadows, fog | Juju 2025 "visuals > world" | `Features/WorldVisuals.luau` |
| FPS cap, disable 3D rendering | file 15 and Juju 2025 | `Features/Performance.luau` |
| Rejoin, server hop, copy join script | file 15 and Juju 2025 | `Features/ServerTools.luau`, `ServerSelection.luau` |

Worth keeping but **not ported yet** (follow-ups): crosshair; local hit markers and hit tracers (in Juju they depend on hooking the game's remotes, so they need a different trigger); hide nametags; aura and custom character (they need `.rbxm` downloads); texture packs; background noise; motion blur; a statistics window; an animation player using local animation ids (the original Animation Pack is remote code).

## 4. Broken, outdated, duplicated and unsafe components

### Bugs found in `deobfuscated (15).lua`
- The speed sliders (velocity fly, CFrame, walkspeed) only run `tonumber(p)` and never store the value, so moving them does nothing.
- `IsTargetKO` indexes nil; the Aim Viewer logic is inverted; the triggerbot compares the wrong ancestry.
- Undefined variables in god mode (`v387`, `v397`, `v401`), gun auto kill (`v990`, `v992`, `v993`, `v_u_1003`) and melee (`v976`).
- Auto weigh and auto skinny have inverted logic and share one flag.
- `ApplySkin` calls an undefined `Library`.
- The hitbox expander looks for `"bodyEffects"` (lower case), so it never matches.
- The status HUD creates a new Highlight every Heartbeat and never stores it (leak).
- The hit sound never updates its last ammo value, and `Ammo and Ammo:IsA(..) or Ammo:IsA(..)` errors when a tool has no Ammo.
- Remove-shoot-animation waits on `DescendantAdded` of AnimationTracks, which never fires, and leaks connections.
- Auto reload calls `task.wait(3.7)` inside RenderStepped and never sets `v501`.
- Noclip captures the character only when toggled.
- Rejoin uses `Teleport`, which goes to a different server.
- The anti-lock resolver is duplicated.

### Juju v3-dev problems fixed while porting
- Assets were downloaded from `penguin-3/file-manager` (now 404) and a failed download aborted loading. Assets are now local and optional.
- Slider dragging only redrew the slider and never reported the value; a click without movement did nothing.
- Dropdown could not open (no click handler, empty `SetValueInternal`). DropdownFrame created rows without a parent, never filled the list, resolved its font before fonts loaded and had inverted hover colours.
- HudObject gave its maid the reference table's keys instead of the instances, so nothing was destroyed on cleanup.
- `ThemeProperties` used `ScrollbarImageColor3`, which is not a Roblox property (it is `ScrollBarImageColor3`), and two theme names were misspelled (`DropdownTextSelected`, `DropdownOptionTextUnelected`). ThemeService's `updateLink`, `unlinkInstance` and `setThemeProperty` had bugs.
- MainWindowSection never grew with its elements (automatic size on a parent of relatively sized children) and waited for layout in an unbounded loop.
- InputManager bound every KeyCode and every UserInputType, including `None`, `Focus` and `TextInput`.
- `Menu.unload` only destroyed the ScreenGui; signals, binds, theme links and tweens stayed alive.
- `SecureLoadUnload` kept the unload function under a random key in `getreg()`.

### Outdated
- The Juju 2025 script depends on the deleted `xander-999/juju` repository; a fresh install cannot fetch `api.lua` or its assets.
- `jujudotlol` and `penguin-3` asset URLs return 404.
- One shot sound id (Neverlose, 7216848832) no longer loads in Da Hood and was removed. The other 14 load (checked in-game, see section 8).

### Duplicated
- `da hood copies (1).lua` duplicates most of the main script; `juju v2 - da hood copies.lua` duplicates juju v2.
- `deobfuscated (14).lua` contains the whole program twice (for example lines 1919/9933, 7715/15729, 16378/16634).
- The hit sound table lists "Lazer Beam" with the same id as "Lazer" (dropped).

### Unsafe
Everything in section 2.

## 5. Features left out, and why

You asked me to leave out automation that targets or attacks other players in live public servers, bypasses protections, or gives an unfair gameplay advantage. These features fall in that category, so they are not in this project:

| Left out | Reason |
|---|---|
| Aimbot, aim lock, camlock, silent aim, legit/rage bots, triggerbot, prediction, anti-lock resolvers | Aim automation against other players |
| ESP, wallhack, chams on others, radar, tracers and bullet tracers of other players, target HUD, aim viewer, RPG warning | Information about other players the game does not give you |
| Hitbox expander, kill aura, auto kill, gun auto kill, melee aura, flame strafe, fling, bring, kidnap, void | Attacks on other players |
| Desync, anti-lock, CFrame spoofing, physics-rate fflags, Lighting metatable spoof | Replication manipulation and hiding changes from the game |
| CFrame speed, fly, noclip, walkspeed, location and shop teleports, `FallenPartsDestroyHeight = NaN` | Movement and survival advantages |
| God mode, anti-stomp, auto armor and auto buy by teleport, force reset | Combat advantages |
| Cash aura, auto farm, auto drop, auto weigh/skinny | Economy and progression automation |
| No recoil, no flashbang, no spread, remove shoot animation (silent punch), macros | Combat advantages |
| Unlocks, promo-code auto-entry from remote or scraped lists | Automated remote firing from remote data; codes can be entered by hand |
| Anti-staff detection, auto-leave on staff, `getreg` anti-cheat bypass, hooks on the game's remotes | Evading moderation and protections |
| Chat spam and chat commands | Chat abuse, and chat must not be the interface |
| Stand, sniper and follow bots, premium tiers and remote allowlists | Attacks on others and third-party remote control of your account |
| Addon and plugin loaders that `loadstring` files | Arbitrary code execution that this project does not need |
| Animation Pack | Remote code |
| Webhooks, HWID, Discord lookups, kill switches, integrity checks, kicks, shutdowns | Tracking and remote control |

## 6. Significant changes

- **Structure.** One project in the v3 layout: `Loader` (start and stop), `Menu` (UI and services), `Experiences/DaHood` (game config and features), `Shared` (utilities). darklua bundles it into `build/DaHood.luau`.
- **Executor access in one place.** `Shared/Utils/Env.luau` reads every executor global once and degrades to a clear "unavailable" result. Nothing else touches executor APIs directly.
- **One source of truth for settings.** Menu elements, commands and configs read and write the same flags. Values are validated (type, range, rounding, allowed options, length) on every write, including config loads.
- **Configs** are plain JSON (`juju-local-config`, version 1). Names are restricted to letters, digits, spaces, `_` and `-` (no path traversal). Unknown or invalid values in a file are skipped and reported.
- **Command bar** on the apostrophe key instead of chat. It is parsed locally, answered with a toast, and never sends anything. It has history (Up/Down) and suggestions.
- **Everything is reversible.** Features change properties through `PropertyRestorer` and keep the game's own later writes as the value to restore. Turning a toggle off or unloading puts things back. Lighting overrides and gun sound muting hold against game writes without hooks.
- **One unload path.** `Lifecycle` runs every cleanup newest first. Executing the script again unloads the running copy first (found through a key in `getgenv()`).
- **Menu key** is a setting, RightShift by default. v3 used LeftAlt, which also fires on Alt+Tab.
- **Key presses** are counted once even when the menu opening or closing switches input between UserInputService and ContextActionService in the middle of a press.
- **Command parsing:** an apostrophe only quotes at the start of a word, so `notify it's done` works.
- **Fonts:** the generated font-family JSON is kept next to the TTF, because some executors resolve custom assets from the file itself.

## 7. Remaining external dependencies and compatibility

- **Runtime:** a Roblox executor running client-side Luau. It is not designed for Roblox Studio.
- **Executor APIs:** all optional; see README, "Executor requirements". Without the file API there are no configs. Without `setfpscap` there is no FPS cap. Without `game:HttpGet` there is no server hop. Without `getcustomasset` the menu uses built-in fonts and no icons.
- **Roblox APIs used:** GUI instances, UserInputService, ContextActionService, TextService, RunService (`Set3dRenderingEnabled`), TeleportService, HttpService (JSON only), Lighting, SoundService, Players.
- **Network:** `https://games.roblox.com/v1/games/<PlaceId>/servers/Public`, only when you hop servers.
- **Game assumptions (Da Hood):** guns have a `Default` MeshPart or SpecialMesh and an `Ammo` IntValue/NumberValue; characters have `BodyEffects.LastDamager` (ObjectValue); GameId 1008451066. If the game changes these, the related feature does nothing; it does not error.
- **Build tools:** darklua 0.19 (`cargo install darklua`). Optional: StyLua 2.x built with Luau support, and luau-lsp for type checks (`types/executor.d.luau` declares the executor globals).

## 8. Verification, and what could not be verified

Checks run on this project (all outside Roblox):

| Check | Result |
|---|---|
| `luau-compile --null` on every source file | 74 files, 0 failures (the checker was confirmed to fail on a broken file) |
| `stylua --check` (Luau syntax) | exit 0 |
| `luau-lsp analyze` with Roblox and executor definitions | exit 0, no diagnostics |
| Every `createInstance` call and theme entry checked against the Roblox API dump (class creatable, property exists and is writable, enum items exist) | 119 calls, 94 theme entries, 0 problems (the same check found the 2 theme typos in the original v3) |
| darklua build | exit 0; bundle compiles |
| Unit tests for the parser, registry, validator, config codec, server selection, error messages and rounding | 69 passed, 0 failed |
| Smoke test of the built bundle in a mock Roblox runtime whose instances validate properties against the API dump | 199 passed, 0 failed |

The smoke test loads the bundle and drives it:
- It toggles, drags a slider, picks from a dropdown, switches tabs and subsections, and types into an input.
- It runs commands through the apostrophe bar.
- It saves, loads, autoloads and rejects tampered configs.
- It hops servers against a fake server list.
- It equips a gun, fires, respawns, re-executes and unloads.
- It checks that every property, Lighting effect, sound, connection and binding is back to its original state.

Two deliberate breakages (a misspelled property, a leaked connection) were caught by it.

### In-game checks (2026-12-31)

These were run on a live Da Hood client (place version 3338) through a Roblox MCP bridge, with Potassium v2.7.6. The build was loaded from this repository's raw URL.

| Check | Result |
|---|---|
| Executor APIs | All present: `cloneref`, `gethui`, `getgenv`, the file API, `listfiles`, `delfile`, `setclipboard`, `setfpscap`, `getfpscap`, `getcustomasset`, `game:HttpGet` |
| Where the menu goes | Potassium's `gethui()` returns `CoreGui.RobloxGui`, a ScreenGui, so the menu's ScreenGui is nested inside it. It still renders above the game, and the toast container and command bar sit where they should |
| Menu | Renders (screenshot). Its state afterwards showed that, during live play, the window had been dragged, a dropdown list had opened at the right size for 5 options, and the menu had been closed |
| Gun structure | `[Revolver]` and `[P90]` tools in the server contain `Ammo` (IntValue), `Default` (MeshPart), `Handle` and a `ShootSound` |
| `BodyEffects.LastDamager` | Present, ObjectValue |
| Skin textures | 70 of 70 load |
| Shot sounds, loaded as Sounds | 14 of 15 load; Neverlose does not and was removed. `ContentProvider:PreloadAsync` is not a reliable test for audio: it reported the opposite for two control ids |
| Startup | The script's notification counter (read from memory) was 1: the startup notice was created and no error notices followed, so every feature started. The notice had expired before the first screenshot |
| Console | Executor `print`/`warn` do not reach the in-game `LogService` under this setup, so the startup log line could not be read back |

**Not verified:**
- How the startup notice looks on screen (it had expired before the first screenshot).
- Anything that needs input on the live client: the menu key through the real input pipeline, the command bar, the toggles' effects, configs on disk, unload and re-execute. These were run only in the mock runtime. They were not forced on the live client while it was being played.
- Shot sound and gun muting with a gun equipped, and the skin changer on a held gun.
- Damage notifications on a real hit.
- Whether `getcustomasset` accepts the generated font-family JSON (no font files were provided).
- Whether Roblox still honours `excludeFullGames=true` on the server list (full servers are filtered locally anyway).
- Anything in `i.e-z.host`, `UP.lua` or the deleted `api.lua` (see section 0).
