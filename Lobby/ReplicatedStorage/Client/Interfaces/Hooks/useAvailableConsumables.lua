local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local useCache = require(Hooks.useCache)
local useConsumables = require(Hooks.useConsumables)

local useMemo = React.useMemo

local function useAvailableConsumables(flag: boolean?, flag2: boolean?)
	local v = flag == true
	local v2 = useConsumables()

	local v3 = useCache("Inventory.Consumables", {}, flag2)

	return (useMemo(function()
		return Sift.Dictionary.map(v2, function(p, p2)
			local owned = v3[p2] or 0

			if
				owned < 1 and p.Rarity == Enum2.ConsumableRarity.Exclusive
				or (v and p.PVP ~= true or not v and p.PVP)
			then
				return nil
			end

			return Sift.Dictionary.join(p, { owned = owned })
		end)
	end, { v3, v2, v }))
end

return useAvailableConsumables