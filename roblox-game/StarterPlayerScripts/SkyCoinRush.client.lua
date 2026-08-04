-- LocalScript: StarterPlayerScripts/SkyCoinRush.client.lua
-- Builds the player's UI, displays round status, and adds client-only coin effects.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("SkyCoinRushRemotes")
local statusEvent = remotes:WaitForChild("StatusChanged")
local coinEvent = remotes:WaitForChild("CoinCollected")

local gui = Instance.new("ScreenGui")
gui.Name = "SkyCoinRushGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "StatusPanel"
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.04)
panel.Size = UDim2.fromOffset(520, 108)
panel.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
panel.BackgroundTransparency = 0.1
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 214, 64)
stroke.Thickness = 2
stroke.Transparency = 0.25
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(18, 10)
title.Size = UDim2.new(1, -36, 0, 34)
title.Font = Enum.Font.GothamBold
title.Text = "Sky Coin Rush"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Parent = panel

local status = Instance.new("TextLabel")
status.Name = "Status"
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(18, 50)
status.Size = UDim2.new(1, -36, 0, 24)
status.Font = Enum.Font.GothamMedium
status.Text = "Waiting for server..."
status.TextColor3 = Color3.fromRGB(205, 213, 255)
status.TextScaled = true
status.Parent = panel

local score = Instance.new("TextLabel")
score.Name = "Score"
score.BackgroundTransparency = 1
score.Position = UDim2.fromOffset(18, 76)
score.Size = UDim2.new(1, -36, 0, 22)
score.Font = Enum.Font.GothamSemibold
score.Text = "Coins: 0"
score.TextColor3 = Color3.fromRGB(255, 214, 64)
score.TextScaled = true
score.Parent = panel

local function pulsePanel()
	local grow = TweenService:Create(panel, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(540, 116) })
	local shrink = TweenService:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(520, 108) })
	grow:Play()
	grow.Completed:Once(function()
		shrink:Play()
	end)
end

statusEvent.OnClientEvent:Connect(function(payload)
	local secondsLeft = payload.secondsLeft or 0
	status.Text = string.format("%s  •  %ss left", payload.message or "Playing", secondsLeft)
	if payload.targetScore then
		title.Text = "Sky Coin Rush — Target: " .. payload.targetScore
	end
end)

coinEvent.OnClientEvent:Connect(function(newScore)
	score.Text = "Coins: " .. tostring(newScore)
	pulsePanel()
end)

local function bindLeaderstats()
	local leaderstats = player:WaitForChild("leaderstats")
	local coins = leaderstats:WaitForChild("Coins")
	score.Text = "Coins: " .. coins.Value
	coins:GetPropertyChangedSignal("Value"):Connect(function()
		score.Text = "Coins: " .. coins.Value
	end)
end

task.spawn(bindLeaderstats)
