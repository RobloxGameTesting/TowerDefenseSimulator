local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Handlers = Modules.Asset.Handlers

local TowerDisplayName = require(Modules.TowerDisplayName)
local Troops = require(Handlers.Troops)
local ShopNameUtils = {}

function ShopNameUtils.getTowerDisplayName(p)
	if p then
		return TowerDisplayName.fromAsset(p, nil)
	end

	return ""
end

function ShopNameUtils.getTowerSkinDisplayName(p, p2)
	if not p2 then
		return ""
	end

	local v = p and Troops(p)
	local properties = v and v.Properties
	local v2 = properties and properties.SkinData and properties.SkinData[p2]

	return v2 and v2.DisplayName or p2
end

return ShopNameUtils