local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cache = require(ReplicatedStorage.Shared.UI.Cache)
local Charm = require(ReplicatedStorage.Packages.Charm)
local InventoryStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.InventoryStore)
local ItemController = require(script.Parent.ItemController)
local LazyLoader = require(ReplicatedStorage.Shared.UI.LazyLoader)
local Network = require(ReplicatedStorage.Shared.UI.Network)
local PlayerStatsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerStatsStore)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local StickerController = require(ReplicatedStorage.Client.Controllers.Shared.StickerController)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local isRunning = RunService:IsRunning()
local legacyInventoryVersion = nil
local v = nil

local v2 = {}
v2.__index = v2

local channel = Network.Channel("Inventory")

local function includes(items, name): boolean -- 2 equivalent calls inferred from this helper
	for _, item in pairs(items) do
		if item == name then
			return true
		end
	end

	return false
end

local function subscribeToCache(k: string, onUpdated) -- 1 equivalent call inferred from this helper
	local cache = Cache(k)
	cache.Updated:Connect(onUpdated)
	return cache:Get():andThen(onUpdated)
end

local function getFusion() -- 3 equivalent calls inferred from this helper
	return require(ReplicatedStorage.Shared.UI.Fusion)
end

local function getLegacyInventoryVersion() -- 1 equivalent call inferred from this helper
	if not legacyInventoryVersion then
		legacyInventoryVersion = getFusion().Value(0) -- inferred equivalent call

		Charm.listen(InventoryStore.getState, function()
			legacyInventoryVersion:set(legacyInventoryVersion:get(false) + 1)
		end)
	end

	return legacyInventoryVersion
end

function v2:init(p)
	self:_getInfo(p)
end

function v2:_getInfo(callback)
	ItemController:init()

	if not isRunning then
		callback()
		return
	end

	local v3 = {
		["Equipped.Totem"] = function(p)
			InventoryStore.setEquippedTotem(p)
		end,
		["Equipped.Troops"] = function(p)
			InventoryStore.setHotbar(p)
		end,
		["Equipped.PVPTroops"] = function(p)
			InventoryStore.setPvPHotbar(p)
		end,
		["Equipped.PVPConsumables"] = function(p)
			InventoryStore.setEquippedPVPConsumables(p)
		end,
		["Equipped.Emotes"] = function(p)
			InventoryStore.setEquippedEmotes(p)
		end,
		["Equipped.Stickers"] = function(p)
			InventoryStore.setEquippedStickers(p)
		end,
		["Equipped.Nametag"] = function(p)
			InventoryStore.setEquippedTag(p)
		end,
		["Equipped.Flair"] = function(p)
			InventoryStore.setEquippedFlair(p)
		end,
		["Equipped.Consumables"] = function(p)
			InventoryStore.setEquippedConsumables(p)
		end,
		["Inventory.Skins"] = function(p)
			InventoryStore.setSkins(p)
		end,
		["Inventory.Totems"] = function(p)
			InventoryStore.setTotems(p)
		end,
		["Inventory.Crates"] = function(p)
			InventoryStore.setCrates(p)
		end,
		["Inventory.Troops"] = function(items)
			local v3 = {}

			for k, item in pairs(items) do
				table.insert(v3, {
					name = k,
					type = "tower",
					skin = item.Skin,
					golden = item.GoldenPerks
				})
			end

			InventoryStore.setItems(v3)
		end,
		["Inventory.Emotes"] = function(p)
			InventoryStore.setEmotes(p)
		end,
		["Inventory.Stickers"] = function(p)
			InventoryStore.setStickers(p)
		end,
		["Inventory.Nametags"] = function(p)
			InventoryStore.setTags(p)
		end,
		["Inventory.Flairs"] = function(p)
			InventoryStore.setFlairs(p)
		end,
		["Inventory.Consumables"] = function(p)
			InventoryStore.setConsumableCounts(p)
		end
	}

	for _, _ in { "Inventory", "Equipped" } do
		local v4 = {}

		for k, v5 in v3 do
			if not string.match(k, `^{k}`) then
				continue
			end

			local v6 = k
			table.insert(v4, (subscribeToCache(k, v5):timeout(60):catch(function(p) -- inferred equivalent call
				warn(`Failed to load {v6} data:`, p)
			end)))
		end

		TypedPromise.all(v4):await()
	end

	callback()
