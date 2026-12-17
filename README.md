# ROLL A TOILET PAPER FOR AN EGG

Stand on a launch pad, stop the power meter in the green, and watch your toilet paper roll unroll down the
track. The farther it gets, the better the egg you win. Spend Sheets on upgrades to roll farther.

## Phase 1 (what's in the game now)

- **World 1: The Bathroom.** A spawn plaza, 4 launch pads, and a 2600-stud track with giant toilets, rubber
  ducks, soap and spare rolls. It's built by code when the server starts (`src/server/Map.luau`), so you only
  see it after you press **Play**.
- **The launch meter.** A marker slides back and forth. Stop it with a click, a tap, Space, or **A** on Xbox.
  Grades: PERFECT! / Excellent / Great / Good / Weak. Pure timing skill, no luck.
- **The roll.** It spins, lays a paper trail behind it, shrinks down to the cardboard tube, then the tube
  scrapes to a stop. Your camera follows your roll, with the live distance, speed, paper left and the next egg.
- **Egg zones.** Basic 0, Bathroom 100, Golden 250, Rainbow 500, Diamond 1000, Secret 2000+ studs.
- **Sheets (money)** for every stud rolled, plus a bonus for good grades.
- **Upgrades.** Strength (faster launch) and Endurance (more paper, a bigger roll).
- **Saving.** Sheets, upgrades, best distance and eggs save when you leave.

## Phase 2: pets

- **Hatch eggs** in MY EGGS (x1 or x3). The egg wobbles, cracks and your pet pops out. 24 bathroom pets in 6
  eggs, from Common to Secret. Each egg card shows what's inside.
- **MY PETS:** equip up to 3, Equip Best, favorite (can't be deleted), delete. Equipped pets float behind you
  and multiply your Sheets.

## Phase 3: going further

- **Paper types** (PAPER menu): Basic White, Golden, Rainbow, Diamond, Radioactive, Alien, Cosmic, plus a
  Secret paper for completing the whole Pet Index. Each one is faster, longer, earns more and is luckier.
- **Rebirth** (top right): reset Sheets and upgrades for permanent extra Sheets and launch power.
- **Luck:** better paper makes rare pets more likely.
- **Golden pets:** 5 of the same pet -> 1 golden one with a much bigger boost (1% of hatches are golden too).
- **Pet Index:** every pet you've found. Each finished egg page = +10% Sheets forever.
- Balance: checked with `tools/sim/balance.luau` (a pretend player playing for 8 hours).

## Phase 4: coming back + Robux

- **Leaderboards:** 4 global boards in the spawn plaza (Best Distance, Most Rebirths, Pets Hatched, Perfect
  Launches; they only fill in the published game). The Tab list shows Best, Rebirths and Sheets.
- **Daily rewards:** 7-day streak (eggs, Sheets, 2x boosts). Pops up when it's ready.
- **Goals:** 19 achievements that give eggs, Sheets and boosts.
- **Boosts:** 2x Sheets and 2x Luck with timers under your Sheets.
- **Settings** (the ... button): sound effects, hide other players' pets/rolls, and **codes**
  (RELEASE, FLUSH, TOILETPAPER; change them in Config.Codes).
- **Shop** (Robux): 2x Sheets, +2 Pet Slots, Lucky and Smart Auto game passes; Sheets packs and 2x boosts.

### Turning on the Robux shop

1. Go to create.roblox.com > your game > **Monetization**.
2. Make the **Passes** (2x Sheets, +2 Pet Slots, Lucky) and **Developer Products** (Pile of Sheets,
   Mountain of Sheets, 2x Sheets 30 min, 2x Luck 30 min).
3. Send Claude the ID numbers, or paste them into `Config.GamePasses` / `Config.Products` (`Id = 0` means
   "not for sale yet").

Ideas for later: more worlds (Mansion, Sewer, Space Bathroom), trading, pet mutations, events.

## Fair play

The server decides everything: it times the meter itself, works out the whole roll with
`src/shared/RollSim.luau`, and pays the egg and Sheets. Players' games only draw the roll (using the same
RollSim, so every screen agrees with the server).

## Changing the game

Almost every number is in `src/shared/Config.luau`: meter speed, grade zones, roll physics, upgrade prices,
egg zone distances and sounds.

## Phase 5: worlds

Rebirth to unlock new worlds (the WORLDS button under Rebirth). Each one has its own track, 3 new eggs and
12 new pets. Rolling is harder there, but every Sheet is worth more.

| World | Unlocks at | Rolls | Sheets | Eggs |
|---|---|---|---|---|
| 1. The Bathroom | start | normal | x1 | Basic, Bathroom, Golden, Rainbow, Diamond, Secret |
| 2. The Mansion | 3 rebirths | 3x harder | x3 | Mansion, Chandelier (700), Royal (1800) |
| 3. The Sewer | 6 rebirths | 8x harder | x10 | Sewer, Slime (700), Toxic (1800) |
| 4. Space Bathroom | 10 rebirths | 24x harder | x40 | Rocket, Galaxy (700), Black Hole (1800) |

- Each world has its own best distance and its own look: gold toilets, pillars and chandeliers in the Mansion;
  pipes, slime and toxic barrels in the Sewer; rockets, planets and stars in Space. The sky changes too.
