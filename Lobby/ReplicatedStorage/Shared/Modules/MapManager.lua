local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

local isServer = RunService:IsServer()

local Enum2 = require(script.Parent.Enum)
local GameState = require(script.Parent.GameState)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local loadedMapRaw = nil

local MapManager = {}
MapManager.MapChanged = Signal.new()

local function getContextualMap(instance)
	if isServer then
		return instance
	end

	local v, v2 = GameState.GetAsync("GameMode"):await()

	if not v then
		warn("could not get GameMode (This should never error)")
		return instance
	end

	if v2 ~= "PVP" then
		return instance
	end

	local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

	local team = PlayerReplicator.GetLocalPlayer():expect().Team

	return (instance:WaitForChild(Enum2.Team.ToString(team)))
end

workspace.ChildAdded:Connect(function(child)
	if child.Name == "Map" and child ~= loadedMapRaw then
		loadedMapRaw = getContextualMap(child)
		MapManager.MapChanged:Fire(loadedMapRaw)
	end
end)

task.spawn(function()
	if workspace:FindFirstChild("Map") then
		loadedMapRaw = getContextualMap(workspace:FindFirstChild("Map"))
		MapManager.MapChanged:Fire(loadedMapRaw)
	end
end)

function MapManager.GetLoadedMap()
	return Promise.new(function(callback)
		while not loadedMapRaw do
			task.wait()
		end

		callback(loadedMapRaw)
	end)
end

function MapManager.GetLoadedMapRaw()
	return loadedMapRaw
end

return MapManager