end

function v2.getItems(_)
	return InventoryStore.getItems()
end

function v2.getPVPMode(_)
	return InventoryStore.getPVPMode()
end

function v2.getSkins(_)
	return InventoryStore.getSkins()
end

function v2.getEmotes(_)
	return InventoryStore.getEmotes()
end

function v2.getStickers(_)
	return InventoryStore.getStickers()
end

function v2.getCrates(_)
	return InventoryStore.getCrates()
end

function v2.getHotbar(_)
	return InventoryStore.getHotbar()
end

function v2.getPvPHotbar(_)
	return InventoryStore.getPvPHotbar()
end

function v2.getTotems(_)
	return InventoryStore.getTotems()
end

function v2.getTags(_)
	return InventoryStore.getTags()
end

function v2.getFlairs(_)
	return InventoryStore.getFlairs()
end

function v2.getEquippedFlair(_)
	return InventoryStore.getEquippedFlair()
end

function v2.getConsumables(_)
	return InventoryStore.getConsumables()
end

function v2.getConsumablesHotbar(_)
	return InventoryStore.getConsumablesHotbar()
end

function v2.getPvPConsumablesHotbar(_)
	return InventoryStore.getPvPConsumablesHotbar()
end

function v2.updatePVPMode(_, p)
	InventoryStore.setPVPMode(p)
end

function v2.showGems(_)
	if not v then
		v = getFusion().Value(PlayerStatsStore.getShowGems()) -- inferred equivalent call
		Charm.listen(PlayerStatsStore.getShowGems, function(p)
			v:set(p)
		end)
	end

	return v
end

function v2:isSkinEquipped(p): boolean
	local name = p.tower.name

	for _, v3 in pairs(self:getItems()) do
		if v3.name == name and v3.type == "tower" then
			return v3.skin == p.name
		end
	end

	return false
end

function v2:isEquippable(p): boolean
	return table.find({ "tower", "skin", "charm", "tag", "consumable", "sticker", "flair" }, p.type) ~= nil
end

function v2:equip(p, flag: boolean?)
	if p.type ~= "consumable" and not self:owns(p) then
		return false, "You don't own this item!"
	end

	if not self:isEquippable(p) then
		return false, "This item is not equippable!"
	end

	if isRunning then
		local v3 = p.type == "charm" and "totem" or p.type
		local v4 = v3 == "tower" and (flag and "pvptower" or "tower")
			or v3 == "consumable" and (flag and "pvpconsumable" or "consumable")
			or v3

		if v4 == "sticker" then
			return StickerController.equipSticker(p)
		end

		local v5, v6 = channel:InvokeServer("Equip", v4, p.name)

		if v5 and p.type == "tower" then
			Sound("Equip"):Play()
		end

		return v5, v6
	end

	if p.type == "tower" then
		self:_addToHotbar(p, flag)
	end

	return true
end

function v2:_addToHotbar(p, flag: boolean?)
	if includes(flag and self:getPvPHotbar() or self:getHotbar(), p.name) then -- inferred equivalent call
		return
	end

	local v3 = PlayerStatsStore.getLevel() >= 10 and 5 or 4

	if flag then
		InventoryStore.addPvPHotbar(p.name, v3)
	else
		InventoryStore.addHotbar(p.name, v3)
	end
end

function v2:unequip(p, flag: boolean?)
	if isRunning then
		local v3 = p.type:sub(1, 1):upper() .. p.type:sub(2)
		local v4, v5 = channel:InvokeServer(
			"Unequip",
			v3:lower() == "tower" and (flag and "pvptower" or "tower") or v3:lower() == "consumable" and (flag and "pvpconsumable" or "consumable") or v3,
			p.name
		)

		if v4 and p.type == "tower" then
			Sound("Unequip"):Play()
		end

		return v4, v5
	end

	if p.type == "tower" then
		self:_removeFromHotbar(p, flag)
	end

	return true
end

function v2:_removeFromHotbar(p, flag: boolean?)
	if not includes(flag and self:getPvPHotbar() or self:getHotbar(), p.name) then -- inferred equivalent call
		return
	end

	if flag then
		InventoryStore.removeFromPvPHotbar(p.name)
	else
		InventoryStore.removeFromHotbar(p.name)
	end
end

