-- Script: ServerScriptService/SkyCoinRush.server.lua
-- Creates and runs a complete round-based coin collecting game.
-- Setup: add GameConfig to ReplicatedStorage, then place this Script in ServerScriptService.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("GameConfig"))

local remotesFolder = ReplicatedStorage:FindFirstChild("SkyCoinRushRemotes") or Instance.new("Folder")
remotesFolder.Name = "SkyCoinRushRemotes"
remotesFolder.Parent = ReplicatedStorage

local statusEvent = remotesFolder:FindFirstChild("StatusChanged") or Instance.new("RemoteEvent")
statusEvent.Name = "StatusChanged"
statusEvent.Parent = remotesFolder

local coinEvent = remotesFolder:FindFirstChild("CoinCollected") or Instance.new("RemoteEvent")
coinEvent.Name = "CoinCollected"
coinEvent.Parent = remotesFolder

local arenaFolder = Workspace:FindFirstChild("SkyCoinRushArena") or Instance.new("Folder")
arenaFolder.Name = "SkyCoinRushArena"
arenaFolder.Parent = Workspace

local coinsFolder = arenaFolder:FindFirstChild("Coins") or Instance.new("Folder")
coinsFolder.Name = "Coins"
coinsFolder.Parent = arenaFolder

local roundActive = false
local roundEndsAt = 0

local function createPart(name, size, position, color, anchored)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Anchored = anchored
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = arenaFolder
	return part
end

local function ensureArena()
	if arenaFolder:FindFirstChild("Baseplate") then
		return
	end

	local base = createPart("Baseplate", Vector3.new(220, 2, 220), Vector3.new(0, 0, 0), Config.Colors.Arena, true)
	base.Material = Enum.Material.Grass

	local lobby = createPart("LobbySpawn", Vector3.new(24, 1, 24), Vector3.new(0, 4, -125), Config.Colors.Lobby, true)
	lobby.Material = Enum.Material.Neon

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "SkyCoinRushSpawn"
	spawnLocation.Size = Vector3.new(18, 1, 18)
	spawnLocation.Position = Vector3.new(0, 6, -125)
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Material = Enum.Material.ForceField
	spawnLocation.Color = Config.Colors.Lobby
	spawnLocation.Parent = arenaFolder

	for index = 1, 12 do
		local angle = math.rad((index / 12) * 360)
		local wall = createPart("ArenaWall", Vector3.new(30, 18, 2), Vector3.new(math.cos(angle) * 112, 9, math.sin(angle) * 112), Config.Colors.Danger, true)
		wall.CFrame = CFrame.lookAt(wall.Position, Vector3.new(0, wall.Position.Y, 0))
		wall.Material = Enum.Material.Slate
	end
end

local function randomArenaPosition()
	local angle = math.random() * math.pi * 2
	local distance = math.random(12, Config.ArenaRadius)
	return Vector3.new(math.cos(angle) * distance, Config.ArenaY, math.sin(angle) * distance)
end

local function setPlayerScore(player, amount)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local coins = leaderstats:FindFirstChild("Coins")
		if coins then
			coins.Value = amount
		end
	end
end

local function teleportToArena(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CFrame.new(randomArenaPosition() + Vector3.new(0, 6, 0))
	end
end

local function createCoin(index)
	local coin = Instance.new("Part")
	coin.Name = "Coin_" .. index
	coin.Shape = Enum.PartType.Cylinder
	coin.Size = Vector3.new(0.6, 4, 4)
	coin.Orientation = Vector3.new(0, 0, 90)
	coin.Position = randomArenaPosition()
	coin.Color = Config.Colors.Coin
	coin.Material = Enum.Material.Neon
	coin.Anchored = true
	coin.CanCollide = false
	coin:SetAttribute("Available", true)
	coin.Parent = coinsFolder

	coin.Touched:Connect(function(hit)
		if not roundActive or not coin:GetAttribute("Available") then
			return
		end

		local character = hit.Parent
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player then
			return
		end

		coin:SetAttribute("Available", false)
		coin.Transparency = 1
		coin.CanTouch = false

		local leaderstats = player:FindFirstChild("leaderstats")
		local coins = leaderstats and leaderstats:FindFirstChild("Coins")
		if coins then
			coins.Value += Config.CoinValue
			coinEvent:FireClient(player, coins.Value)
		end

		task.delay(Config.CoinRespawnSeconds, function()
			coin.Position = randomArenaPosition()
			coin.Transparency = 0
			coin.CanTouch = true
			coin:SetAttribute("Available", true)
		end)
	end)
end

local function ensureCoins()
	coinsFolder:ClearAllChildren()
	for index = 1, Config.CoinCount do
		createCoin(index)
	end
end

local function setupLeaderstats(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = leaderstats
end

local function getWinner()
	local winner = nil
	local bestScore = -1
	for _, player in Players:GetPlayers() do
		local coins = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Coins")
		if coins and coins.Value > bestScore then
			winner = player
			bestScore = coins.Value
		end
	end
	return winner, bestScore
end

local function broadcastStatus(message, secondsLeft)
	statusEvent:FireAllClients({
		message = message,
		secondsLeft = secondsLeft,
		targetScore = Config.TargetScore,
	})
end

local function startRound()
	roundActive = true
	roundEndsAt = os.clock() + Config.RoundLengthSeconds
	ensureCoins()

	for _, player in Players:GetPlayers() do
		setPlayerScore(player, 0)
		teleportToArena(player)
	end

	while roundActive and os.clock() < roundEndsAt do
		local winner, score = getWinner()
		local timeLeft = math.max(0, math.ceil(roundEndsAt - os.clock()))
		broadcastStatus("Collect coins! First to " .. Config.TargetScore .. " wins.", timeLeft)
		if winner and score >= Config.TargetScore then
			roundActive = false
			broadcastStatus(winner.Name .. " wins with " .. score .. " coins!", 0)
			break
		end
		task.wait(1)
	end

	if roundActive then
		local winner, score = getWinner()
		roundActive = false
		if winner then
			broadcastStatus(winner.Name .. " wins with " .. score .. " coins!", 0)
		else
			broadcastStatus("Round ended with no winner.", 0)
		end
	end
end

ensureArena()

Players.PlayerAdded:Connect(function(player)
	setupLeaderstats(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.2)
		if roundActive then
			teleportToArena(player)
		end
	end)
end)

while true do
	for secondsLeft = Config.IntermissionSeconds, 1, -1 do
		broadcastStatus("Next round starts soon!", secondsLeft)
		task.wait(1)
	end
	startRound()
	task.wait(6)
end
