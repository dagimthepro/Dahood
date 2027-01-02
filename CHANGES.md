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

The build before round 3 (the loader, the `;` bar, the optional `!`, none of the round 3 commands) is pinned at commit `8848f0b`.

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
- The alt sets what the bot reads, `getgenv()._` (the gate text), `Owner`, `Whitelist`, and `Configuration` (sniper, 50 keys) or `_C` (stand, 36 keys), then loads `.../main/sniper-bot.lua` or `.../stand-bot.lua`.
- **The settings are the ones you sent.** The first version of the loader used values of mine (valid for how each bot reads them, not tuned). Round 3 replaced them with your file: every value of yours is in `loader.lua` now (see Round 3 below). `Whitelist` is still empty, so a sniper can pick another of your alts that has not started the script as a target until you add its user id. Change them in `loader.lua`, or for one session set `getgenv().DahoodConfig = { Sniper = {...}, Stand = {...}, Whitelist = {...} }` on each alt before running the loader. Keys you give replace the defaults, the rest stay. Settings are not sent from the main to the alts; each alt uses its own.
- A bot is loaded once per session. The loader refuses to load a second one, or the other kind, while the first one's status file is fresh (less than 10 s old). Rejoin to switch. A token left in `getgenv()` by a bot that is gone does not count.
- `getgenv().DahoodSniperUrl`, `DahoodStandUrl` and `DahoodBarUrl`, set on that client, replace the addresses.

## How the bar reaches the bots

