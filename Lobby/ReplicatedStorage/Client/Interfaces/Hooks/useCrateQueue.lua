local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.Packages.Promise)
local React = require(ReplicatedStorage.Shared.UI.React)

local Crate = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Inventory.Components.Crate)

local MedalLobbyMomentsController = require(ReplicatedStorage.Client.Controllers.Lobby.MedalLobbyMomentsController)
local UnboxingController = require(ReplicatedStorage.Client.Controllers.Shared.UnboxingController)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local v = {}
local v2 = false

local function processQueue()
	local currentView = ViewController:getCurrentView()
	ViewController:setView("Crate")
	local count = 0

	repeat
		count += 1

		local v3 = v[count]

		if not v3 then
			break
		end

		local kind = v3.type
		local data = v3.data

		if kind == "skins" then
			Crate:Start(data):await()
		elseif kind == "consumables" then
			local name = data.Name
			local items = data.Items

			for k, item in items do
				local fadeIn = k == 1
				local fadeOut = k == #items
				local v4 = item
				Promise.new(function(callback, _)
					local model = fadeIn and ReplicatedStorage.Assets.Crates[name].Model

					local metadataForReward, v5 = UnboxingController.GetMetadataForReward("Consumable", v4.name)

					local finished = v5.finished

					v5.crateScale = 0.25
					v5.cratePosition = CFrame.new(0, 0, -2.2)
					v5.claimText = fadeOut and "Claim" or "Next"
					v5.fadeIn = fadeIn
					v5.fadeOut = fadeOut

					function v5.finished()
						if finished then
							finished()
						end

						callback()
					end

					UnboxingController.Unbox(model, metadataForReward, v5)
				end):await()
			end
		end
	until not v[count]

	ViewController:setView(currentView)

	table.clear(v)
	v2 = false
end

local function queueCrate(p: string, p2)
	MedalLobbyMomentsController.TrackCrateResults(p, p2)

	table.insert(v, { type = p, data = p2 })

	if not v2 then
		v2 = true
		processQueue()
	end
end

local function useCrateQueue()
	return React.useCallback(function(p: string, p2)
		queueCrate(p, p2)
	end, {})
end

return useCrateQueue