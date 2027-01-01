# Bots and the `;` bar: what changed

## Using it

Easiest: the loader, `loader.lua` (section below). Or, as before:

1. Keep your own loader for each bot. It keeps setting what it set before (`getgenv()._`, `Owner`, `Whitelist`, and `Configuration` for the sniper or `_C` for the stand). Point it at:
   - `https://raw.githubusercontent.com/dagimthepro/Dahood/main/sniper-bot.lua`
   - `https://raw.githubusercontent.com/dagimthepro/Dahood/main/stand-bot.lua`
2. Run it on the main account (`Owner` equal to the main's username). The bot does not start there. The `;` bar loads instead. Press `;`, type a command, press Enter. `Esc` closes the bar. Replies from the bots show under it.
3. Run the same loader on every bot account. They listen to the bar.

The bar loads from `.../main/command-bar.lua`. Set `getgenv().DahoodBarUrl` before running to load a different copy.

Rolling back: the last build I ran end to end in game, with the telemetry, kill switch and gates still in it, is pinned at commit `929eea805e087ae6b877e7e7162ac1af41210e3e`. Use `https://raw.githubusercontent.com/dagimthepro/Dahood/929eea805e087ae6b877e7e7162ac1af41210e3e/stand-bot.lua` (or `sniper-bot.lua`) in your loader to get it back.

The main and the bots must run on the same PC, because they talk through the executor workspace folder `dahood_bus/`. (Measured with two clients on one Potassium install: one wrote a file and the other read it.)

## The loader (`loader.lua`): one file for every client

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/dagimthepro/Dahood/main/loader.lua"))()
```

Run it on every client, the main and the alts, all on the same PC. Each one shows a small window with an Owner button.

1. On the main, press Owner. The other clients change to "<name> is choosing. This account waits."
2. The main shows Sniper, Stand and Back. Click Sniper or Stand.
3. Every other client loads that bot, the main loads the `;` bar, and all the windows close.

How it works:
- Two files in `dahood_bus/`: `loader_owner.json` (the main's claim while it is choosing, rewritten about once a second, ignored when older than 4 s) and `loader_launch.json` (`{"v":1,"id","ts","owner","kind"}`, deleted by the main 65 s after it was written). An alt accepts a launch once per id, only if it is less than 60 s old, `kind` is exactly `sniper` or `stand`, `owner` is a plain Roblox name that is not its own, and that player is in its server. Script addresses never come from these files.
- The alt sets what the bot reads, `getgenv()._` (the gate text), `Owner`, `Whitelist`, and `Configuration` (sniper, 41 keys) or `_C` (stand, 36 keys), then loads `.../main/sniper-bot.lua` or `.../stand-bot.lua`.
- **The settings are mine, not yours.** None of the uploads contained values for them. The loader uses values that are valid for how each bot reads them (checked in the bot code) and that are not tuned: for example sniper `Guns = {"Rifle"}`, `Void = "Unhittable"`, `Strafe = "Normal"`, `CrewID = false`; stand `StandMode = "TheWorld"`, `GunMode = "LMG"`, `AttackMode = "Sky"`. `Whitelist` is empty, so a sniper can pick another of your alts as a target until you add their user ids. Change them in `loader.lua`, or for one session set `getgenv().DahoodConfig = { Sniper = {...}, Stand = {...}, Whitelist = {...} }` on each alt before running the loader. Keys you give replace the defaults, the rest stay. Settings are not sent from the main to the alts; each alt uses its own.
- A bot is loaded once per session. The loader refuses to load a second one, or the other kind, while the first one's status file is fresh (less than 10 s old). Rejoin to switch. A token left in `getgenv()` by a bot that is gone does not count.
- `getgenv().DahoodSniperUrl`, `DahoodStandUrl` and `DahoodBarUrl`, set on that client, replace the addresses.

## How the bar reaches the bots

- The bar writes `dahood_bus/cmd.json`: `{"v":1,"owner":"<main name, lowercase>","cmds":[{"id":"<UTC ms>","ts":<os.time()>,"text":"..."}]}`. It keeps the last 16 commands.
- A bot polls the file about every 0.1 s. It accepts a command only when the owner matches its own `Owner`, the id is newer than the last one it saw, and `ts` is at most 30 s old. Commands that were already in the file when the bot started are not replayed.
- Each bot writes `dahood_bus/bot_<name>_<kind>.json` about once a second (`kind` is `sniper` or `stand`). The bar counts a bot as online when that file is less than 6 s old and the owner matches, and shows the bot's replies.
- Commands are typed exactly as they were in chat (`Whitelist! name`, `.laststomp`, `/e msg` for the stand's owner commands). Nothing goes through Roblox chat.
- The trailing `!` is optional, in both bots and in any case: `summon` works like `Summon!`, `glist` like `GList!`, `agun rifle` like `AGun! rifle`, and `k name` like `K! name` (every target command works that way: `b name`, `s name`, `whitelist name`). This applies to every command whose registered name ends in `!`, including `Leave!`, `Rj!` and `Stop!`, so `leave` now closes the bot's game. Names without a `!` (`ac`, `pose1`, `.laststomp`) are typed as before, and a leading `.` is still part of the name. A command that takes no argument still takes none: `summon x` does nothing, just as `Summon! x` did. The old spellings all still work. If you changed `SummonPrefix` or `CustomSummon` to a text that does not end in `!`, that text is matched exactly as before.

## sniper-bot.lua (from `stando_sniper_bot.lua`)

Changed:
- Owner branch: on the main account it loads the bar and returns before anything else.
- The three command registrars (`Create`, `CreateTargetAbility`, `CreateThings`) read the bus instead of `TextChatService`. Handlers are untouched.
- Replies that used to go to public chat go to the bar. A handler that throws now reports the error to the bar (the uploaded code warned with the wrong variable, so the error was lost).
- The per-frame `Stepped` loop died on its first line on the current Da Hood UI (`InnerFrame` no longer exists in the Crew settings), so camera, animation priority, AntiStomp and custom animation code after it never ran. The block only toggled the vehicle passenger-seat setting. It is removed, not ported: firing `PassengerSeatEnable` does not move the new switch, so a port would fire the remote every frame.
- Void modes `Lerp` (used an undefined `Character`) and `Custom` (compared the wrong variable) fixed.
- Re-running the script now disconnects the previous run's connections (the Handler library reset its own table on load).
- Removed: the third-party chat control, see below.

## stand-bot.lua (from `deobfuscated (14).lua`)

The uploaded file could not run at all. Damage found and repaired, all checked against the uploaded lines:
- Every generic `for` step in the start-up state machine was written as `k, v = (forIterN(...))`. The parentheses cut the call to one value, so `v` was always nil and the first loop (owner search) died with "attempt to index nil". 8 places.
- The clean-up of an earlier run (re-executing the script) was two loops that jumped to each other's start. The first crashed with "attempt to call a nil value", the second restarted after every item. Replaced by a plain loop.
- The gate string was corrupted in the decompile (`bai >.+ | If you pay`). The script now accepts both spellings.
- The second copy of the script body (used before noon when `GunPrediction` is off) had two start-up loops with a broken second pass reading variables nothing assigns.
- Undefined variables in the command dispatcher (`s7_1`, `s12_2`, `s10`, `s11`) are gone with the dispatcher rewrite.
- `AnimPlayReturn` was called by the Annoy moves but never defined. Rebuilt from `AnimPlay`'s `ReturnCurrent` option and the four call sites. Treat it as a reconstruction.
- The six fog moves use `FogSpeed`, `FogDistance`, `FogOffsets`. Those numbers are not anywhere in the file. The moves now say so on the bar instead of throwing every frame. Restoring them needs the original values.

Bus changes:
- Owner branch, bus client, and a dispatcher that replaces the `TextChatService` listener. Order is the same as before: position words, registered commands (first match wins), then `tp / to / goto / drop / throw`.
- Empty targets are refused (`gplr("")` used to pick the first eligible player).
- The owner's `/e ...` commands (`q`, `w`, `msg`, `heal`, `song`, `re`, `rj`, `q1`..`q3`) are typed into the bar the same way.
- The hidden chat handshake that let stands of one owner find each other is replaced by a peer scan of `dahood_bus/`.
- The whispers to the owner ("Last stomp enabled/disabled") go to the bar. About 120 other feature messages (announcements the bot makes as part of a command) still use public chat, as before.

## Removed: chat control by third parties (both bots)

The uploaded bots read three remote lists of user ids (about 3,300, 1,000 and 70 accounts, fetched from paste sites and refreshed every second in the sniper and every 30 s in the stand). Any listed account could command every copy of the bot through public chat:
- kick the bot, crash it (`while true do end`), ban, reset, rejoin, bring, make it drop cash (`DropMoney 15000`), make it speak;
- on the stand, the top tier could also use `!steal`, which made the listed account the stand's owner.

Both listeners and the list refresh are removed. Only the owner, through the bar, can command the bots. Whitelisted players can no longer command them either. Neither of your account ids was in a list.

The sniper also read a fourth list, `Banned_Account.json` (4 names, refreshed about every 25 s), and treated those accounts like the owner when they typed commands in chat. Bar commands always arrive as the owner, so the list no longer gives anyone access. The fetch itself is still there.

## Removed: telemetry, kill switch and remote kick gate (both bots)

Removed at your request, in both copies of the stand's script body:
- **Start-up webhook post.** The sniper posted username, display name, user id, account age, executor name, JobId and join links to a Discord webhook embedded in the script. The stand posted the same plus the owner's details, ping, start time and profile links. Neither bot builds or sends that any more.
- **Remote kill switch.** Both bots polled a paste every 10 s. If its text contained "Yes" the bot kicked itself and posted your account details to the webhook; the stand then repeated the post every 10 s. Gone.
- **Remote kick gate.** At start each bot fetched a file from a third-party GitHub repo and kicked you ("Encrpytion failed." on the sniper, "Expired encrypt code" on the stand) if it lacked a marker. The sniper had the same gate as the stand. Gone.

The sniper's remote `Handler` library still has a `SendWebhook` function. Nothing in the sniper calls it now.

## Left as it was: your call

These are in the uploaded files and still run. I did not touch them because they were not part of what you asked for.
- **Remote code.** The bots run whatever these pages return through `loadstring(game:HttpGet(...))`: the user-id lists (pastes on i.e-z.host that point at files in a third-party GitHub repo; 83, 1,022, 3,316 and 69 ids on 1 January 2027), the sniper's `Handler` library, the stand's `Annc` (announcement text, at start) and both bots' `Promo` (promo codes) from `XK5NG.github.io`. I read them from the game client, because my sandbox was refused by the paste site. Today they are plain `return {...}` tables, and `Handler` matches the copy I analysed. Whoever controls those pages can change them into code that runs in your client.
- **Remote freeze list (sniper).** `lib2` is the 83-id list above. If your account's id or the bot's id is in it, the sniper parents a `BodyPosition` to the character and then runs an empty `while true do end`, which hangs the client (around line 1421). Neither of your ids is in it today. Whoever controls the list can add one at any time.
- **Start-up side effects.** The stand kills the alt's character once, sets `FallenPartsDestroyHeight` to `-inf`, zeroes the gun and block animation ids, lowers quality, removes shadows and fog, and creates an invisible `Float` part. The sniper turns the chat window on, zeroes the same four animation ids, sets master volume to 0 and graphics quality to 1, and redeems each code in the remote `Promo` list, 5 s apart (two codes today).

Each of these can be removed with a few lines. Say which.

## Not restorable from the uploaded files

- Stand: `FogSpeed`/`FogDistance`/`FogOffsets`; `AutoMod` (the config key is `AntiMod`, but the check reads a variable nothing sets, so the feature is off); `Mod_Alert` (its list is lost); `follow` (nil, acts as false).
- Sniper: `ModTable` (user ids of mods for the kick-on-mod check) is never assigned, so that one check is off. The group-based check below it still runs.

## Bugs in the uploaded logic, not changed

- Stand, "last stomp" aura: `player.Character.HumanoidRootPart` is indexed for every player within the loop, so a player without a character throws every frame while your owner is knocked out. `KO(u58).Value` has the same problem when the owner has no character.
- Stand: the bring flow calls `StompOffset(u65)` with `u65` nil unless a stomp command set it.
- Stand: the per-part noclip connections are created with `CreateSingleConnection(name, RunService.Stepped:Connect(...))`, which drops the connection without storing it when the name is taken. Re-executing the script therefore leaves a few of them running until you rejoin. They only set `CanCollide` once a second on parts that still exist.

## What was tested in game, and what was not

Tested on two live Da Hood clients on one PC, a main and one bot account. Most runs used a test harness on the bot that blocked and logged kicks, chat, Discord requests and a few money and crew remotes. The runs of the loader at the end (commit `72dfe62`) had no harness. The test configs were mine, not yours.

**After the `!` became optional (commit `7a2f781`):**
- Sniper, on a live client, with the commands sent through the real bar: `glist`, `GList!` and `GLIST` each answered "Gun list: Rifle"; `glis` and `glist!!` got no reply; `agun rifle` answered "Already on table: Rifle"; `k zzzznobody` and `K! zzzznobody` each answered "Invalid Target(s): zzzznobody". The name was chosen to match nobody, because the server had 30 real players.
- Both bots: each compiles, and the analyzer gives the same number of warnings as before the change. A check over the real command lists (58 registrations in the sniper, 160 in each copy of the stand) found no spelling that fires a second command or is taken by an earlier one, and it found every collision I planted on purpose (4 of 4). The matching function, cut out of each bot's source, passes 66 cases in Luau.
- Not run in game: the stand with the new spellings (both copies of its script body carry the same edit), `summon` moving the bot to you, and a target command with a real player as the target. The bar and the alt were busy with your own test at the time, so I did not send anything that calls `Stop()`.

**After the telemetry, kill switch and gates were removed (commit `ad0f15a`), on clean clients:**
- Sniper: started without a kick, without chat and without any Discord request, wrote a fresh status file, and made exactly 10 distinct `HttpGet` requests, none of them the kill switch or a list poll. The only request that repeats is the `Banned_Account.json` read about every 25 s, described above. The kill-switch reads I saw in an earlier run came from older copies of the bots that my own test runs had left running on that client; on a clean client the stripped sniper never fetched it. In that earlier run the bot also left the server, and I never found out why. It did not happen again in the later runs (the loader's sniper ran about 14 minutes, until I rejoined that client on purpose).
- Stand (both copies of the script body): started, wrote a fresh status file, no error lines in the console. One warning repeats: `Infinite yield possible on ...:WaitForChild("Launcher")` from the stand's `AntiRpg` listener (line 6590 of `stand-bot.lua`). It waits for a `Launcher` child on every new object in `Workspace.Ignored`, and objects that are not rockets never get one. That is how the uploaded code is written.
- Sniper, with the harness's click stub lifted so the clicks were real: it bought the Rifle (cash fell by exactly the shop price, 1,745) and the Ninja Mask (68), then sat in its idle state, "no target (voiding...)", at the `Unhittable` void position, which is what that mode does. On a clean client, a few seconds after the loader launched it, it was holding the Rifle and had the Mask; I did not watch the purchase there. `GList!` typed on the bar came back as "Gun list: Rifle".
- Stand, started by the loader: `.laststomp` typed twice on the bar came back as "Last stomp disabled." and "Last stomp enabled."
- Loader, on two clients: the window on both, Owner hides on the other client and shows "<name> is choosing", Sniper / Stand / Back on the main, the claim file and the launch file are written, the claim file is removed when a bot is chosen, the alt loads the chosen bot with the right owner, gate text and settings (41 keys for the sniper, 36 for the stand), both windows close, the bar loads on the main. The buttons were pressed with `firesignal(button.Activated)`, not with a physical mouse. A rejoin on the test executor gave a fresh state (the variables I had set, the bots' tokens and my harness were gone), so switching bots by rejoining works there. A simulation of the loader with mock clients (245 checks: claims, forged and stale launches, late joiners, failures while loading, missing file functions, the running-bot check, Back, the rate of file writes) passes. I broke the loader on purpose in 18 ways to see whether the simulation notices; it noticed all but one, which cannot be seen from outside (each client has its own copy of the defaults). Back and the Stand button's failure paths were only exercised in the simulation, not in game.

**Before the removal (commit `929eea8`, everything below was run on that build):**
- Sniper: start-up with no kick and no chat, commands from the real bar with replies on the bar, wrong owner / stale / replayed commands ignored, handler error reporting, re-execution, owner branch on the main.
- Stand: start-up and re-execution with `GunPrediction` off (both copies of the script body) and on (first copy only, the script never uses the second one there); owner branch on the main; commands from the real bar (`.laststomp`, `Whitelist!` / `Unwhitelist!` with valid, invalid and empty targets, `say`, `/e msg`, a position word, `drop`, `tp` with a bad target, a throwing command); exactly one reply per command after re-execution; wrong owner / stale / replayed commands ignored; stand discovery (with a status file I wrote to stand in for a second stand); the stand following its owner (measured 3.8 studs away).

Not tested: the sniper's attack logic (target acquisition, shooting, stomping, void modes) and the stand's combat features (attack modes, gun modes, summon poses, fly, auras) against real players. Only the start-up, buying and command paths were exercised. The loader was tried with one bot account only, never with several alts at once (the simulation covers that), and never with a physical mouse click from me.
