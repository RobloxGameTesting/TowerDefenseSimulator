local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local useProductInfoMap = require(ReplicatedStorage.Client.Interfaces.Hooks.useProductInfoMap)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local Towers = Icons.Towers

local useCache = require(Hooks.useCache)
local useCrates = require(Hooks.useCrates)
local useFFlag = require(Hooks.useFFlag)
local useTowerData = require(Hooks.useTowerData)

local useMemo = React.useMemo

local function existsInInventory(items, p: string): boolean
	for _, item in pairs(items) do
		if item.Name == p then
			return true
		end
	end

	return false
end

local function existsInCrate(items, p: string, p2: string)
	for k, item in items do
		if item.Price and item.Contents and item.Contents[p2] and table.find(item.Contents[p2], p) then
			return true, k
		end
	end

	return false
end

local function useAvailableSkins(p: string?, enabled: boolean?)
	local v = useCrates(enabled)
	local v2 = useTowerData(p)

	local v3 = useFFlag("skins.hidden", {}, enabled ~= nil and { enabled = enabled } or nil)
	local v4 = useCache("Inventory.Troops", {}, enabled)
	local cache, updateCache = useCache("Inventory.Skins", {}, enabled)

	local v5, v6, v7 = useProductInfoMap()

	local v8 = useMemo(function()
		return p and v4[p]
	end, { v4, p })

	return useMemo(function()
		if not v2 then
			return nil
		end

		local v9 = Towers[p] or {}
		local skin = v8 and v8.Skin

		local mapped = Sift.Dictionary.map(v2.Properties.SkinData, function(data, name)
			local equipped = skin == name
			local owned = cache[p]

			if owned then
				local v10 = cache[p]
				local flag = true

				for _, v11 in pairs(v10) do
					if v11.Name == name then
						owned = true
						flag = false
						break
					end
				end

				if flag then
					owned = false
				end
			end

			local crate = nil
			local price = data.Price

			if price and price.Id then
				price = table.clone(price)

				local v10, v11 = v6(price.Id, Enum.InfoType.Product)

				if not v11 then
					v7(price.Id, Enum.InfoType.Product)
				end

				if v11 then
					price.Value = v11.PriceInRobux
				elseif v10 then
					price.Value = -1
				end
			end

			if not (owned or price) then
				if table.find(v3, name) then
					return nil
				end

				local v10
				v10, crate = existsInCrate(v, p, name)

				if not v10 then
					return nil
				end
			end

			return {
				Name = name,
				DisplayName = data.DisplayName,
				Icon = v9[name] or data.Icon,
				Rarity = data.Rarity,
				Owned = owned,
				Equipped = equipped,
				Crate = crate,
				Price = price
			}
		end)

		mapped.Default = {
			Name = "Default",
			Icon = v9.Default or v2.Properties.Icon,
			Rarity = Enum2.SkinRarity.Common,
			Owned = cache[p] ~= nil,
			Equipped = skin == "Default"
		}

		return mapped
	end, { v5, cache, v8, v2, v3, v }), { cache = cache, updateCache = updateCache }
end

return useAvailableSkins