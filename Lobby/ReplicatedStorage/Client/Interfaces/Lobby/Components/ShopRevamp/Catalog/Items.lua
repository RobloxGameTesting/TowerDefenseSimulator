local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ShopMarketplace = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopMarketplace)
local ShopSortUtils = require(ReplicatedStorage.Shared.Modules.ShopSortUtils)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)

local Constants = require(script.Parent.Constants)
local FeaturedMerch = require(script.Parent.FeaturedMerch)
local LayoutUtils = require(script.Parent.LayoutUtils)
require(script.Parent.Types)

local function getSkinTowerDisplayName(data, fromAsset) -- 1 equivalent call inferred from this helper
	if data and data.type == "skin" and type(data.tower) == "string" then
		return fromAsset(data.tower, nil)
	end

	return nil
end

local Items = {}

function Items.itemOwned(data, data2): boolean
	if not (data and data2) then
		return false
	end

	if data2.type == "tower" then
		local tower = data2.tower or data2.name
		return tower ~= nil and (data.towers or {})[tower] ~= nil
	end

	if data2.type == "skin" then
		return table.find((data.skins or {})[data2.tower] or {}, data2.skin) ~= nil
	end

	if data2.type == "modifier" then
		return table.find(data.modifiers or {}, data2.name) ~= nil
	end

	if data2.type == "consumable" then
		return ((data.consumables or {})[data2.name] or 0) > 0
	end

	if data2.type == "crate" then
		return false
	end

	if data2.type == "sticker" then
		return table.find(data.stickers or {}, data2.name) ~= nil
	end

	if data2.type == "emote" then
		return table.find(data.emotes or {}, data2.name) ~= nil
	end

	if data2.type == "flair" then
		return table.find(data.flairs or {}, data2.name) ~= nil
	end

	return data2.type == "nametag" and table.find(data.nametags or {}, data2.name) ~= nil
end

function Items.entryOwned(p, p2, p3, p4)
	local props = p3.component.props or {}
	local ownershipAttribute = props.ownershipAttribute

	local v = Items.itemOwned(p, p2) or Items.itemOwned(p, props.ownershipItem)

	if not v then
		if type(ownershipAttribute) == "string" then
			return p4 and p4[ownershipAttribute] == true
		end

		return false
	end

	return v
end

local function isPlaceholderItem(item): boolean -- 4 equivalent calls inferred from this helper
	if type(item) ~= "table" or item.type == nil then
		return false
	end

	return item.cost == nil
		and item.costs == nil
		and item.gamepassId == nil
		and item.rarity == nil
		and item.amount == nil
		and item.skin == nil
end

local function hasPlaceholderIdentity(data): boolean -- 2 equivalent calls inferred from this helper
	if type(data) ~= "table" then
		return false
	end

	if data.type == "tower" then
		return data.tower ~= nil or data.name ~= nil
	end

	if data.type ~= "skin" then
		return data.name ~= nil or data.stat ~= nil
	end

	return data.tower ~= nil and data.skin ~= nil
end

local function matchesPlaceholderItem(item, data): boolean
	if type(item) ~= "table" or type(data) ~= "table" or item.type ~= data.type then
		return false
	end

	if data.type == "tower" then
		local tower = data.tower or data.name
		return tower ~= nil and item.tower == tower
	elseif data.type == "skin" then
		return data.tower ~= nil and data.skin ~= nil and item.tower == data.tower and item.skin == data.skin
	else
		local name = data.name or data.stat
		return name ~= nil and (item.name == name or item.stat == name)
	end
end

local function findPlaceholderItem(items, p)
	if type(items) ~= "table" then
		return nil
	end

	for k, item in items do
		if matchesPlaceholderItem(item, p) then
			return item, k
		end
	end

	return nil
end

