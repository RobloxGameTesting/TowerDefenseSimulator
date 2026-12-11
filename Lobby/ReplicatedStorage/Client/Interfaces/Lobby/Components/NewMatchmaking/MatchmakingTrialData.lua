local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
require(script.Parent.MatchmakingModel)
local Rotator = require(ReplicatedStorage.Shared.Modules.Rotator)
local Trials = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Trials)

local content = Content("Trials")
local names = {}

for _, child in content:GetChildren() do
	if Trials(child.Name).trial then
		table.insert(names, child.Name)
	end
end

local rotator = Rotator.makeRotator(names, 915190147, 10800)

local MatchmakingTrialData = {
	formatSecondsLeft = function(p: number)
		local v = math.max(0, (math.floor(p)))
		local v2 = math.floor(v / 3600)
		local v3 = math.floor(v % 3600 / 60)
		local v4 = v % 60

		return string.format("%02d:%02d:%02d", v2, v3, v4)
	end,
	getRotationEndsAt = function(p: number)
		return (math.floor(p / 10800) + 1) * 10800
	end,
	getCurrentRotation = function(p: number)
		local trialName, _, expiresAt = rotator(p)
		return { expiresAt = expiresAt, trialName = trialName }
	end,
	resolve = function(data)
		if not content:FindFirstChild(data.trialName) then
			return nil
		end

		local trials = Trials(data.trialName)
		local mapName = data.mapName or trials.trialMap

		if not mapName then
			return nil
		end

		local newMaps = NewMaps(mapName, Enum2.Gamemode.Survival)

		if newMaps and newMaps.ImageID then
			return {
				artworkDescriptor = {
					type = "Modifier",
					gridTexture = 80830170555292,
					icon = trials.icon
				},
				id = "trial",
				image = newMaps.ImageID,
				locked = data.locked or false,
				lockReason = data.lockReason,
				mapName = mapName,
				maxPlayers = 4,
				queueName = "Trials",
				queue = {
					mode = "Trials",
					requirements = { maxPartySize = 4, minLevel = 40 }
				},
				subtitle = trials.description or newMaps.DisplayName or mapName,
				timerEndsAt = data.expiresAt,
				title = trials.title or data.trialName,
				trialName = data.trialName
			}
		end

		return nil
	end,
	getTrialNames = function()
		local names2 = {}

		for _, child in content:GetChildren() do
			if Trials(child.Name).trial then
				table.insert(names2, child.Name)
			end
		end

		table.sort(names2)
		return names2
	end
}

function MatchmakingTrialData.getTrialMapNames()
	local trialMaps = {}

	for _, v in MatchmakingTrialData.getTrialNames() do
		local trials = Trials(v)

		if not trials.trialMap or table.find(trialMaps, trials.trialMap) then
			continue
		end

		table.insert(trialMaps, trials.trialMap)
	end

	table.sort(trialMaps)
	return trialMaps
end

return MatchmakingTrialData