- The bar writes `dahood_bus/cmd.json`: `{"v":1,"owner":"<main name, lowercase>","cmds":[{"id":"<UTC ms>","ts":<os.time()>,"text":"..."}]}`. It keeps the last 16 commands.
- A bot polls the file about every 0.1 s. It accepts a command only when the owner matches its own `Owner`, the id is newer than the last one it saw, and `ts` is at most 30 s old. Commands that were already in the file when the bot started are not replayed.
- Each bot writes `dahood_bus/bot_<name>_<kind>.json` about once a second (`kind` is `sniper` or `stand`). The bar counts a bot as online when that file is less than 6 s old and the owner matches, and shows the bot's replies.
- Commands are typed exactly as they were in chat (`Whitelist! name`, `.laststomp`, `/e msg` for the stand's owner commands). Nothing goes through Roblox chat.
- The trailing `!` is optional, in both bots and in any case: `summon` works like `Summon!`, `glist` like `GList!`, `agun rifle` like `AGun! rifle`, and `k name` like `K! name` (every target command works that way: `b name`, `s name`, `whitelist name`). This applies to every command whose registered name ends in `!`, including `Leave!`, `Rj!` and `Stop!`, so `leave` now closes the bot's game. Names without a `!` (`ac`, `pose1`, `.laststomp`) are typed as before, and a leading `.` is still part of the name. A command that takes no argument still takes none: `summon x` does nothing, just as `Summon! x` did. The old spellings all still work. If you changed `SummonPrefix` or `CustomSummon` to a text that does not end in `!`, that text is matched exactly as before.

## Round 3: the sniper's new commands, the bar's autofill and help, `exit`

The full command lists are in `COMMANDS.md`. What changed:

**Sniper**
- `s` summons and the bots stay where they stand. `ss` is the spread summon: rows behind you (`FormationColumns` side by side, `FormationSpacing` apart, the first row `FormationRadius` behind you, nobody in front), then the bots glide along with you and play the emote all the time. `ss <player>` follows that player. No walk animation. While bots follow, they read your position from `dahood_bus/owner_pose.txt`, which the bar writes about 30 times a second (`FollowPose`), because Roblox shows your character to the bots about 0.36 s late (measured in game, note in `sniper-bot.lua`). The bar and the bots must run on the same PC for this.
- `v` sends the bots into the void (`VoidingPrefix = "V"`). `Void!` is the void screen and stays as it was.
- `emote <name | id | anim <id> | default | off>` picks the emote the bots stay on. The named ones are the default emote (`FollowEmote`, its name is fetched from the Roblox catalog: `xaviersobased` for 131108940793568), floss, inv, haunt, float, coin, zen, lay, beat, griddy, and custom when `CustomAnimation` is set. `<id>` is the id of any catalog emote, `anim <id>` a plain animation id. The bots publish the names to the bar, which shows them in blue.
- `l` hides the bots in the void while the target is down and brings them back when the target gets up. `ls` is new: knock, stomp, repeat.
- `auraw` with no name whitelists everyone inside the aura, with names it whitelists those players. The list commands (`whitelist`, `unwhitelist`, `auraw`, `unauraw`, `unaurar`) no longer replace the attack list.
- The owner and every bot that is online are put on the whitelist and the aura whitelist by user id, once a second. The aura and the target commands skip them.
- `sentry` and `sentrys`, with a queue for several offenders (details in `COMMANDS.md`). While the sentry is on, a bot that is knocked out or grabbed resets its character.
- `exit` makes the bot leave the script. It stops what it is doing, puts back what the script changed on the client (the four animation ids, master volume, graphics quality, the fps cap, the fast flags it set, the fallen-parts height), unequips the gun, switches 3D rendering back on, removes its status file, and respawns the bot if it was hiding in the void. The game hooks the script installed stay in the game but pass everything through.
- The bot publishes its command list to `dahood_bus/cmds_sniper.json` for the bar.
- Fixed while testing: the first version of the sentry found the attacker and then did nothing. It checked `offender.Parent == Players`, and `Players` in the bot is a `cloneref`, so the check is never true and every job was thrown away on its first frame. It now checks that the offender still has a parent.
- The bots' Block remote calls are limited to one pair per `BlockInterval` (0.05 s). The original loop fired it twice on every frame; with five clients in the server that flooded the server's queue for the busiest bots (a "Data Ping" of 130 s was measured). `BlockInterval = 0` brings the old behaviour back.

**Stand**
- `exit` makes the stand leave the script: threads that wait are parked at their next wait, settings it changed are put back, and a stand that had vanished is respawned.
- The bot publishes its command list to `dahood_bus/cmds_stand.json`. The bar's help uses the names the stand really registers.

**Bar**
- Autofill under the bar: commands, then (after a command that takes players) the players of the server with their avatar, best match first, then (after `emote`) the emotes with blue names. `Tab` completes the top entry, `Up` and `Down` pick another one, a click takes it, `Enter` sends what is typed.
- `help`, `help <command>`, `help sniper`, `help stand`. It is answered by the bar and never sent to the bots.
- The look is modelled on the dark, flat style of the `novoline.lua` you sent (mint accent, blue emote names). The bar's code is my own: no line of 40 or more characters of `novoline.lua` appears in `command-bar.lua` (checked).
- The bar lists the bots it sees online and shows their replies, as before. A command reaches every online bot, sniper and stand alike.

**Loader**
- `loader.lua` carries the settings you sent: every value of yours is kept (compared line by line with your file). The one value I changed is `VoidingPrefix`, from `"Voiding!"` to `"V"`, because with `"Voiding!"` the bar's `v` does not reach the void command. The new keys are `SpreadPrefix`, `FormationRadius`, `FormationSpacing`, `FormationColumns`, `FollowSmoothing`, `FollowPose`, `FollowLead`, `FollowEmote`, `BlockInterval`. Everything else in the two settings tables is as in your file.

## Board codes: the bots redeem the codes on the board near the bank

Asked for: bots that redeem the codes on the board near the bank on their own.

- **What they do.** When a bot starts (sniper and stand) it waits for the player's data (up to 30 s), reads the update board (`Workspace.Ignored.UpdateList`, a SurfaceGui with a ScrollingFrame of labels) and sends every code under its CODES header with `MainEvent:FireServer("EnterPromoCode", code)`, in the order they are printed, 5 seconds apart. After that it looks at the board again every minute, so a code that is put on the board while the bot is online goes out at the next look. A code is sent once per Roblox session on a client (`getgenv().DahoodCodesTried`); running the script again does not repeat it. After `exit` nothing more is sent: the sniper checks its active flag before every send, and the stand's waits park the thread.
- **What the board looked like (measured on 1 January 2027).** Codes: BUILD! ($500K DHC), BUDDY ($500K DHC), PAW ($500K DHC), TURKEY! ($1M DHC). The entries are labels named `Line` and the header is the label `CODES`; `LayoutOrder` is the reading order; three more headers sit at `LayoutOrder` 1000 with `Visible` false; streaming is off, so the board is there wherever the bot stands. The bot takes the visible `Line` labels after the `CODES` header (until the next header) whose text, after the dash, is one word with an optional bracket behind it ("BUILD! ($500K DHC)" gives BUILD!). Everything that depends on that layout is in `DhBoardLayout` and the two functions under it, at the start of the block, so that is where to look if the game changes the board.
- **Sniper.** The board's codes go first, then your remote `Promo` list. Both go through one function, `DhPromoFire`, so a client never sends two codes less than 5 s apart (the remote list alone had the same 5 s before). That is the one change to your loop: the two lines `MainEvent:FireServer("EnterPromoCode", v)` and `task.wait(5)` became `DhPromoFire(v)`. The bar gets one line, "codes from the board sent: ...", from the first bot of the roster. It says "sent", not "accepted", because the server gives no answer for a code that is used up or wrong.
- **Stand.** The stand only redeemed codes when you typed `code`. It now also reads the board by itself at start, with the same block of code (the block is the same text in both files, checked). It has no line on the bar. Its `code` command (the remote list) is as it was and does not go through the 5 s gate.
- **Not covered.** The main account does not redeem anything (it runs the bar, not a bot).

## Sentry with several bots: one bot per offender, and what the bar now says

Asked for: with several bots online, a hit on the owner or a whitelisted player must be taken by one bot, not by all of them, and two offenders must not confuse the bots. And: the sentry worked for you but not for your whitelisted friend.

- **Who takes an offender.** Every sniper bot sees the hit (each one watches the same players), so the bots agree through the bus folder. The first bot that takes an offender writes a claim file, `dahood_bus/sentry_<offender user id>.json` (`{"v":1,"owner","o","name","bot","t","hb","done"}`), and renews its `hb` time once a second while it works on that offender. A bot that sees a live claim from another bot stays out: it does not move, does not shoot, does not stomp. A claim counts as live while it is not marked `done`, its `hb` is less than 4 s old and the bot in it is still online. Files of another owner are ignored. A finished job leaves a `done` mark for a minute, so a bot that only watched does not start on the same hit afterwards; after that the file is deleted, and a claim that nobody renews is deleted after two minutes.
- **Which bot.** Only bots that can act now count as free: sentry on, no command running, not buying or reloading, not knocked out, in the same server. A bot shows this in its status file as `f.sr` (the server id while it is free, nothing otherwise). Among the free bots the one with the fewest claims goes first; among equals the turn moves with the offender's user id, so two offenders go to two different bots and three or more are spread over all of them. The next bot in that order waits 0.4 s longer than the one before it, so the best one normally wins without any race. If two claim in the same instant, the claim file shows who wrote last and the other one backs off within a quarter of a second, and only the one that keeps the offender says "takes it".
- **When the bot fails.** If the bot that holds an offender cannot work on it for more than 2 s (a command took it, it is buying or reloading, it was knocked out), it gives the claim back and another free bot takes over. If it goes offline or freezes, its claim runs out after 4 s and the next bot takes over. If nobody is free for 45 s the job is dropped and the bar says so.
- **One bot, or no files.** A bot that is alone in the server behaves as before and touches no claim file. If the folder cannot be read or written, the bot works alone on the job without a claim (so two bots could both act in that case, but the sentry is never stopped by a disk problem). If the claim rules themselves fail, the bot says "Sentry: claim rules failed (...), <bot> works alone" once and carries on alone.
- **More offenders than bots.** The extra offenders wait in the queue of the bot that took them, in the order they showed up, as before.
- **Same PC only.** The bots see each other through the workspace folder, like the bar. Bots on another computer do not share the files, so they each work alone and several of them can act on the same offender.

**Your friend.** The log of the bots shows that the sentry did see your friend get hurt: `Sentry: 0MIACOOLGIRL8 hurt prosper0006` reached the bar (no "(queued)"). After that point the old code never said anything, so what happened next is not known, and I could not find a difference between you and a whitelisted player in how the hit is detected or how the bot goes to the offender. The ways it can fail that I found in the code, none of them confirmed in game:
1. The whitelist belongs to each bot and comes back to the loader's list when a bot is loaded again (after a server hop, for example). If the friend was whitelisted before that, the bot no longer guards him. The line the bar shows when you switch the sentry on now names the whitelisted players that are in the server, as the first bot sees its list: `Sentry on: whoever hurts the owner, a bot or a whitelisted player (prosper0006) is knocked out.` If his name is not in it, that is the reason.
2. The sentry guards the normal whitelist only. A player added with `auraw` is on the aura list and is not guarded.
3. Commands that take the bot (`s`, `v`, `ss`, `stop`, `re`, `k`, `a`, `l`, `ls`, stomp, and `b` once it has carried someone, and a `k` list that finishes) end the sentry's work on that bot, and used to do it without a word. In the log, a `b` on your friend was refused with "Can't attack whitelist member(s).", which does not touch the sentry; the `b pro` commands after `unwhitelist pro` did run. Whether a command of yours cut the job is not known. The bar now says `Sentry: dropped <offender> (a command took the bot)`.
4. The queue is one job at a time. A job that cannot be hurt yet (the offender has a forcefield or is being carried) used to hold up the jobs behind it. It is now moved to the back, one turn per second.
5. The sentry waits while a command, buying or reloading has the bot. Two things can leave the bot marked as busy for a long time (found by reading the code, not seen in game): `b` marks the bot busy when it starts and only a later command or the end of a finished carry clears it, so a `b` that cannot start (the target has a forcefield or no character, or the bot has none) leaves the bot marked busy; and the armor, gun and ammo buying loops run until they have what they want with no check for money, so a bot that cannot pay stays in the loop (on your Silv3r bot I measured that loop at about 1,000 clicks a second; the fix I proposed for it is still waiting for your yes). `stop`, `s` or `v` frees the bot. The bar now says `Sentry: <bot> cannot start on <offender> yet, <reason>` after 4 s, and with several bots another bot takes the job.

New lines on the bar, one per step: `Sentry: <offender> hurt <player> - <bot> takes it`, then `knocked out`, `stomped` or `is dead`, or `dropped <offender> (left the game | no new hit for 45 s | no character | a command took the bot | no bot was free for 45 s)`. A job that is waiting for a forcefield says `<offender> cannot be hurt now (forcefield or carried), waiting` once. If it fails for your friend again, the last of these lines on the bar says where it stopped.

Not changed: the stand bot has its own sentry (the original one, each bot alone, no queue); the claim rules are in the sniper only.

## Kicks (error 267): what the sniper does differently now

Asked for: `it keeps kicking me at like random times for some reason only the bot`, and then `just fix it somehow i dont know`.

**What is known.**
- The dialog is Roblox error 267 with the text "You have been kicked from the game." The client log of the kicked account has the line `Server Kick Message: You have been kicked from the game.`, so the server asked for it. None of the kick calls in the bot scripts uses that text (their texts are `a mod was on your game | ...`, `Leave`, `Invalid Data, You have been disconnected.` and similar), so it was not a kick the bot did to itself.
- In the Roblox logs on the PC, the account AvaProGiga2021 was kicked by the server four times, 7.6, 2.0, 4.4 and 38.8 minutes after joining. The last one came 2 min 14 s after `k hek` with `sentrys` on. Four kicks on one account are too few to say more than that.
- Checked and **not** the cause: the remote scripts the sniper loads (`lib2`, `lib4`, `lib5`, `lib6` and the GitHub scripts behind them) are tables of ids and none of your 14 accounts is in them; the game's own anti-cheat reports (`CHECKER_1`, `CHECKER_4`) are not triggered by what the bots do; the connection was fine when I looked (pings of 190 to 240 ms, packets per second following the frame rate).
- **Not known:** which rule in the server kicks. The server's scripts cannot be read from here. So the fix has two parts that do not need that answer: the bot stops doing what the game's own client never does, and it records itself, so the next kick can be explained.

**What the bot sent that the game's own client never sends** (read from the game's scripts and the bot's code):
1. `ShootGun` once per frame (about 117 a second) for every tool, and the loop started one task for every child of the character on every frame. The game's client waits `ShootingCooldown + 0.0095` s between two rounds, and a burst gun (it has a `ToleranceCooldown`, the AUG has 0.6 s) fires up to 3 rounds and then waits.
2. `Stomp` once per frame at three places. The game's client waits 0.4 s and more between two.
3. Shop clicks once per frame for as long as a purchase does not go through, with no timeout and no look at the cash. A bot that cannot pay, or whose purchase is refused, stays in that loop for ever (measured earlier on your Silv3r bot: about 1,000 clicks a second).

**What changed in `sniper-bot.lua`** (switches are in `loader.lua`, listed in COMMANDS.md):
- **Guns at the game's pace** (`FireGovernor`, on by default). A tool gets another `ShootGun` only after `ShootingCooldown + 0.0095 + 0.01` s; a burst gun fires up to 3 rounds that far apart and starts its next burst 0.6 s after the last round. Nothing is sent while the clip is empty (`Ammo` is 0); the bot reloads by itself at 0, so it cannot get stuck. The raycast scan only runs when a shot is due. If the pacing code ever fails on a tool, that tool fires as before and the black box notes it. `FireGovernor = false` brings back the original every-frame behaviour for guns, stomps and shop clicks.
- **Stomps** at most every 0.25 s (`StompInterval`), **shop clicks** at most every 0.25 s (`BuyClickInterval`).
- **Purchases that cannot finish stop.** Before buying, the bot compares the price in the item's name (`[AUG] - $2261`) with its cash (`DataFolder.Currency`). If it cannot pay, it does not click, says so on the bar (`<bot>: could not buy <item> (not enough cash, has $.. of $..), trying again in 60 s`) and leaves that item alone for a minute. A purchase that has not worked after 12 s (`BuyGiveUp`) stops the same way. `BuyGiveUp = 0` brings back the original loops with no limit and no cash check. The mask loop is only paced: it keeps its own 5 s limit and gets no pause, because the equip code after it waits for the mask to exist.
- **The staff check sees the admin role.** The game's admin role in group 4698921 is spelled `ADMlN` (a lowercase L, bytes 65 68 77 108 78, measured), so the comparison with `"admin"` never matched it. The role is now folded before the comparison, and any rank of 50 or more in that group counts (Moderators, Contributed, Monetization, Devs, ADMlN, Owner; Members and Testers do not). The bot also reads the replicated player attribute `AdminPanelAllowed` (or `AdminPanel`) and watches it, because a game can set it after the join (`StaffAttribute`). A hit makes the bot leave with the same `a mod was on your game | ...` line as before. `AdminPanelAllowed` exists on every player and was false for all of them when I looked; that it turns true for admins is an assumption, not seen.
- **A black box.** The bot keeps `dahood_bus/blackbox_<bot>.json` up to date every 5 s (about 14 KB with a full ring, up to about 25 KB with 80 events): for each of the last 150 seconds what it sent (`ShootGun`, `Stomp`, Block and shop clicks, how many calls the pacing held back), its frame rate, ping, send rate, position and status, and the last 80 events (commands from the bar as typed, status changes, players joining and leaving, staff hits, a teleport of more than 300 studs). When Roblox shows a disconnect prompt the bot writes the file once more with the prompt's text and code and keeps a copy as `dahood_bus/kick_<bot>_<time>.json`, and the bot leaves the bar's roster. A failed teleport shows a prompt too and ends nothing. The prompt is read from Roblox's event and also once a second, so a disconnect is caught even if the event never arrives. The copies stay until you delete them. `Blackbox = false` switches the recorder off.
- **`kicks`** (new bar command, each bot answers for itself): `<bot>, <date time>: <message> after <n> min; the last 10 s sent: shoot .., stomp .., click ..; players .., with the admin attribute ..`. If nothing was recorded it says so.

**What this does not fix, and what it costs.**
- If the kick comes from a rule of the server that none of this touches, the bots will be kicked again. That is what `kicks` and the black box are for: after the next kick, `kicks` on the bar shows what the bot had been doing in the last ten seconds and how long it had been in.
- The governor can make the bots slower at killing if the server never enforced the game's cooldowns (the old every-frame fire would then have been much faster than the game's own client). I could not measure that without shooting real players. With the AUG the new pace is about 4 shots a second. If the kills feel slower and the kicks go on anyway, `FireGovernor = false` gives the old behaviour back.
- More bot exits: the bot now also leaves for the admin role and for ranks 50 and up that it used to miss. If that is too eager, `StaffAttribute = false` switches off the attribute check only; the role check stays.
- **The stand bot is unchanged.** It has the same per-frame stomp, gun and shop loops. It is a follow-up, not part of this round.
- The scripts that the sniper loads from the internet (`XK5NG` Handler and Promo, and the pastes) can still be changed by whoever owns those addresses. They were read and are harmless today, but they are not pinned.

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
- **Start-up side effects.** The stand kills the alt's character once, sets `FallenPartsDestroyHeight` to `-inf`, zeroes the gun and block animation ids, lowers quality, removes shadows and fog, and creates an invisible `Float` part. The sniper turns the chat window on, zeroes the same four animation ids, sets master volume to 0 and graphics quality to 1, and redeems the codes of the board (see "Board codes") and then each code in the remote `Promo` list, 5 s apart (two codes today).