local function createPlaceholderFallbackItem(item, props, kind: string?)
	if type(item) ~= "table" or type(props) ~= "table" then
		return nil
	end

	if not hasPlaceholderIdentity(item) then -- inferred equivalent call
		return nil
	end

	local v

	if item.type == "tower" then
		v = type(props.gamepassId) == "number"
	else
		v = false
	end

	if kind ~= "FeaturedHero" and not v then
		return nil
	end

	local clone = table.clone(item)

	if item.type == "tower" then
		local tower = item.tower or item.name

		if type(tower) ~= "string" then
			return nil
		end

		clone.tower = tower
	end

	if type(props.gamepassId) == "number" then
		clone.gamepassId = props.gamepassId
	end

	clone.giftId = props.giftId
	clone.__shopTemplateFallback = true

	return clone
end

function Items.resolve(items, data)
	local props = data.component.props or {}
	local item = props.item

	if not items then
		return item
	end

	if isPlaceholderItem(item) then -- inferred equivalent call
		local v

		if type(items) == "table" then
			for _, item2 in items do
				if matchesPlaceholderItem(item2, item) then
					v = item2
					break
				end
			end
		end

		if v then
			return v
		end

		if hasPlaceholderIdentity(item) then -- inferred equivalent call
			return createPlaceholderFallbackItem(item, props, data.component.type)
		end
	end

	local v = items[data.dataKey] or items[data.id] or items[data.id:lower()]

	if v then
		return v
	end

	if isPlaceholderItem(item) then -- inferred equivalent call
		return createPlaceholderFallbackItem(item, props, data.component.type)
	end

	return item
end

function Items.resolveKey(items, p)
	local item = (p.component.props or {}).item

	if not isPlaceholderItem(item) then -- inferred equivalent call
		return p.dataKey
	end

	local v, v2

	if type(items) == "table" then
		for k, item2 in items do
			if matchesPlaceholderItem(item2, item) then
				v, v2 = k, item2 -- parallel
				break
			end
		end
	end

	return if v2 and type(v) == "string" then v else p.dataKey
end

local function shouldRenderEntry(resolved, p, p2): boolean
	if p.component.type == "FeaturedHero" or p.component.type == "FeaturedSquare" then
		return resolved ~= nil
	end

	if resolved and resolved.type == "tower" and Items.itemOwned(p2, resolved) then
		return false
	end

	if resolved then
		return true
	end

	return not isPlaceholderItem((p.component.props or {}).item) -- inferred equivalent call
end

local function isEntryForSale(resolved, p, marketplaceData) -- 3 equivalent calls inferred from this helper
	if p.component.type == "FeaturedHero" then
		return true
	end

	local props = p.component.props or {}
	return ShopMarketplace.isGamepassForSale(props, resolved, marketplaceData)
end

function Items.filterRenderable(p, data)
	local v, v2 = FeaturedMerch.select(p, data.merch)
	local result = {}

	for _, v3 in v do
		if v3 == v2 then
			table.insert(result, v3)
		else
			local resolved = Items.resolve(data.items, v3)

			if
				shouldRenderEntry(resolved, v3, data.inventory)
				and isEntryForSale(resolved, v3, data.marketplaceData) -- inferred equivalent call
			then
				table.insert(result, v3)
			end
		end
	end

	return result
end

function Items.getName(data, p)
	local props = p.props or {}

	if data then
		if data.type == "skin" and data.skin then
			return data.skin
		end

		if data.type == "tower" and data.tower then
			return TowerDisplayName.fromAsset(data.tower, nil)
		end

		if data.type == "crate" and data.displayName and data.displayName ~= "" then
			return data.displayName
		end

		if data.name then
			return data.name
		end
	end

	if props.name then
		return props.name
	end

	if data and data.stat then
		return data.stat
	end

	return props.title or "Product"
end

function Items.getSubText(data)
	if not data then
		return ""
	end

	if data.type == "skin" and data.tower then
		return getSkinTowerDisplayName(data, TowerDisplayName.fromAsset) or data.tower -- inferred equivalent call
	else
		if data.type == "tower" then
			local towerCategory = LayoutUtils.getTowerCategory(data)
			return towerCategory and LayoutUtils.getTowerCategoryName(towerCategory) or ""
		end

		local rarity = data.rarity

		if rarity == nil then
			return ""
		end

		return Constants.RARITY_NAMES[tostring(rarity)] or tostring(rarity)
	end
