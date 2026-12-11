local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local TowerAvailability = require(ReplicatedStorage.Shared.Modules.TowerAvailability)

local useCache = require(Hooks.useCache)
local useFFlag = require(Hooks.useFFlag)
local useTowers = require(Hooks.useTowers)

local useMemo = React.useMemo

local function useTowersAvailable(flag: boolean?, p, enabled: boolean?)
	local v = useCache("Inventory.Troops", p, enabled)

	local v2 = useTowers()

	local v3 = enabled ~= nil and { enabled = enabled } or nil
	local v4 = useFFlag("towers.hidden", {}, v3)
	local v5 = v4 and typeof(v4) ~= "table" and { v4 } or v4

	local v6 = useFFlag(TowerAvailability.FLAG_KEY, {}, v3)

	return useMemo(function()
		return Sift.Dictionary.filter(v2, function(p2, p3)
			if
				not TowerAvailability.isWhitelisted(p3, v6)
				or flag == true and p2.Properties.Category == Enum2.TowerCategory.Exclusive
			then
				return false
			end

			if v[p3] then
				return true
			end

			if table.find(v5, p3) then
				return false
			end

			return TowerAvailability.isVisibleInInventory(p3, p2.Properties.Category, v6)
		end)
	end, { v2, v, v5, v6, flag })
end

return useTowersAvailable