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

Coming next (Phase 4): leaderboards, daily rewards, achievements, settings, Robux items.

## Fair play

The server decides everything: it times the meter itself, works out the whole roll with
`src/shared/RollSim.luau`, and pays the egg and Sheets. Players' games only draw the roll (using the same
RollSim, so every screen agrees with the server).

## Changing the game

Almost every number is in `src/shared/Config.luau`: meter speed, grade zones, roll physics, upgrade prices,
egg zone distances and sounds.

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
tools/sim/                   <- a fake Roblox for testing the scripts without Studio
```

## How to run it

Every time: double-click **START HERE.bat** in this folder (it gets the newest version and starts Rojo;
leave its window open), then in Studio click **Plugins > Rojo > Connect**. To play on Xbox/phone: **File > Publish**.

**Turn on saving:** in Studio go to **Home > Game Settings > Security** and turn on **Enable Studio Access to
API Services**.

## Tests (for Claude)

```bash
python3 tools/sim/build.py tools/sim/test_launch.luau && luau tools/sim/run.luau   (also test_pets, test_progress, balance)
```