end

function Items.getTowerEntriesByCategory(items, data)
	local towerEntries = {}

	for _, item in items do
		local resolved = Items.resolve(data.items, item)

		if not (shouldRenderEntry(resolved, item, data.inventory) and isEntryForSale(resolved, item, data.marketplaceData)) then -- inferred equivalent call
			continue
		end

		local towerCategory = LayoutUtils.getTowerCategory(resolved)

		if not towerCategory then
			continue
		end

		towerEntries[towerCategory] = towerEntries[towerCategory] or {}
		table.insert(towerEntries[towerCategory], item)
	end

	for _, list in towerEntries do
		table.sort(list, function(a, b)
			return ShopSortUtils.compareItems(Items.resolve(data.items, a), Items.resolve(data.items, b))
		end)
	end

	return towerEntries
end

function Items.getCrateCategory(p)
	if not p or p.type ~= "crate" then
		return nil
	end

	local category = p.category

	if category == Enum2.CrateCategory.Event then
		return Enum2.CrateCategory.Event
	end

	if type(category) == "string" then
		local lower = category:lower()

		if lower == "event" or lower == "holiday" or lower == "seasonal" then
			return Enum2.CrateCategory.Event
		end
	end

	if category == Enum2.CrateCategory.Robux then
		return Enum2.CrateCategory.Robux
	end

	if category == Enum2.CrateCategory.Consumables then
		return Enum2.CrateCategory.Consumables
	end

	return Enum2.CrateCategory.Default
end

function Items.getCrateCategoryName(p: number)
	return Enum2.CrateCategory.ToString(p) or tostring(p)
end

function Items.getCrateCategoryOrder(items, p)
	local personalizationPlayerPosition = nil

	for _, item in items do
		local resolved = Items.resolve(p.items, item)

		if not (resolved and resolved.type == "crate") then
			continue
		end

		personalizationPlayerPosition = tonumber(resolved.personalizationPlayerPosition)

		if personalizationPlayerPosition ~= nil then
			break
		end
	end

	local clone = table.clone(Constants.CRATE_CATEGORY_ORDER)
	table.sort(clone, function(a, b): boolean
		local crateCategoryPriority = ShopSortUtils.getCrateCategoryPriority(a, personalizationPlayerPosition)
		local crateCategoryPriority2 = ShopSortUtils.getCrateCategoryPriority(b, personalizationPlayerPosition)

		if crateCategoryPriority == crateCategoryPriority2 then
			return a < b
		end

		return crateCategoryPriority < crateCategoryPriority2
	end)

	return clone
end

function Items.getCrateEntriesByCategory(items, data)
	local crateEntries = {}

	for _, item in items do
		local resolved = Items.resolve(data.items, item)

		if not (shouldRenderEntry(resolved, item, data.inventory) and isEntryForSale(resolved, item, data.marketplaceData)) then -- inferred equivalent call
			continue
		end

		local crateCategory = Items.getCrateCategory(resolved)

		if not crateCategory then
			continue
		end

		crateEntries[crateCategory] = crateEntries[crateCategory] or {}
		table.insert(crateEntries[crateCategory], item)
	end

	for _, list in crateEntries do
		table.sort(list, function(a, b)
			return ShopSortUtils.compareItems(Items.resolve(data.items, a), Items.resolve(data.items, b))
		end)
	end

	return crateEntries
end

function Items.hasAvailableTowerProducts(p, p2, p3): boolean
	local entries = LayoutUtils.collectEntries(p.components, p.key, LayoutUtils.formatSectionId(p.key), {})

	for _, entry in entries do
		local resolved = Items.resolve(p2, entry)

		if resolved and resolved.type == "tower" and shouldRenderEntry(resolved, entry, p3) then
			return true
		end
	end

	return false
end

return Items