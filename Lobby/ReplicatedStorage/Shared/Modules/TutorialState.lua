local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService2 = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local eventSignals = {}
local v = {}
local v2 = nil

local function getEventSignal(p: string) -- 2 equivalent calls inferred from this helper
	local eventSignal = eventSignals[p]

	if not eventSignal then
		eventSignal = Signal.new()
		eventSignals[p] = eventSignal
	end

	return eventSignal
end

local v3 = {
	ScoutPlaced = false,
	Events = table.freeze({
		ScoutSelectionPromptShown = "ScoutSelectionPromptShown",
		ScoutSelected = "ScoutSelected",
		ScoutPlacementPromptShown = "ScoutPlacementPromptShown",
		ScoutPlaced = "ScoutPlaced",
		SniperSelectionPromptShown = "SniperSelectionPromptShown",
		SniperSelected = "SniperSelected",
		SniperPlacementPromptShown = "SniperPlacementPromptShown",
		SniperPlaced = "SniperPlaced",
		DemomanSelectionPromptShown = "DemomanSelectionPromptShown",
		DemomanSelected = "DemomanSelected",
		DemomanPlacementPromptShown = "DemomanPlacementPromptShown",
		DemomanPlaced = "DemomanPlaced",
		ScoutUpgradePromptShown = "ScoutUpgradePromptShown",
		ScoutUpgraded = "ScoutUpgraded",
		SniperUpgradePromptShown = "SniperUpgradePromptShown",
		SniperUpgraded = "SniperUpgraded"
	})
}

function v3.Emit(p: string, ...)
	local v4 = table.pack(...)
	v[p] = v4
	getEventSignal(p):Fire(table.unpack(v4, 1, v4.n)) -- inferred equivalent call
end

function v3.HasReached(p: string): boolean
	return v[p] ~= nil
end

function v3.WaitFor(p: string)
	local v4 = v[p]

	if v4 then
		return table.unpack(v4, 1, v4.n)
	end

	return getEventSignal(p):Wait() -- inferred equivalent call
end

function v3.ExpectPrompt(p: string)
	v2 = p
end

function v3.AcknowledgePrompt(p: string): boolean
	if p ~= v2 then
		return false
	end

	v2 = nil
	v3.Emit(p)
	return true
end

function v3.ResetEvents()
	for _, v4 in eventSignals do
		v4:Destroy()
	end

	table.clear(eventSignals)
	table.clear(v)
	v2 = nil
end

if RunService2:IsServer() then
	local ServerTagReplicator = require(ServerStorage.Server.Modules.ServerTagReplicator)

	v3.Replicator = ServerTagReplicator.new("TutorialState", {
		ScoutPlaced = false,
		ScoutTargetMode = false
	})

	v3.Replicator:Hook(v3)

	return v3
else
	local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
	local Promise

	if isServer then
		Promise = require(ServerStorage.Server.Modules.Session.DataStore2.Promise)
	else
		Promise = require(ReplicatedStorage.Shared.Modules.Promise)
	end

	local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
	local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

	local v4 = { Updated = Signal.new() }

	function v4.GetState()
		return Promise.new(function(callback)
			while not v4.State do
				task.wait()
			end

			callback(v4.State)
		end)
	end

	TagReplicator.hook("GameState", function(_, object)
		object:Hook(object)
		object:Hook(v4)

		v4.State = object
		v4.Replicator = object

		object:GetStateChangedSignal("Wave"):Connect(function(p)
			LegacyMiddleware:RunFunction(Enum2.HookType.OnNextWave, nil, function()
				return p
			end)
		end)

		v4.Updated:Fire(object)
	end)

	return v4
end