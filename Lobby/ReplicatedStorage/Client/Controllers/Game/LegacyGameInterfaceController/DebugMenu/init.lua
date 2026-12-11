local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Players = game:GetService("Players")

require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)
local DebugMenu = {}

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local StatisticsBarChartUI = require(script.StatisticsBarChartUI)
local StatisticsUI = require(script.StatisticsUI)
local Thread = require(ReplicatedStorage.Shared.Modules.Thread)

local v = {
	HB = {
		IncludeBarChart = true,
		BarChartEntryName = "Server heartbeat",
		Update = function(object, p)
			object:UpdateMS("Server heartbeat: ", p, 40)
		end
	},
	Step = {
		IncludeBarChart = true,
		BarChartEntryName = "Server physics step",
		Update = function(object, p)
			object:UpdateMS("Server physics step: ", p, 40, true)
		end
	},
	Tower = {
		IncludeBarChart = true,
		BarChartEntryName = "Average tower update time",
		Update = function(object, p)
			object:UpdateMS("Average tower update time: ", p, 40, true)
		end
	},
	Enemy = {
		IncludeBarChart = true,
		BarChartEntryName = "Average enemy update time",
		Update = function(object, p)
			object:UpdateMS("Average enemy update time: ", p, 40)
		end
	}
}

local LocalPlayer = Players.LocalPlayer
DebugMenu.Maid = Maid.new()

local debugGui = Instance.new("ScreenGui")
debugGui.Name = "DebugGui"
debugGui.Enabled = false
debugGui.ResetOnSpawn = false

StatisticsUI.RootUI.Parent = debugGui

local v2 = {}
local v3 = {}

for k, v4 in pairs(v) do
	local v5 = StatisticsUI.new()

	v2[k] = v5

	if not v4.IncludeBarChart then
		continue
	end

	local v6 = StatisticsBarChartUI.new(v4.BarChartEntryName or "", 40, "ms")

	v6.UI.Name = "ZZZZZZ"
	v6.UI.Parent = StatisticsUI.RootUI

	v5.UI.MouseButton1Click:Connect(function()
		for k2, v7 in pairs(v3) do
			v7.UI.Visible = k == k2 and not v7.UI.Visible or false
		end
	end)

	v3[k] = v6
end

local v4 = os.clock()

local function pollStatisticsStep()
	local now = os.clock()

	if now - v4 >= 0.5 then
		v4 = now

		local v5 = Network.Channel("PerfStatistics"):InvokeServer("Get")

		if not v5 then
			return
		end

		for k, v6 in pairs(v5) do
			local v7 = v2[k]

			if not v7 then
				continue
			end

			v[k].Update(v7, v6)

			if v3[k] then
				v3[k]:Add(v6)
			end
		end
	end
end

function DebugMenu.SetEnabled(enabled)
	debugGui.Enabled = enabled

	if not enabled then
		DebugMenu.Maid:Sweep()

		return
	end

	Thread.Add("StatisticsPollStep", pollStatisticsStep)
	DebugMenu.Maid:Mark(function()
		Thread.Remove("StatisticsPollStep")
	end)
end

task.defer(function()
	DebugMenu.SetEnabled(false)
	debugGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end)

LocalPlayer:GetAttributeChangedSignal("StatsOpen"):Connect(function()
	DebugMenu.SetEnabled(LocalPlayer:GetAttribute("StatsOpen"))
end)

return DebugMenu