- You come back to the world you were in when you rejoin or respawn.
- The index now has 15 pages (60 pets). Finishing the 6 Bathroom pages still gives SECRET paper.
- 3 new goals for reaching each world.
- Balance check (pretend player): World 2 after ~50 min, World 3 after ~2.5 h, World 4 after ~10 h.
  Change the numbers in Config.Worlds.

## Phase 6: AUTO

The AUTO button (top right, under WORLDS) opens two switches. Both unlock at **1 rebirth**, or right away
with the **Smart Auto** game pass.

- **Auto Roll:** launch once from a pad and it keeps launching by itself with Good power (Great with Smart
  Auto). You can still press during the meter to hit it yourself. It stops if you walk off the pad or turn it off.
- **Auto Hatch:** eggs you win hatch right away. The results panel says which pet you got. If your pets are
  full, the egg is kept.
- The results panel closes by itself while Auto Roll is on.
- The numbers are in Config.Auto.

## Look (bright cartoon simulator style)

- **World 1 is now The Backyard:** checkered grass, wooden fences, blocky trees, stone cliffs with waterfalls,
  a windmill, stone gates with crowns, and a "Roll far! / Better eggs! / Higher rarity!" board. Other worlds
  got fences and stone gates too.
- **Screen:** a title banner at the top, glossy blue icon buttons on the left (Pets, Eggs, Upgrades, Paper,
  Index, Shop, Rewards, Achievements), a rainbow power meter with "Power: X%", a big red **Launch!** button
  (takes you to a free pad and starts the meter, then press it again to launch), and boost timers bottom left.
- **Animated:** icons wiggle, shine sweeps across buttons, the Launch button pulses (Rebirth pulses when you can
  rebirth), the left buttons pop in when you join, a bouncing "!" shows on Rewards when it's ready, and "+Sheets"
  floats up when you earn them.
- **Clean screen while rolling:** all buttons slide off the screen during your roll and come back after. Only the
  distance, the paper bar and the next egg show. No name tag on your own roll and no big zone text.
- **Compact tile menu:** a red Shop button on top, then a 2-column grid of small colored tiles (Pets, Eggs,
  Upgrades, Paper, Rebirth with a % badge, Worlds, Rewards, Goals, Index, Auto). Rebirths and Sheets show as small
  lines under it, Best is a small pill at the top, and a Rebirth progress bar with quick-buy buttons
  (+Strength, +Endurance, next Paper) sits at the bottom middle.
- **Lighting:** brighter colors (color correction, soft bloom, light haze) in every world.

## UI pictures (art/ui)

16 icons (Pets, Eggs, Upgrades, Paper, Index, Shop, Rewards, Achievements, Rebirth, Worlds, Auto, Settings,
Launch, Luck, Sheets, Crown). `art/Mockup.png` shows the compact tile layout they go in. To use them in the game:

1. In Studio: **View > Asset Manager > Bulk Import**, pick the PNGs in `art/ui`.
2. Right-click each one > **Copy Asset ID**, and send the numbers to Claude (or put them in `Config.UIImages`).

Until then the game shows emoji in the same spots. (The drawings are made by `tools/art`, so they can be changed.)

## Files

```
default.project.json         <- tells Rojo where everything goes in Studio
src/shared/Config.luau       <- all the numbers
src/shared/RollSim.luau      <- the roll's movement (same on server and players' screens)
src/server/Main.server.luau  <- starts the server, upgrades, saving timer
src/server/Map.luau          <- builds the world
src/server/Launch.luau       <- pads, meter timing check, rolls, rewards
src/server/PlayerData.luau   <- loading and saving
src/client/Meter.luau        <- the power meter
src/client/Rolls.luau        <- draws the rolls + the follow camera
src/client/Hud.luau          <- Sheets, best distance, live run info
src/client/Results.luau      <- the panel after your roll
src/client/Menus.luau        <- Upgrades, Paper, Eggs, Pets, Index, Rebirth menus
src/client/Hatch.luau        <- the egg hatching show
src/client/PetModels.luau    <- how every pet looks (3D)
src/client/PetsWorld.luau    <- pets following players
src/server/Pets.luau         <- hatching, equipping, golden pets
src/server/Rewards.luau      <- daily rewards, achievements, codes, boosts
src/server/Purchases.luau    <- Robux passes and products
src/server/Leaderboards.luau <- the global boards
src/client/Extras.luau       <- Daily, Goals, Shop, Settings menus + boost timers
src/client/Worlds.luau       <- the Worlds menu (travel) + each world's sky
src/client/Auto.luau         <- the AUTO menu (Auto Roll / Auto Hatch switches)
tools/sim/                   <- a fake Roblox for testing the scripts without Studio
```

## How to run it

Every time: double-click **START HERE.bat** in this folder (it gets the newest version and starts Rojo;
leave its window open), then in Studio click **Plugins > Rojo > Connect**. To play on Xbox/phone: **File > Publish**.

**Turn on saving:** in Studio go to **Home > Game Settings > Security** and turn on **Enable Studio Access to
API Services**.

## Tests (for Claude)

```bash
python3 tools/sim/build.py tools/sim/test_launch.luau && luau tools/sim/run.luau   (also test_pets, test_progress, test_extras, test_worlds, test_auto, test_style, balance)
```
