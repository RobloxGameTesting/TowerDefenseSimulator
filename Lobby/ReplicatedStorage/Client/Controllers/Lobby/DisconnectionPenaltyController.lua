local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local DisconnectionPenaltyController = { Restricted = "NOT_RESTRICTED" }

local v = {
	DisconnectionStart = 0,
	GamesQuit = 0,
	GamesPlayed = 0,
	PenalizedDuration = 0,
	PenalizedStart = 0
}

local v2 = {
	"DisconnectionStart",
	"PenalizedStart",
	"PenalizedDuration",
	"GamesQuit",
	"GamesPlayed"
}

local function _checkRestrictions(data): string -- 1 equivalent call inferred from this helper
	if not data then
		return "NOT_RESTRICTED"
	end

	if data.DisconnectionStart > 0 then
		return "MATCH_ACTIVE"
	end

	local penalizedDuration = data.PenalizedDuration
	local penalizedStart = data.PenalizedStart

	if penalizedDuration <= 0 or penalizedStart <= 0 then
		return "NOT_RESTRICTED"
	end

	if os.time() < penalizedStart + penalizedDuration then
		return "PENALIZED"
	end

	return "NOT_RESTRICTED"
end

local function _updateDisconnectionPenalty(data) -- 1 equivalent call inferred from this helper
	local _disconnectionStart = data.DisconnectionStart
	local _gamesQuit = data.GamesQuit
	local _gamesPlayed = data.GamesPlayed
	local _penalizedDuration = data.PenalizedDuration
	local restricted = _checkRestrictions(data) -- inferred equivalent call
	DisconnectionPenaltyController.Restricted = restricted

	if ViewController:getCurrentView() ~= "RejoinMatchPopup" or restricted ~= "PENALIZED" then
		return
	end

	ViewController:setView("RestrictedPopup")
end

local function recomputePenaltyState() -- 1 equivalent call inferred from this helper
	if v.DisconnectionStart and v.PenalizedDuration then
		_updateDisconnectionPenalty(v) -- inferred equivalent call
	end
end

function DisconnectionPenaltyController.IsRestrictedFromMatchmaking()
	return DisconnectionPenaltyController.Restricted
end

function DisconnectionPenaltyController.init()
	if workspace.Type.Value ~= "Lobby" then
		return
	end

	Cache("DisconnectionPenalty.DisconnectionStart"):Get():andThen(function(p)
		if p > 0 then
			ViewController:queueView("RejoinMatchPopup")
		end
	end)

	for _, v3 in v2 do
		local cache = Cache("DisconnectionPenalty." .. v3)
		local function onUpdated(p)
			v[v3] = p
			recomputePenaltyState() -- inferred equivalent call
		end
		cache:Get():andThen(onUpdated)
		cache.Updated:Connect(onUpdated)
	end
end

task.spawn(DisconnectionPenaltyController.init)
return DisconnectionPenaltyController