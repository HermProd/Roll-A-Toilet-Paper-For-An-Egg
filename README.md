# Toilet Paper Egg Game (first version)

## The game idea (my guess, change anything you want!)

- You hold a roll of toilet paper. **Click to roll it** and earn **Rolls** (that's your money).
- Walk up to the big **Egg** and hold **E** to spend 25 Rolls and hatch a pet.
- Every pet gives you more **Power**, so each click earns more Rolls.
- Pets: Bathroom Bunny (common), Plunger Pup, Bubble Bath Bear, and the super rare Golden Roll Dragon (1% chance!).
- Your Rolls, Eggs and Power save when you leave.

## What's in here

```
default.project.json            <- tells Rojo where everything goes in Studio
src/server/Leaderstats.server.lua  <- leaderboard + saving
src/tool/RollScript.server.lua     <- click the toilet paper to earn Rolls
src/egg/EggScript.server.lua       <- pay Rolls, hatch a pet
src/world/*.model.json             <- things in the world (Workspace > World): the blue Floor, the KHYE sign
```

`default.project.json` also makes the ToiletPaper tool (with its Handle part) and the Egg part (with its ProximityPrompt), so you don't have to build those by hand.

## How to run it (the easy way)

Every time: double-click **START HERE.bat** in this folder (it gets the newest version and starts Rojo; leave
its window open), then in Studio click **Plugins > Rojo > Connect**. To play on Xbox/phone: **File > Publish**.
(`rojo.exe` must be in this folder. It's not stored on GitHub.)

## How to run it (by hand)

1. Put these files in your GitHub repo folder on your computer.
2. Open a terminal in that folder and run: `rojo serve`
3. Open Roblox Studio with a new **Baseplate** place.
4. Click the **Rojo** plugin button, then **Connect**. The scripts, tool and egg show up.
5. Press **Play**. Click to roll, then walk to the egg and hold E.

**Turn on saving:** in Studio go to **Home > Game Settings > Security** and turn on **Enable Studio Access to API Services**. (You have to publish the game first.) Without this the game still works, it just won't save.

## Ideas for next time

- A real egg shape and a toilet paper mesh
- Pets that follow you around
- A shop to buy bigger toilet paper rolls
- More eggs that cost more and have better pets
