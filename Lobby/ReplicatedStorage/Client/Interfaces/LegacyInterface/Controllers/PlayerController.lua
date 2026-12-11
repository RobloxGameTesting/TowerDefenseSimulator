local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local LocalPlayer = Players.LocalPlayer

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local PlayerStatsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerStatsStore)

local LazyLoader2 = require(Shared.UI.LazyLoader)
LazyLoader = LazyLoader2
local Cache2 = require(Shared.UI.Cache)
Cache = Cache2

local v = {}
v.__index = v

function v.init(_, callback)
	local v2 = {
		"Coins",
		"Experience",
		"Gems",
		"Level",
		"Loses",
		"Wins",
		"Triumphs",
		"Tag",
		"SpinTickets",
		"TimescaleTickets",
		"ReviveTickets"
	}

	Cache("Flags.Tutorial"):Get():andThen(function(p)
		local v3 = tonumber(p or Enum2.TutorialStage.Start)
		PlayerStatsStore.setTutorial(v3)

		task.spawn(function()
			local tutorial = LocalPlayer:WaitForChild("Tutorial")

			if not tutorial then
				return
			end

			tutorial.Changed:Connect(function()
				PlayerStatsStore.setTutorial(tutorial.Value)
			end)
		end)
	end)

	Cache("Values"):Get():andThen(function(items)
		if not items then
			return
		end

		for childName, item in pairs(items) do
			local v3 = Cache(string.format("Values.%s", childName))
			local function onUpdated(p) -- 2 equivalent calls inferred from this helper
				PlayerStatsStore.setValue(childName, p)
			end

			v3.Updated:Connect(onUpdated)
			onUpdated(item) -- inferred equivalent call

			if table.find(v2, childName) then
				task.spawn(function()
					local child = LocalPlayer:WaitForChild(childName)

					if not child then
						return
					end

					child.Changed:Connect(function()
						onUpdated(child.Value) -- inferred equivalent call
					end)
				end)
			end
		end
	end)

	callback()
end

function v.getLevel(_)
	return PlayerStatsStore.getLevel()
end

function v.getWins(_)
	return PlayerStatsStore.getState().wins
end

function v.getLoses(_)
	return PlayerStatsStore.getState().loses
end

function v.getTriumphs(_)
	return PlayerStatsStore.getState().triumphs
end

function v.getExperience(_)
	return PlayerStatsStore.getExperience()
end

function v.getCoins(_)
	return PlayerStatsStore.getCoins()
end

function v.getGems(_)
	return PlayerStatsStore.getGems()
end

function v.getTimescaleTickets(_)
	return PlayerStatsStore.getTimescaleTickets()
end

function v.getReviveTickets(_)
	return PlayerStatsStore.getReviveTickets()
end

function v.getSpinTickets(_)
	return PlayerStatsStore.getSpinTickets()
end

function v:isLevel(p): boolean
	return p <= self:getLevel()
end

function v:levelsUntil(p)
	if self:isLevel(p) then
		return 0
	end

	return p - self:getLevel()
end

function v.canAfford(_, p, value): boolean
	return p <= (PlayerStatsStore.getState()[(value or "Coins"):lower()] or 0)
end

return LazyLoader(v)