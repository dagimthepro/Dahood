# Commands

The finished command lists for the sniper and the stand. The two big tables are generated from the text the bar's `help` command shows (`command-bar.lua`), so this file and `help` agree. Names are the ones the bots really register.

## How to type them

- On the main account press `;`, type, press Enter. `Esc` closes the bar. Nothing goes through Roblox chat.
- Autofill: the commands that fit are listed under the bar. `Tab` completes the top one, `Up` and `Down` pick another, a click takes it. After a command that takes players (`whitelist de`) the players in the server are listed with their avatar, best match first. After `emote` the emotes are listed and their names are blue.
- `help` lists every command of the bots you picked in the loader (sniper or stand). `help <command>` explains one command. `help sniper` and `help stand` show the other list. The bar answers `help` itself, the bots never see it.
- The `!` at the end is optional: `summon` works like `Summon!`, `k name` like `K! name`.
- A command goes to every bot that is online for your account, sniper and stand alike. That includes `exit`, `stop`, `re`, `rj` and `leave`.

## Sniper: what changed

**Summon, follow, vanish, exit**
- `s` summons the bots and they stay where they stand. `s <player>` stomps that player, as before.
- `ss` is the spread summon. The bots line up in rows behind you, `FormationColumns` (2) side by side, `FormationSpacing` (5) studs apart, the first row `FormationRadius` (6) studs behind you, nobody in front and nobody on top of anybody. Then they follow you, gliding and not walking, and do the emote all the time. `ss <player>` follows that player instead. They take your real position from a file the bar writes about 30 times a second (`FollowPose`), which is about 0.3 s ahead of what Roblox shows them.
- `v` vanishes the bots into the void (`VoidingPrefix`). `void` is the void *screen*, a different command.
- `exit` makes the bots leave the script. The sniper gives back the settings it changed (animation ids, volume, graphics quality, fallen-parts height), unequips its gun and deletes its status file. The stand does the same for what it changed and respawns if it had vanished. Because every command goes to every bot, `exit` ends the sniper and the stand together.
- `emote <name>` picks the emote the bots stay on, with `ss` or without. A name from the list (the start of a name is enough), the id of any catalog emote, `anim <animation id>`, `default` (the `FollowEmote` setting) or `off`. Without a name it lists the choices. Any other command ends the emote; `emote` and `ss` start it again.

**Attack loops**
- `l <player>` (loop kill): the bots knock the player out, hide in the void while they are down, come back when they get up, and repeat.
- `ls <player>` (new): knock, stomp, repeat. Both loops run until you give another command (`s`, `ss`, `stop`, ...).

**Whitelists and aura**
- You and every bot are always on both the normal whitelist and the aura whitelist. The bots are found through their status files, and the lists are topped up once a second, so a bot that is online is on them within a second of its first status file, and a name you remove or clear comes back.
- The aura, `k`, `b`, `a`, `l` and `ls` never target you or a bot.
- `auraw <names>` puts those players on the aura whitelist. Plain `auraw` puts everyone who is inside the aura range right now on it. `unauraw` / `unaurar` take names off, `clearauraw` empties the list.
- The whitelist commands no longer touch the list of targets. `clearlist` empties that one.