- **Self-kick when staff is in the server (sniper).** `Check` runs on every player at start and on every join. If a player is in the group `stars staff` (17215700) or `da hood stars` (8068202) with any role, or in `da hood entertainment` (4698921) with the role owner, admin, devs, monetization, contributed or moderators, and is not a "Roblox Verified" member of group 10604500, the bot kicks its own account with "a mod was on your game | triggered by: ...". That is what removed one of my test accounts in the last round. It is the bot's own code, not an action of a moderator.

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

## Round 3: what was tested in game, and what was not

Where: live Da Hood clients on one PC, a few accounts of the owner (an owner, a sniper bot, one or two accounts as target and attacker), in a public server with other players in it. For the combat runs I built a platform that exists only on those clients, 3,000 studs above the map, and moved my own accounts onto it. I used only name-targeted commands on my own accounts, and never `aura`. The platform has one side effect: the server does not know it, so a knocked-out body falls to the ground, and the bots follow it down. That made `ls` and `sentrys` slower than they are in the open. The accounts were still visible to everybody in the server while they stood up there.

How the runs ended: during the last runs two of the test accounts were removed from the game. One was permanently banned by the game itself; I do not know why. The other was kicked by the sniper's own staff check (the self-kick under "Left as it was"): a player from a staff group was in the server and the bot kicked its own account. After that all the test clients had disconnected. Nothing was tested after that point.

