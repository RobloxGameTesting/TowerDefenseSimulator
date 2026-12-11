local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
game:GetService("TweenService")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)

local v = Maid.new()

local function refreshMap(loadedMapRaw)
	v:Sweep()

	local map = workspace:GetAttribute("Map")
	local child = script:FindFirstChild(map)

	if child then
		local module = require(child)
		module(loadedMapRaw, v)
	else
		local asset = Asset("NewMaps", map)

		if asset and asset.Animator then
			asset.Animator(loadedMapRaw, v)
		end
	end
end

local loadedMapRaw = MapManager.GetLoadedMapRaw()

if loadedMapRaw then
	refreshMap(loadedMapRaw)
end

MapManager.MapChanged:Connect(refreshMap)
return {}