local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local TutorialMatch = require(ReplicatedStorage.Shared.Modules.TutorialMatch)

local CommunicationAvailability = {}
local v = FFlagController.get("communication.enabled", false)

local function isGame() -- 1 equivalent call inferred from this helper
	local kind = workspace:FindFirstChild("Type")
	return kind ~= nil and kind:IsA("StringValue") and kind.Value == "Game"
end

function CommunicationAvailability.canUseFromState(p: string?, p2: number?, p3, p4: number?, flag: boolean?, flag2: boolean?, flag3: boolean?): boolean
	if flag2 == nil then
		flag2 = CommunicationAvailability.isEnabled()
	end

	if not (flag2 == true and isGame() and flag ~= true) then -- inferred equivalent call
		return false
	end

	if p == "Sandbox" or flag3 == true or TutorialMatch(nil, nil, p) then
		return false
	end

	local v2

	if p3 and p4 ~= nil then
		v2 = p3[p4]
	end

	if p == "PVP" then
		return (v2 or 0) > 1
	end

	if v2 and v2 > 0 then
		return v2 > 1
	end

	return (p2 or #Players:GetPlayers()) > 1
end

function CommunicationAvailability.isEnabled(): boolean
	return v() == true
end

function CommunicationAvailability.canUse()
	local localPlayer = Players.LocalPlayer
	local v2 = localPlayer and PlayerReplicator.GetEntityFromPlayer(localPlayer)

	return CommunicationAvailability.canUseFromState(
		GameState.GameMode,
		GameState.PlayerCount,
		GameState.PlayerCountPerTeam,
		v2 and v2.Team,
		GameState.Intermission,
		nil,
		TutorialMatch(GameState.Tutorial, GameState.StoryChapter, GameState.GameMode)
	)
end

return CommunicationAvailability