Tested in game (`whitelist`, `k`, `l`, `ls` and `exit` on build `80b026c`, the sentry on `1769d57`):
- `whitelist` and `unwhitelist` answer with the lines "+ Added to whitelist: ..." and "- Removed to whitelist: ...". `k` on a whitelisted player answers "Can't attack whitelist member(s)."
- `l`: four cycles (knock out, void, back when the target got up). `ls`: two cycles of knock out and stomp.
- Sentry, after the fix, fist hits only. `sentry`: a hit on the owner took the owner from 250 to 110 hp, the attacker (250 hp) was knocked out about a second after the hit, the owner stayed up, the bot went back to the void afterwards. `sentrys`, twice: the attacker was knocked out about two seconds after the hits and stomped dead about seven seconds after that (most of that time was the bot following the falling body, see the note above), the bot went back to the void afterwards. Two attackers who hit the owner about three seconds apart were both named ("Sentry: <name> hurt <owner>") and knocked out one after the other, the first one first.
- Sniper `exit`, on `80b026c`: checked once in game and it passed (the bot left the script and put back what it had changed). I no longer have the raw numbers of that run, so treat it as a single check and run `exit` once on the final build to confirm.
- Earlier in this round, before the sentry fix: plain `auraw`, `auraw <name>` and `clearauraw`; the stand's `s`, `v` and `exit`; `exit` of several sniper bots and a stand together; the bar's catalog, autofill list and help panel. These were not re-run on the last build.

