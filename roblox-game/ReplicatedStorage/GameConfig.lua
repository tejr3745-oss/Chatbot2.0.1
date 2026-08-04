-- ModuleScript: ReplicatedStorage/GameConfig
-- Shared settings for the Sky Coin Rush Roblox game.

local GameConfig = {}

GameConfig.RoundLengthSeconds = 120
GameConfig.IntermissionSeconds = 15
GameConfig.TargetScore = 25
GameConfig.CoinValue = 1
GameConfig.CoinRespawnSeconds = 4
GameConfig.CoinCount = 18
GameConfig.ArenaRadius = 90
GameConfig.ArenaY = 10

GameConfig.Colors = {
	Coin = Color3.fromRGB(255, 214, 64),
	Lobby = Color3.fromRGB(80, 140, 255),
	Arena = Color3.fromRGB(86, 196, 120),
	Danger = Color3.fromRGB(255, 88, 88),
}

return GameConfig
