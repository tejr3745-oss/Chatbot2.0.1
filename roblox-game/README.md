# Sky Coin Rush Roblox Game

Sky Coin Rush is a round-based Roblox coin collector. The server builds the arena, spawns collectible coins, tracks leaderstats, runs timed rounds, and announces winners. The client LocalScript creates a polished HUD and coin collection feedback.

## Files

- `ReplicatedStorage/GameConfig.lua` — shared ModuleScript for round timing, arena size, coin values, and colors.
- `ServerScriptService/SkyCoinRush.server.lua` — server Script that creates the map, coins, remotes, leaderstats, and game loop.
- `StarterPlayerScripts/SkyCoinRush.client.lua` — LocalScript that creates the player's UI and client-side feedback.

## Roblox Studio setup

1. In Roblox Studio, create a new Baseplate place.
2. Add a ModuleScript named `GameConfig` under `ReplicatedStorage` and paste in `ReplicatedStorage/GameConfig.lua`.
3. Add a Script named `SkyCoinRush` under `ServerScriptService` and paste in `ServerScriptService/SkyCoinRush.server.lua`.
4. Add a LocalScript named `SkyCoinRush` under `StarterPlayer > StarterPlayerScripts` and paste in `StarterPlayerScripts/SkyCoinRush.client.lua`.
5. Press **Play**. The server will generate the arena automatically.

## How to play

- Collect glowing gold coins around the arena.
- Each coin adds 1 point to your `leaderstats` Coins score.
- The first player to reach the target score wins, or the highest score wins when the timer ends.
- Edit `GameConfig.lua` to tune round length, target score, coin count, and arena size.