Tested without the game:
- Sentry logic (`DhSentryRead` to `DhSentryAct`, cut out of the bot, with a model of the bot's `cloneref` `Players`): 32 checks, including two offenders queued in order, a bot or whitelisted player hitting the owner being no offender, a stale damager far away not being blamed, a job expiring after 45 s, an offender with a force field not being shot, an offender who left being dropped. Run on the build before the fix (`80b026c`) the same checks give 13 passed and 19 failed.
- The command matcher over both bots' real registrations (`bang_check`), the emote keeper, the exit parking of the stand's threads, the formation slots. All four Lua files compile.

Not tested in game:
- Two attackers inside the same second, so that the second one waits in the queue while the bot is busy with the first. Only the 32 checks cover that. A second in-game run was started, but the bot's client had lost its connection before it began, so it says nothing about the code.
- The aura and the rule that it never hits the owner or the bots: the aura was not run in game in this round.
- The sentry with a gun, a rocket, a bat or a stop sign as the damage source: only fists were tried. The sentry reads the game's `BodyEffects.LastDamager`; whether the game sets it for every weapon is not known.
- A bot resetting when it is knocked out or grabbed with the sentry on.
- `ss`, the formation and the emote on the final build. I measured them in game on earlier builds (the 0.36 s delay of the owner's position and the emote's animation track, both noted in the code comments), but the final build only has the checks without the game (`slots_check`, `emote_check`, `park_check`).
- The pose file with two bars loaded, the real keyboard paths of the bar (the commands were sent through the bar's own function), the look of the bar on other screen sizes.
- The stand beyond `s`, `v` and `exit`.

Things you may trip over:
- A command typed in the bar goes to every online bot, so `exit` ends the sniper and the stand together. A filter by kind is possible; I did not build it.
- Two bars loaded on one PC both write `owner_pose.txt`. It only matters for `ss`.
- The stand's `exit` parks every thread at its next `task.wait`, `wait`, `spawn`, `defer` or `delay` and disconnects the connections the script keeps in `GlobalConnection`. A loop or callback that neither waits through those calls nor sits in that list is not stopped by it. I did not audit the whole script for one.
- The sentry can name the wrong player. It trusts the game's `LastDamager`, and a name that did not change is still counted when that player is within 150 studs. It happened once in my runs: after the knock-out on the platform, when the body landed, it queued a player who had taken no part in the run. The rule is not changed.
- An alt that is in the server but has not started the script yet is not on the whitelists, so the running bots can target it until it starts. Put its user id in `Whitelist` in the loader to cover it.
- Left as they were: the remote `Handler`'s `Unload` does not work, `VoidView` is not read, `ForceExclusive!` and `DisableExclusive!` do nothing.

## Board codes: what was tested, and what was not

Code of commit `6c596f2`; the commit after it only adds one comment line.

- **Offline** (`luau`, the block cut out of both bots, stubs for the game, a virtual clock instead of `task.wait`): 18 checks pass. The two copies of the block are the same text apart from the preamble (three definitions in the sniper, two in the stand). The parser on the board exactly as I measured it (37 labels, in the order the game returned them) gives BUILD!, BUDDY, PAW, TURKEY! and nothing else. 24 parser cases: rich text, a later header, hidden entries, a line that is only a bracket, ties on `LayoutOrder`, input in any order, an over-long word, no header, an empty board. The reader on a fake tree with three Parts of which only one holds the board. A look sends four codes 5 s apart in board order and reports once; a second look sends nothing. The board pass and a remote-list loop share the 5 s spacing and never fire inside the same 5 s. A code added later goes out at the next look and the old ones are not repeated. A second run of the script takes over from the first (four sends, not eight). `exit` leaves the unsent codes unmarked and sends nothing more. No board, no player data (gives up after 30 s) and no remote each end quietly. The stand's copy: a look, `exit` (the stand's wrapper parks the thread) and the watcher. One parser case failed at first (a line with only "(x)" counted as a code) and is fixed.
- **In game**, on a public server, running the block from the pinned GitHub copy of `6c596f2` on the client with the script's own names stubbed (not the whole bot):
  - The sniper's copy on one sniper account: cash 504,988 to 2,504,988. +500,000 at 0.5 s (BUILD!), +500,000 at 5.5 s (BUDDY), nothing at about 10.5 s (PAW, redeemed on that account earlier by hand), +1,000,000 at 15.4 s (TURKEY!). It finished at 20.3 s and reported "codes from the board sent: BUILD!, BUDDY, PAW, TURKEY!". No warnings.
  - The stand's copy on a second account that had not used any of the codes: cash 5,081 to 2,505,081. +500,000 at 0.5 s, 5.4 s and 10.4 s, +1,000,000 at 15.4 s. It finished at 20.3 s. No warnings.
  - By hand before that: `EnterPromoCode` "PAW" paid +500,000 once; the same code again paid nothing and showed no message.
- **Not verified in game:** the whole bot started from the new file (the edit in the sniper's start-up thread, the reply reaching the bar, the stand's block inside the stand script); a code that appears on the board while a bot is online; `exit` while a code is waiting. Whether the server accepts a code before `DataFolder` exists is not measured; the block waits for it on the assumption that it marks loaded player data. I did not restart your bots for a whole-file test because you were using them.
- These tests paid two of your accounts 2,500,000 each.

## Sentry with several bots: what was tested, and what was not

Code of commit `5b52694`.

- **Offline, one bot** (`luau`, the sentry block cut out of the file, a fake world and clock): 46 checks pass. They cover the old behaviour (detection, queue, stomp on kill, repeat offenders, a knocked-out or dead bot) and the new lines: knocked out, stomped, dead, dropped (left, no new hit, no character), the busy note after 4 s, a command that takes the bot, a forcefield job moving to the back of the queue. A single bot never reads or writes a claim file (the bus stubs raise an error if it does).
- **Offline, several bots** (the real bus code, the real roster code and the real sentry block, including the heartbeat, run for up to four bots at once over one fake disk, one clock and one fake world; the disk can make a write visible to the others only after a delay): 128 checks pass. Scenarios: the ordering rules; three bots and one offender (one takes it, the other two do nothing); two offenders go to two bots; five offenders over three bots; the first bot busy (fresh flag and stale flag); the holder frozen; the holder's loop stalled; `stop` on all bots and on the holder only; the holder busy so the claim is handed back; another owner's files ignored; a bot with the sentry off; `unsentry`; a bot in another server; a bot on an old build; the offender leaves; no bot free for 45 s; the same offender again after a finished job; two bots claiming in the same instant (write delay 0.15 s and 0.3 s); the claim rules failing; the disk failing for one bot and for all; stale files cleaned up; the line shown when the sentry goes on; six random runs with hits, busy bots, frozen bots and stops, which check that two bots never hold the same offender for more than the short hand-over time, that nothing stays unheld beyond the timeouts, and that everything ends parked.
- **Do the tests catch mistakes?** I broke the bot code twelve ways on purpose (no stand-down, turn order ignored, claim write failing, every peer counted as free, no hand-back, claims that never expire, no rotation by user id, no done mark, bots of other servers counted as free, the free flag always on, the free flag left on after `unsentry`, a forcefield job blocking the queue). Each one made at least one check fail. One change no check can see: delaying the "takes it" line by 0.35 s. It only keeps two lines from printing when two bots claim at the same moment.
- **Older tests** on the same code: the board codes (18 checks), the optional `!`, the park and emote loops all still pass; the file compiles (`luau-compile`, exit 0 for the sniper, the stand, the bar and the loader); the list of unknown globals in the sniper is the three it had before (`GunEquipCooldown`, `ModTable`, `getfpscap`).
- **In game, no combat.** The whole `sniper-bot.lua` of that commit (158,256 bytes) compiles in the executor. The bus code cut out of it, run in the executor with a private owner name and a private bot kind on the real disk, passed 15 checks: a claim and a `done` mark are written; `listfiles` returns the names as `dahood_bus\sentry_<id>.json` and the reader handles that form; both are read back; the times in milliseconds (about 1.8 trillion) come back exactly after the JSON round trip; a claim of another owner is ignored; a status file with `f.sr` is listed with its flag, and one with an empty `f` (the encoder writes it as an array) is listed without one; `DateTime.now()` agrees with `os.time()` within 2 s; `game.JobId` is a non-empty string. The probe files were deleted afterwards.
- **Not verified in game:** everything that needs two running bots and an offender: a bot taking an offender while the other stands down, the hand-over, the outcome lines in a real fight, the `sr` flag written by a running bot, and the friend case itself. No bot was running on the connected accounts when I finished and the owner account was not in the server, so I did not start the new file as a whole, and I did not switch the sentry on in a server with other players, because a hit during the test would have sent the bots after a real player. The shortest check: run the loader on two bots, switch `sentry` on, and let one of your other accounts (not whitelisted, not a bot) hit one of the bots. The bar shows one `Sentry: <name> hurt <bot> - <bot> takes it` line and the outcome line of that bot.
- **Known limits.** A job that waits in a long queue behind a long job is not taken over by an idle bot (a follow-up). With a very slow disk (0.3 s per write, far slower than a local disk) the bots need about a second to agree and may print the "takes it" line twice. The stand bot's sentry is the original one, alone and without a queue.

## Kicks: what was tested, and what was not

- **Offline** (`luau`, the real code cut out of `sniper-bot.lua` and out of the file before this round, a fake clock, a fake world, a fake disk): 188 checks pass, exit 0. They cover the pacing (the AUG fires 41 times in 10 s at 120 fps where the old code fired 1,200; the SMG 134, the Revolver 45, the Shotgun 9; an empty clip sends nothing; the switch off gives every frame again), the stomp and click gates, the real `ShootGun` function over 2 s (old 240 shots and 4,560 tasks, new 9 and 9; a failing governor falls back to every frame), the price and cash reading, and the purchase loops run as they are in the file: a gun with a server that answers after 0.3 s takes 2 clicks where the old loop took 38; a gun the server never grants ends after 12 s with 47 clicks where the old loop was still clicking after 1,200; ammo (2 purchases) 3 clicks against 38; armor, mask, no cash (no click, one line on the bar, quiet for a minute, then it buys), `BuyGiveUp = 0`. The staff check is the real `Check`: `ADMlN` is left for (the old check missed it), Moderators, Owner, Devs, Monetization, Contributed and an unknown role with rank 240 are, Members and Testers are not, the Roblox Verified exception holds, the attribute is read at the join and when it changes later, `StaffAttribute = false`, and a failing watcher does not break the role check. The black box: samples, the ring limits, the teleport note, the file is valid JSON even with a non-finite position, a disconnect writes both files and leaves the bar's roster, a failed teleport does not, the once-a-second check finds a prompt the event never announced and a prompt is handled once, a missing event does not stop the rest of the recorder, the exit file, the `kicks` command with no file, a kick file and a damaged file.
- **Do the tests catch mistakes?** I broke the new code 33 ways on purpose (governor never holds, a gap that is too short, a burst that does not restart, an empty clip that fires, stomps and clicks not paced, no cash check, loops that never give up, no pause after a failure, a price read that ignores the comma, no role folding, no rank rule, attribute not read or not watched, a disconnect that does not leave the bar, a failed teleport counted as a disconnect, counts never reset, rings never trimmed, commands not noted, the gun and purchase loops back to every frame, a governor or watcher that can break the bot, no once-a-second check, a prompt handled twice, a missing event that stops the recorder, a second sample right after another, `kicks` not finding the file). Each one made at least one check fail.
- **Compile and analysis.** `luau-compile` exit 0 for `sniper-bot.lua`, `loader.lua` and `command-bar.lua`. The analyzer reports the same 51 unknown global names for the sniper as before this round (the three that are not standard Roblox or executor names are `GunEquipCooldown`, `ModTable` and `getfpscap`, as before), and the same other warnings once line numbers are ignored. Every local the new block reads (`LocalPlayer`, `MainEvent`, `lib`, `RunService`, `Players`, `HttpService`) is declared above it.
- **Not verified in game.** My link to your computer dropped before I could run the new file, so none of this ran in a Roblox client: not the file as a whole, not the governor's effect on kills, not the shop code against the real shop, not the staff check with a real admin in the server, and not the recorder with a real disconnect (the event `GuiService.ErrorMessageChanged`, `GetErrorMessage` and `GetErrorCode` are used as documented; the once-a-second check exists because I could not confirm the event). Things that are assumed and can be wrong: that the game's shop names keep the price (`[AUG] - $2261`, measured earlier), that `DataFolder.Currency` is the cash (measured earlier), that `AdminPanelAllowed` turns true for admins (not seen), that the client can still write a file at the moment the disconnect prompt shows (not seen).
- **Shortest check, no combat:** load the loader on one spare account (not on the four in use), run `kicks` on the bar (it answers "no disconnect recorded yet" and proves the command reaches the bot), open `dahood_bus/blackbox_<bot>.json` and look for a new `samples` entry every second, and let one bot sit in the shop area with no cash (`BuyGiveUp` gives a line on the bar and then silence). Rolling back: the build before this round is commit `2eb314b` (`https://raw.githubusercontent.com/dagimthepro/Dahood/2eb314b325657e877618b6a7c9f96d716d7b7171/sniper-bot.lua`).
