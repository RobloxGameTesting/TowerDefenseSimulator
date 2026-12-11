local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MatchmakingStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStore)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local function useMatchmaking()
	local v = ReactCharm.useSignalState(MatchmakingStore.getIsInParty)
	local MatchmakingController

	if RunService:IsRunning() then
		MatchmakingController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.MatchmakingController)

		MatchmakingController:init()
	else
		MatchmakingController = nil
	end

	return v, function()
		if MatchmakingController then
			return MatchmakingController:createParty(false)
		end
	end, function(p)
		if MatchmakingController then
			return MatchmakingController:createInvite(p)
		end
	end
end

return useMatchmaking