**Sentry**
- `sentry` guards you, every bot and every whitelisted player from the moment it is on. `sentrys` does the same and also stomps. `unsentry` turns it off.
- How it decides: every 0.1 s it looks at each guarded player. When their health or armor drops, or they are knocked out, the player named in the game's own `BodyEffects.LastDamager` value is the offender. That is the game's record of who hurt them last, so it does not depend on the weapon (in game I only saw it set by fist hits; guns, rockets, bats and stop signs were not tried). A name that did not change since the last look only counts while that player is within 150 studs or is attacking or firing, so a hit from ten minutes ago does not send the bots after somebody.
- What the bots do: `sentry` knocks the offender out. `sentrys` knocks them out and stomps them. Whoever kills a guarded player (they are stomped dead) is knocked out and stomped in both modes. You, the bots and whitelisted players are never offenders.
- One bot per offender: with several sniper bots online, each offender is taken by exactly one bot and the others stay in the void. The bot is the one that can act right now (sentry on, not busy, not knocked out, in this server) with the fewest jobs; among equals the turn moves with the offender's user id, so two offenders go to two different bots and three or more are spread over the bots. The bots agree through a small file per offender in `dahood_bus/`, which the bot that took the offender renews once a second. If that bot stops working on the offender (it is knocked out, a command takes it, or it is busy for more than 2 s), another bot takes over. A bot that works alone does it as before and writes no files.
- What the bar shows, one line per step: `Sentry: <offender> hurt <player> - <bot> takes it` (with `(queued)` when that bot has other jobs), then `Sentry: <offender> knocked out`, `stomped`, `is dead`, or `dropped <offender> (<reason>)` (left the game, no character, no new hit for 45 s, a command took the bot, or no bot was free for 45 s). A bot that cannot start says why after 4 s (a command has it, buying or reloading, knocked out), and a bot that waits for a forcefield says so once.
- Offenders that wait for the same bot (more offenders than bots) wait in a queue in the order they showed up, so the second is not dropped. An offender that is already waiting is not added twice: a new hit renews the job's 45 s and a kill upgrades it to a stomp job. A job that is not finished after 45 s is dropped. While another command has the bot (a loop, a stomp, buying, reloading) its queue waits; an offender who cannot be hurt yet (forcefield, carried) does not hold up the one behind it.
- Every command that takes the bot (`s`, `v`, `ss`, `stop`, `re`, `k`, `a`, `l`, `ls`, stomp, and `b` once it has carried someone) ends the sentry's work on that bot, and the bar says which offenders were dropped. The sentry itself stays on, so the next hit is handled again. A `b` that is refused (whitelisted player, invalid name) does not touch the sentry, but a `b` that cannot start (the target has a forcefield or no character) leaves the bot marked busy and the sentry waits: type `stop` to free it.
- Whitelists are per bot (`whitelist` is kept in that client's memory). The sentry guards the normal whitelist only, not the aura whitelist (`auraw`). The line shown when the sentry goes on names the whitelisted players in the server, as the first bot sees its list.
- A bot that is knocked out or grabbed while the sentry is on resets its character right away. When the queue is empty the bots go back into the void, or back to their places when they are following you.

## Codes (no command)

- At start the bots read the codes on the board near the bank and redeem them, 5 s apart, and they look at the board again every minute for new ones. The sniper does this first and then goes through the script's remote code list. The stand does it as well. The stand's `code` command still redeems the remote list.

## Sniper commands (69 rows)

### Summon

| Command | Arguments | What it does |
| --- | --- | --- |
| `s` | `[player]` | Summon the bots behind you; they stay where they stand. With a player name they stomp that player. |
| `ss` | `[player]` | Spread summon: the bots line up in rows behind you, follow you and do the emote all the time. With a player name they follow that player. |
| `v` |  | Vanish: the bots hide in the void. |
| `stop` |  | Stops what the bots are doing: attack, aura, following, emote. |
| `re` |  | Reset the bots' characters. |
| `exit` |  | The bots leave the script. |
| `rj` |  | The bots rejoin the server (owner only). |
| `leave` |  | The bots leave the game (owner only). |

### Emotes

| Command | Arguments | What it does |
| --- | --- | --- |
| `emote` | `[name \| id \| default \| off]` | Pick the emote the bots stay on, with ss or without. A name from the list, the id of any catalog emote, default, or off. Without a name it lists the choices. |
| `floss` |  | Loop the floss animation. |
| `inv` |  | Loop the inv animation. |
| `haunt` |  | Loop the haunt animation. |
| `float` |  | Loop the float animation. |
| `coin` |  | Loop the coin animation. |
| `zen` |  | Loop the zen animation. |
| `lay` |  | Loop the lay animation. |
| `beat` |  | Loop the beat animation. |
| `griddy` |  | Loop the griddy animation. |
| `custom` |  | Loop the custom animation from the loader settings. |
| `stopanim` |  | Stop the looping animation and the emote. |

### Attack

| Command | Arguments | What it does |
| --- | --- | --- |
| `k` | `<player>` | Knock the player out. |
| `b` | `<player>` | Knock the player out and bring them to you. |
| `a` | `<player>` | Auto kill: knock out and stomp the player again and again. |
| `l` | `<player>` | Loop kill: knock, hide in the void while they are down, come back when they get up and repeat. |
| `ls` | `<player>` | Loop kill with stomp: knock, stomp, repeat, until you give another command (summon, stop, ...). |

### Aura

| Command | Arguments | What it does |
| --- | --- | --- |
| `aura` |  | Attack everyone inside the aura range except you, the bots and the aura whitelist. |
| `unaura` |  | Turn the aura off. |
| `dist` | `<studs>` | Aura range in studs. |
| `auraw` | `[players]` | Aura whitelist: adds the players you name. Without a name it adds everyone inside the aura right now. |
| `unauraw` | `<players>` | Take players off the aura whitelist. |
| `unaurar` | `<players>` | Same as unauraw. |
| `clearauraw` |  | Empty the aura whitelist. |

### Whitelist

| Command | Arguments | What it does |
| --- | --- | --- |
| `whitelist` | `<players>` | The bots never attack these players. You and the bots are always on it. |
| `unwhitelist` | `<players>` | Take players off the whitelist. |
| `clearwhitelist` |  | Empty the whitelist. |
| `clearlist` |  | Empty the target list of k, b, a, l and ls. |
| `swhitelist` |  | Save the whitelist to a file. |
| `lwhitelist` |  | Load the whitelist from the file. |
| `rwhitelist` |  | Clear the whitelist and rewrite the file. |
| `dwhitelist` |  | Delete the whitelist file and clear the whitelist. |

### Sentry

| Command | Arguments | What it does |
| --- | --- | --- |
| `sentry` |  | You and the bots are guarded: whoever hurts you, a bot or a whitelisted player is knocked out. |
| `sentrys` |  | Same as sentry, and the offender is stomped too. |
| `unsentry` |  | Turn the sentry off. |

### Guns

| Command | Arguments | What it does |
| --- | --- | --- |
| `agun` | `<gun names>` | Add guns the bots buy and use. Names can be shortened, separate them with commas. |
| `ag` | `<gun names>` | Same as agun. |
| `g` | `<gun names>` | Same as agun. |
| `rgun` | `<gun names \| all>` | Remove guns from the list. |
| `rg` | `<gun names \| all>` | Same as rgun. |
| `r` | `<gun names \| all>` | Same as rgun. |
| `glist` |  | List the guns. |

### Settings

| Command | Arguments | What it does |
| --- | --- | --- |
| `so` | `<number>` | Stomp height. |
| `rso` | `<number>` | Random stomp offset. |
| `pred` | `<number>` | Prediction. |
| `mult` | `<number>` | Multiplier. |
| `time` | `<seconds>` | Seconds before the bot goes to the void after a job. |

### Other

| Command | Arguments | What it does |
| --- | --- | --- |
| `bind` |  | Anti stomp on. |
| `unbind` |  | Anti stomp off. |
| `void` |  | Void screen on. |
| `unvoid` |  | Void screen off. |
| `crew` |  | Join the crew set in the loader settings. |
| `uncrew` |  | Leave the crew. |
| `showsc` |  | Show the bots' screen. |
| `hidesc` |  | Hide the bots' screen. |
| `fp` |  | Fake position on. |
| `unfp` |  | Fake position off. |
| `forceexclusive` |  | Does nothing (kept for old scripts). |
| `disableexclusive` |  | Does nothing (kept for old scripts). |
| `kicks` |  | Each bot tells its last disconnect: what the server said, how long the bot had been in and what it sent in the last seconds. |

### Help

| Command | Arguments | What it does |
| --- | --- | --- |
| `help` | `[command \| sniper \| stand]` | List the commands of the bots you picked, or explain one command. It is not sent to the bots. |

## Stand commands (167 rows)

Names that start with `.` or `/` are typed with it.

### Summon

| Command | Arguments | What it does |
| --- | --- | --- |
| `s` |  | Summon the stand (same as summon!). |
| `summon` |  | Summon the stand. |
| `summon1` |  | Summon variant 1. |
| `summon2` |  | Summon variant 2. |
| `summon3` |  | Summon variant 3. |
| `killer queen` |  | Summon this stand. |
| `star platinum` |  | Summon this stand. |
| `star platinum: the world` |  | Summon this stand. |
| `star platinum : overheaven` |  | Summon this stand. |
| `star platinum, za warudo` |  | Summon this stand. |
| `za warudo : over heaven` |  | Summon this stand. |
| `c moon` |  | Summon this stand. |
| `d4c` |  | Summon this stand. |
| `king crimson` |  | Summon this stand. |
| `made in heaven` |  | Summon this stand. |
| `vanish` |  | Vanish the stand. |
| `desummon` |  | Vanish the stand. |
| `v` |  | Vanish the stand. |
| `exit` |  | The bot leaves the script. |

### Attack

| Command | Arguments | What it does |
| --- | --- | --- |
| `attack` |  | Stand attacks (it needs to be in your crew). |
| `unattack` |  | Stop attacking. |
| `stab` |  | Stab attack. |
| `unstab` |  | Same as unattack. |
| `gkill` |  | Gun kill; unattack or summon stops it. |
| `.aura` |  | Aura on, the stand follows you. |

### Whitelist

| Command | Arguments | What it does |
| --- | --- | --- |
| `whitelist` | `<player>` | Add players to the whitelist. |
| `wl` | `<player>` | Add players to the whitelist. |
| `unwhitelist` | `<player>` | Remove players from the whitelist. |
| `unwl` | `<player>` | Remove players from the whitelist. |

### Guns

| Command | Arguments | What it does |
| --- | --- | --- |
| `.rifle` |  | The stand uses the rifle. |
| `.lmg` |  | The stand uses the lmg. |
| `.aug` |  | The stand uses the aug. |
| `.multi` |  | Gun mode: aug and rifle. |

### Attack modes

| Command | Arguments | What it does |
| --- | --- | --- |
| `combat` |  | Default attack: combat. |
| `knife` |  | Knife attack. |
| `pitch` |  | Pitchfork attack, bigger hitbox. |
| `sign` |  | Stop sign attack, bigger hitbox. |
| `whip` |  | Whip attack, bigger hitbox. |
| `hidden` |  | Stand attacks from under the target. |
| `default` |  | Stand attacks the target from the sky. |
| `drop` |  | Drop the target. |
| `throw` |  | Throw the target. |
| `.resolver` |  | Resolver on, for players who use anti. |
| `.noresolver` |  | Resolver off. |
| `light` |  | Attack type: light. |
| `heavy` |  | Attack type: heavy. |

### Target

| Command | Arguments | What it does |
| --- | --- | --- |
| `bring` | `<player>` | Bring the target. |
| `b` | `<player>` | Bring the target. |
| `smite` | `<player>` | Fling the target. |
| `view` | `<player>` | View the target. |
| `frame` | `<player>` | The stand follows the target. |
| `.unframe` |  | The stand stops following the target. |
| `bag` | `<player>` | Bag the player. |
| `arrest` | `<player>` | Arrest the target (the stand must be a police). |
| `knock` | `<player>` | Knock the target out. |
| `k` | `<player>` | Knock the target out. |
| `taser` | `<player>` | Taser the target. |
| `autokill` | `<player>` | Loop kill the target. |
| `akill` | `<player>` | Loop kill the target. |
| `stomp` | `<player>` | Stomp the target. |
| `st` | `<player>` | Stomp the target. |
| `annoy` | `<player>` | Annoy the target. |
| `kannoy` | `<player>` | Annoy the target with a knife. |
| `gknock` | `<player>` | Knock the target out with a gun. |
| `gk` | `<player>` | Knock the target out with a gun and strafe. |
| `gstomp` | `<player>` | Stomp the target with a gun. |
| `gs` | `<player>` | Stomp the target with a gun. |
| `gauto` | `<player>` | Autokill the target with a gun. |
| `gbring` | `<player>` | Knock the target out with a gun and bring it. |
| `rk` | `<player>` | Break the target's right leg. |
| `rk1` | `<player>` | Break both of the target's legs. |
| `rm` | `<player>` | Destroy the target's body. |
| `break` | `<player>` | Break the target's lower torso. |
| `blow` | `<player>` | Only use it if the target is near you. |
| `doggy` | `<player>` | Only use it if the target is near you. |
| `sit` | `<player>` |  |
| `trail` | `<player>` |  |
| `ch` | `<player>` |  |
| `.god` | `<player>` |  |

### Masks and hover

| Command | Arguments | What it does |
| --- | --- | --- |
| `hide` |  | The stand buys a mask and hides the display. |
| `.surgeon` |  | Change the mask. |
| `.paintball` |  | Change the mask. |
| `.pumpkin` |  | Change the mask. |
| `.hockey` |  | Change the mask. |
| `.ninja` |  | Change the mask. |
| `.riot` |  | Change the mask. |
| `.hover` |  | Change the hover animation. |
| `.flyv1` |  | Change the hover animation. |
| `.flyv2` |  | Change the hover animation. |
| `.glide` |  | Change the hover animation. |
| `.heaven` |  | Change the hover animation. |
| `automask` |  | Automask on. |
| `unautomask` |  | Automask off. |
| `.skull` |  | Change the mask. |

### Teleport

| Command | Arguments | What it does |
| --- | --- | --- |
| `tp` | `<place>` | Teleport the owner (to, goto work too). |
| `to` | `<place>` | Teleport the owner. |
| `goto` | `<place>` | Teleport the owner. Places: bank, roof, club, casino, ufo, mil, school, shop1, shop2, rev, db, pool, armor, subway, subway1, sewer, wheel, safe1 to safe5, basketball, boxing, bull. |

### DHC

| Command | Arguments | What it does |
| --- | --- | --- |
| `autodrop` |  | Drop cash. |
| `unautodrop` |  | Stop dropping cash. |
| `wallet` |  | Equip the wallet. |
| `unwallet` |  | Unequip the wallet. |
| `caura` |  | Cash aura on. |
| `uncaura` |  | Cash aura off. |
| `dcash` |  | The stand drops 15k, or the most DHC possible. |

### Stand positions

| Command | Arguments | What it does |
| --- | --- | --- |
| `left` | `<player>` | Stand position: left. |
| `right` | `<player>` | Stand position: right. |
| `back` | `<player>` | Stand position: back. |
| `under` | `<player>` | Stand position: under. |
| `upright` | `<player>` | Stand position: up right. |
| `upleft` | `<player>` | Stand position: up left. |
| `mid` | `<player>` | Stand position: middle. |
| `upmid` | `<player>` | Stand position: up middle. |

### Other

| Command | Arguments | What it does |
| --- | --- | --- |
| `ac` |  | Autocall: if you equip a phone the stand calls you. |
| `rejoin` |  | Rejoin. |
| `rj` |  | Rejoin. |
| `leave` |  | Leave. |
| `.autosave` |  | Saves you when you are knocked. |
| `.unautosave` |  | Autosave off. |
| `re` |  | Reset the stand. |
| `heal` |  | The stand heals. |
| `song` |  | Play the custom song from the settings. |
| `stopaudio` |  | Stop the music. |
| `stop` |  | Pause the stand. |
| `crew` |  | Join the crew. |
| `uncrew` |  | Leave the crew. |
| `boxing` |  | Box farm. |
| `unblock` |  | Break the weld. |
| `pose1` |  | Pose 1. |
| `pose2` |  | Pose 2. |
| `pose3` |  | Pose 3. |
| `police` |  | Show the join. |
| `autoweight` |  | Autoweight. |
| `lettuce` |  | Lettuce on. |
| `lowgfx` |  | Low graphics. |
| `unjail` |  | Unjail the stand. |
| `barrage` |  | Barrage. |
| `muda` |  | Muda. |
| `ora` |  | Ora. |
| `vhc` |  | Spawn a vehicle. |
| `showsc` |  | Show the game screen. |
| `hidesc` |  | Hide the game screen (3D rendering off). |
| `cl` |  | Open the developer console. |
| `ucl` |  | Close the developer console. |
| `refresh` |  |  |
| `code` |  | Redeem the promo codes of the script's list (it takes a while). |
| `say` | `<text>` | Say the text in chat. |
| `bind` |  | AntiStomp on. |
| `unbind` |  | AntiStomp off. |
| `mimic` |  |  |
| `unmimic` |  |  |
| `sentry` |  | Sentry on (the stand's own sentry). |
| `unsentry` |  | Sentry off. |
| `.classic` |  | Smoothing off. |
| `classic` |  | Smoothing off. |
| `.smooth` |  | Smoothing on. |
| `smooth` |  | Smoothing on. |
| `.walk` |  | Pause the stand and walk. |
| `.t` |  | Say the current target in chat. |
| `.laststomp` |  | Toggle last stomp. |
| `.bull` |  |  |
| `.seat` |  |  |
| `.unsit` |  |  |
| `.revange` |  |  |
| `.stompn` |  |  |
| `/restore` |  |  |
| `/destroy` |  |  |

### Help

| Command | Arguments | What it does |
| --- | --- | --- |
| `help` | `[command \| sniper \| stand]` | List the commands of the bots you picked, or explain one command. It is not sent to the bots. |

## Settings that matter for the new commands (`loader.lua`)

Set them in the tables at the top of `loader.lua`, or for one session with `getgenv().DahoodConfig = { Sniper = { ... } }` on each alt before running the loader.

| Setting | Default | What it does |
| --- | --- | --- |
| `SummonPrefix` | `"S"` | The text that summons the bot. |
| `VoidingPrefix` | `"V"` | The text that sends the bot into the void. |
| `SpreadPrefix` | `"SS"` | The text for the spread summon and follow. |
| `FormationRadius` | `6` | Studs from you (or from the player followed) to the first row. |
| `FormationSpacing` | `5` | Studs between bots, sideways and from row to row. |
| `FormationColumns` | `2` | Bots side by side in a row. `1` is a single file behind you. |
| `FollowSmoothing` | `7` | How fast a following bot closes the gap per second. |
| `FollowPose` | `true` | Read your real position from the file the bar writes. |
| `FollowLead` | `false` | Seconds a bot aims ahead of you while you move. `false` means 1 / `FollowSmoothing`, `0` switches it off. |
| `FollowEmote` | `131108940793568` | The emote the bots play all the time after `ss`, and what `emote default` picks. `false` means none. |
| `BlockInterval` | `0.05` | Seconds between the bots' Block remote calls. `0` is every frame, like the original, and lags the server. |
| `FireGovernor` | `true` | Guns fire at the pace the game's own client allows (the AUG about 4 shots a second) instead of once per frame, and the two settings below pace stomps and shop clicks. `false` is the original for all three: every frame. |
| `StompInterval` | `0.25` | Seconds between the bots' Stomp remote calls (while `FireGovernor` is `true`). `0` is every frame, like the original. |
| `BuyClickInterval` | `0.25` | Seconds between clicks on a shop item while a bot buys (while `FireGovernor` is `true`). `0` is every frame, like the original. |
| `BuyGiveUp` | `12` | Seconds a purchase may take before the bot stops, says so on the bar and leaves that item alone for a minute. Before buying, the bot also compares the price in the item's name with its cash. `0` is the original: never give up, no cash check. |
| `StaffAttribute` | `true` | Also leave the server when a player gets the game's admin panel attribute (`AdminPanelAllowed`, or `AdminPanel`). `false` keeps only the group role check. |
| `Blackbox` | `true` | Keep `dahood_bus/blackbox_<bot>.json` up to date and write a `kick_<bot>_<time>.json` at a disconnect. The `kicks` command reads it. |
| `AuraRange` | `30` | Aura range in studs. `dist <studs>` changes it while running. |
