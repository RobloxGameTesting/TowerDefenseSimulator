local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local CrateData = require(ReplicatedStorage.Shared.Modules.CrateData)
local RestrictedCrateView = require(script.Parent.Parent.Components.RestrictedCrateView)

local createElement = React.createElement

local function createCrateItems(p)
	local crateItems = {}

	if p.Consumables then
		for _, name in p.Consumables.Items or {} do
			local asset = Asset("Consumables", name)
			local rarity = asset and asset.Rarity
			local v = rarity and p.Consumables.Rarities[rarity]

			if asset and v and v > 0 then
				table.insert(crateItems, { type = "consumable", name = name, rarity = rarity })
			end
		end
	else
		for k, v in p.Contents or {} do
			for _, tower in v do
				local asset = Asset("Troops", tower)
				local v2 = asset and asset.Properties.SkinData[k]

				if v2 then
					table.insert(crateItems, {
						type = "skin",
						name = k,
						tower = tower,
						skin = k,
						rarity = v2.Rarity
					})
				end
			end
		end
	end

	table.sort(crateItems, function(a, b): boolean
		if a.name == b.name then
			return (a.tower or "") < (b.tower or "")
		end

		return a.name < b.name
	end)

	return crateItems
end

local function createPreviewItems(p, crateItems)
	local v = p.Consumables ~= nil
	local v2

	if v then
		v2 = p.Consumables.Amount
	else
		v2 = #crateItems
	end

	local previewItems = {}

	for i = 1, v2 do
		local v3

		if v then
			v3 = crateItems[(i - 1) % #crateItems + 1]
		else
			v3 = crateItems[i]
		end

		previewItems[i] = v3
	end

	return previewItems
end

local v = {}
local v2 = {}

for k, v3 in CrateData do
	local crateItems = createCrateItems(v3)

	if #crateItems == 0 then
		continue
	end

	table.insert(v, k)
	v2[k] = {
		name = k,
		items = createPreviewItems(v3, crateItems)
	}
end

table.sort(v)

local function RestrictedCrateViewStory(p)
	return createElement(RestrictedCrateView, { crate = v2[p.controls.Crate] })
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { Crate = UILabs.Choose(v) },
	story = RestrictedCrateViewStory
}