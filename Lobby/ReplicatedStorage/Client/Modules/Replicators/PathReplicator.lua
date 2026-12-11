local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("UserInputService")

local NPCReplicator = require(script.Parent.NPCReplicator)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Modules.SharedGameFunctions)
require(ReplicatedStorage.Client.Modules.TagReplicator)

local HermiteCardinalSpline = require(ReplicatedStorage.Shared.Modules.HermiteCardinalSpline)
require(ReplicatedStorage.Shared.Modules.LinearPath)
local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)

local channel = Network.Channel("StatePaths")

local function update(items)
	local paths = GameState.Paths or {}
	GameState.Paths = {}

	for k, item in items do
		GameState.Paths[k] = {}

		for k2, v in item do
			local linearPath = HermiteCardinalSpline:ToLinearPath(v, 0.5, 0.2)
			GameState.Paths[k][tonumber(k2) or k2] = linearPath
		end
	end

	for k, path in paths do
		local path2 = GameState.Paths[k]

		if not path2 then
			continue
		end

		for k2, v in path do
			local v2 = path2[k2]

			if v2 and v2 ~= v then
				NPCReplicator.RefreshAllNPCsByPath(v, nil, true)
			end
		end
	end
end

local function refresh()
	local v = channel:InvokeServer("RequestPaths")

	local v2 = {}

	for k, v3 in v do
		v2[tonumber(k) or k] = v3
	end

	update(v)
end

local function refreshAsync()
	task.spawn(function()
		local success, result = pcall(refresh)

		if not success then
			warn(`Failed to refresh paths: {result}`)
		end
	end)
end

MapManager.MapChanged:Connect(refreshAsync)
channel:On("UpdatePaths", update)
channel:On("UpdatePath", function(p: number, p2: string, p3, p4: number)
	if not GameState.Paths[p] then
		GameState.Paths[p] = {}
	end

	local v = GameState.Paths[p][tonumber(p2) or p2]
	local linearPath = HermiteCardinalSpline:ToLinearPath(p3, 0.5, 0.2)
	GameState.Paths[p][tonumber(p2) or p2] = linearPath
	NPCReplicator.RefreshAllNPCsByPath(v, p4)
end)

if MapManager.GetLoadedMapRaw() then
	task.spawn(function()
		local success, result = pcall(refresh)

		if not success then
			warn(`Failed to refresh paths: {result}`)
		end
	end)
end

return {}