function v2:ownsGolden(tower)
	if tower.type == "tower" then
		return self:owns({ type = "skin", name = "Golden", tower = tower })
	end

	return false
end

function v2:getSkin(p)
	for _, v3 in ipairs(self:getItems()) do
		if not (v3.type == "tower" and v3.name == p) then
			continue
		end

		local skin = v3.skin

		if skin then
			return ItemController:skin(v3.name, skin)
		end
	end

	return nil
end

function v2:isGoldenEquipped(p): boolean
	if not self:ownsGolden(p) then
		return false
	end

	local items = self:getItems()

	for _, item in ipairs(items) do
		if item.type == "tower" and item.name == p.name then
			return item.golden == true
		end
	end

	return false
end

function v2:owns(data): boolean
	if data.type == "emote" then
		return self:getEmotes()[data.name] ~= nil
	end

	if data.type == "sticker" then
		return self:getStickers()[data.name] ~= nil
	end

	if data.type == "tag" then
		return self:getTags()[data.name] ~= nil
	end

	if data.type == "flair" then
		return table.find(self:getFlairs(), data.name) ~= nil
	end

	if data.type == "charm" then
		return self:getTotems()[data.name] ~= nil
	end

	if data.type == "crate" then
		local v3 = self:getCrates()[data.name]
		return v3 ~= nil and v3 > 0
	elseif data.type == "consumable" then
		local v3 = self:getConsumables()[data.name]

		if data.info.PVP then
			return true
		end

		return (v3 or 0) > 0
	elseif data.type == "skin" then
		local v3 = self:getSkins()[data.tower.name]

		if not v3 then
			return false
		end

		for _, v4 in pairs(v3) do
			if v4 == data.name then
				return true
			end
		end

		return false
	else
		for _, v3 in pairs(self:getItems()) do
			if v3.name == data.name and v3.type == data.type then
				return true
			end
		end

		return false
	end
end

function v2:ownsComputed(p)
	local fusion = getFusion() -- inferred equivalent call
	local legacyInventoryVersion2 = getLegacyInventoryVersion() -- inferred equivalent call
	return fusion.Computed(function()
		legacyInventoryVersion2:get()
		return self:owns(p)
	end)
end

function v2:addItem(p)
	if self:owns(p) then
		return
	end

	InventoryStore.addItem(p)
end

function v2:isEquipped(p)
	if p.type ~= "consumable" and not self:owns(p) then
		return false
	end

	if p.type == "tower" then
		for _, v3 in pairs(self:getHotbar()) do
			if v3 == p.name then
				return true
			end
		end
	else
		if p.type == "emote" then
			local v3 = self:getEmotes()[p.name]
			return v3 and v3.Equipped
		end

		if p.type == "sticker" then
			local v3 = self:getStickers()[p.name]
			return v3 and v3.Equipped
		end

		if p.type == "tag" then
			local tags = self:getTags()
			return tags[p.name] and tags[p.name].Equipped
		end

		if p.type == "flair" then
			return self:getEquippedFlair() == p.name
		end

		if p.type == "charm" then
			local totems = self:getTotems()
			return totems[p.name] and totems[p.name].Equipped
		end

		if p.type == "consumable" then
			local v3 = self:getPVPMode() and self:getPvPConsumablesHotbar() or self:getConsumablesHotbar()

			return table.find(v3, p.name) ~= nil
		end
	end

	return false
end

function v2.applyGoldenPerks(_, p, flag: boolean)
	if p.type ~= "tower" then
		return false, "This item is not a tower!"
	end

	local v3, v4 = channel:InvokeServer(flag and "Equip" or "Unequip", "Golden", p.name)
	return v3, v4
end

function v2.applySkin(_, data)
	if data.type ~= "skin" then
		return false, "This item is not a skin!"
	end

	local name = data.tower.name
	local name2 = data.name

	if not isRunning then
		InventoryStore.setSkin(name, name2)

		return true
	end

	local v3, v4 = channel:InvokeServer("Equip", "Skin", name, name2)

	if v3 then
		InventoryStore.setSkin(name, name2)

		Sound("Skin"):Play()
	end

	return v3, v4
end

function v2.openCrate(_, p)
	local v3, v4 = channel:InvokeServer("Open", "Crate", p.Name)

	if v3 then
		return true, v3
	end

	return false, v4 or "You are unable to open this crate!"
end

return LazyLoader(v2)