# Bots and the `;` bar: what changed

## Using it

1. Keep your own loader for each bot. It keeps setting what it set before (`getgenv()._`, `Owner`, `Whitelist`, and `Configuration` for the sniper or `_C` for the stand). Point it at:
   - `https://raw.githubusercontent.com/dagimthepro/Dahood/main/sniper-bot.lua`
   - `https://raw.githubusercontent.com/dagimthepro/Dahood/main/stand-bot.lua`
2. Run it on the main account (`Owner` equal to the main's username). The bot does not start there. The `;` bar loads instead. Press `;`, type a command, press Enter. `Esc` closes the bar. Replies from the bots show under it.
3. Run the same loader on every bot account. They listen to the bar.

The bar loads from `.../main/command-bar.lua`. Set `getgenv().DahoodBarUrl` before running to load a different copy.

Rolling back: the last build I ran end to end in game, with the telemetry, kill switch and gates still in it, is pinned at commit `929eea805e087ae6b877e7e7162ac1af41210e3e`. Use `https://raw.githubusercontent.com/dagimthepro/Dahood/929eea805e087ae6b877e7e7162ac1af41210e3e/stand-bot.lua` (or `sniper-bot.lua`) in your loader to get it back.

The main and the bots must run on the same PC, because they talk through the executor workspace folder `dahood_bus/`. (Measured with two clients on one Potassium install: one wrote a file and the other read it.)

## How the bar reaches the bots

- The bar writes `dahood_bus/cmd.json`: `{"v":1,"owner":"<main name, lowercase>","cmds":[{"id":"<UTC ms>","ts":<os.time()>,"text":"..."}]}`. It keeps the last 16 commands.
- A bot polls the file about every 0.1 s. It accepts a command only when the owner matches its own `Owner`, the id is newer than the last one it saw, and `ts` is at most 30 s old. Commands that were already in the file when the bot started are not replayed.
- Each bot writes `dahood_bus/bot_<name>_<kind>.json` about once a second (`kind` is `sniper` or `stand`). The bar counts a bot as online when that file is less than 6 s old and the owner matches, and shows the bot's replies.
- Commands are typed exactly as they were in chat (`Whitelist! name`, `.laststomp`, `/e msg` for the stand's owner commands). Nothing goes through Roblox chat.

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

Tested on two live Da Hood clients on one PC (main `RusticCactus44`, bot `RapidOtter325`), with kicks, chat, webhooks and a few money and crew remotes blocked and logged on the bot. The test configs were mine, not yours.

**After the telemetry, kill switch and gates were removed (this version):**
- Sniper: its start-up ran from the stripped build on the bot and finished without a kick, without chat and without any Discord request, and it wrote a fresh status file. The bot left the server shortly afterwards. I don't know why, and no kick was caught before it went. I could not repeat the run on a clean client.
- The fetch log of that run still showed the kill-switch paste being read. The built sniper contains no such address, and neither does anything it loads (checked on 1 January 2027). I believe the reads came from older stand loops that earlier test runs had left running on that client, and I have not confirmed that on a clean client.
- Stand: **not run in game.** Checked only statically: it compiles, every `state = N` jump lands on a defined state, each flattened loop still has correct step predecessors, and the undefined-variable scan reports the same names as before.

**Before the removal (commit `929eea8`, everything below was run on that build):**
- Sniper: start-up with no kick and no chat, commands from the real bar with replies on the bar, wrong owner / stale / replayed commands ignored, handler error reporting, re-execution, owner branch on the main.
- Stand: start-up and re-execution with `GunPrediction` off (both copies of the script body) and on (first copy only, the script never uses the second one there); owner branch on the main; commands from the real bar (`.laststomp`, `Whitelist!` / `Unwhitelist!` with valid, invalid and empty targets, `say`, `/e msg`, a position word, `drop`, `tp` with a bad target, a throwing command); exactly one reply per command after re-execution; wrong owner / stale / replayed commands ignored; stand discovery (with a status file I wrote to stand in for a second stand); the stand following its owner (measured 3.8 studs away).

Not tested: the sniper's attack logic (target acquisition, shooting, stomping, void modes) and the stand's combat features (attack modes, gun modes, summon poses, fly, auras) against real players. Only the start-up and command paths were exercised.
