local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DebugLineGraph = require(script.DebugLineGraph)
local DebugNumberStat = require(script.DebugNumberStat)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = Signal.new()
local channel = Network.Channel("DebugMenu")

local LocalPlayer = Players.LocalPlayer

local debugGui = Instance.new("ScreenGui")
debugGui.Name = "DebugGui"
debugGui.Enabled = false
debugGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.BackgroundTransparency = 0.5
frame.BackgroundColor3 = Color3.new(0, 0, 0)
frame.AnchorPoint = Vector2.new(1, 0)
frame.AutomaticSize = Enum.AutomaticSize.XY
frame.Position = UDim2.new(1, -15, 0, 15)

local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingBottom = UDim.new(0, 5)
uiPadding.PaddingLeft = UDim.new(0, 5)
uiPadding.PaddingRight = UDim.new(0, 5)
uiPadding.PaddingTop = UDim.new(0, 5)
uiPadding.Parent = frame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.FillDirection = Enum.FillDirection.Vertical
uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
uiListLayout.Parent = frame

frame.Parent = debugGui
local v2 = true
local GamemodeDebugMenu = {}

for _, v3 in pairs({
	EnemyHP = function(p)
		local v3 = DebugNumberStat.new(p, "Enemy HP", 0)
		v:Connect(function(p2)
			v3:Update("Enemy HP", p2.EnemyHpTotal)
		end)
	end,
	EnemyCashReward = function(p)
		local v3 = DebugNumberStat.new(p, "Enemy cash", 0)
		v:Connect(function(p2)
			v3:Update("Enemy cash", p2.EnemyCashRewardTotal)
		end)
	end,
	SPACER1 = function(parent)
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(0, 50, 0, 20)
		frame.Parent = parent
	end,
	WaveRewards = function(p)
		local v3 = DebugLineGraph.new(p, "Wave rewards")
		v:Connect(function(p2)
			v3:Draw(p2.WaveRewards)
		end)
	end,
	EnemyRewards = function(p)
		local v3 = DebugLineGraph.new(p, "Enemy cash")
		v:Connect(function(p2)
			v3:Draw(p2.WaveEnemyCashRewards)
		end)
	end,
	EnemyHealths = function(p)
		local v3 = DebugLineGraph.new(p, "Enemy health")
		v:Connect(function(p2)
			v3:Draw(p2.WaveEnemyHealths)
		end)
	end,
	CombinedRewards = function(p)
		local v3 = DebugLineGraph.new(p, "Combined rewards")
		v:Connect(function(p2)
			v3:Draw(p2.CombinedWaveRewards)
		end)
	end
}) do
	v3(frame)
end

local function setData(_)
	v2 = true
end

function GamemodeDebugMenu.SetEnabled(enabled)
	debugGui.Enabled = enabled

	if not v2 then
		v2 = true
		task.spawn(function()
			channel:InvokeServer("GetDebugData")
			v2 = true
		end)
	end
end

task.defer(function()
	debugGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end)

LocalPlayer:GetAttributeChangedSignal("StatsOpen"):Connect(function()
	GamemodeDebugMenu.SetEnabled(LocalPlayer:GetAttribute("StatsOpen"))
end)

return GamemodeDebugMenu