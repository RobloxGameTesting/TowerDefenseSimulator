local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Charm = require(ReplicatedStorage.Packages.Charm)

local function shouldPopulate(p, p2)
	if not RunService:IsRunning() then
		return p
	end

	if p2 == nil then
		return {}
	end

	return p2
end

local function shouldPopulateTowers(items)
	local result = {}

	for _, item in items do
		table.insert(result, { name = item, skin = "Default", type = "tower" })
	end

	if RunService:IsRunning() then
		return {}
	end

	return result
end

local function cloneArray(options) -- 7 equivalent calls inferred from this helper
	local array = {}

	for k, v in options or {} do
		array[k] = v
	end

	return array
end

local function cloneDictionary(options) -- 1 equivalent call inferred from this helper
	local dictionary = {}

	for k, v in options or {} do
		dictionary[k] = v
	end

	return dictionary
end

local function cloneEntries(items)
	local clones = {}

	for k, item in items do
		clones[k] = table.clone(item)
	end

	return clones
end

local function cloneInventory(inventory)
	local clones = {}

	for k, item in inventory do
		clones[k] = table.clone(item)
	end

	return clones
end

local v = {
	hotbar = RunService:IsRunning() and {} or {
		"Ranger",
		"Mecha Base",
		"Military Base",
		"Pursuit",
		"Ace Pilot"
	},
	pvphotbar = RunService:IsRunning() and {} or {
		"Ranger",
		"Mecha Base",
		"Military Base",
		"Pursuit",
		"Ace Pilot"
	},
	consumableHotbar = RunService:IsRunning() and {} or { "Nuke" },
	consumablePVPHotbar = RunService:IsRunning() and {} or { "Nuke" },
	tags = RunService:IsRunning() and {} or {
		Default = { Equipped = true }
	},
	flairs = 0,
	consumables = 0,
	totems = 0,
	emotes = 0,
	stickers = 0,
	crates = 0,
	skins = 0,
	inventory = 0,
	equippedFlair = "",
	pvpMode = false
}
RunService:IsRunning()
v.flairs = {}
v.consumables = RunService:IsRunning() and {} or { Nuke = 9000000000 }
v.totems = RunService:IsRunning() and {} or {
	Default = { Equipped = true },
	["Fallen King"] = { Equipped = false },
	["Molten Boss"] = { Equipped = false }
}
v.emotes = RunService:IsRunning() and {} or {
	Dab = { Equipped = false }
}
v.stickers = RunService:IsRunning() and {} or {
	["Mind Blown"] = { Equpped = false, Sorting = 0 }
}
v.crates = RunService:IsRunning() and {} or { Basic = 9000000000 }
v.skins = RunService:IsRunning() and {} or {
	Freezer = { "Default" },
	Minigunner = { "Default", "Golden" },
	Commander = { "Default" },
	Scout = { "Default", "Golden" },
	Farm = { "Default" },
	Turret = { "Default" },
	Sniper = { "Default" },
	Pursuit = { "Default" },
	["Military Base"] = { "Default" },
	Ranger = { "Default" }
}

v.inventory = shouldPopulateTowers({
	"Scout",
	"Freezer",
	"Minigunner",
	"Commander",
	"Mecha Base",
	"Farm",
	"Sniper",
	"Ace Pilot",
	"Pursuit",
	"Military Base",
	"Ranger"
})

local signal, v2 = Charm.signal(v)

local function setStateKey(p: string, p2) -- 9 equivalent calls inferred from this helper
	local v3 = signal()

	if v3[p] == p2 then
		return
	end

	local clone = table.clone(v3)
	clone[p] = p2
	v2(clone)
end

local function updateHotbar(p: string, callback)
	local v3 = signal()
	local clone = table.clone(v3)
	clone[p] = callback(v3[p])
	v2(clone)
end

local InventoryStore = {}
InventoryStore.getState = signal

function InventoryStore.getItems()
	return signal().inventory
end

function InventoryStore.getSkins()
	return signal().skins
end

function InventoryStore.getEmotes()
	return signal().emotes
end

function InventoryStore.getStickers()
	return signal().stickers
end

function InventoryStore.getCrates()
	return signal().crates
end

function InventoryStore.getHotbar()
	return signal().hotbar
end

function InventoryStore.getPvPHotbar()
	return signal().pvphotbar
end

function InventoryStore.getTotems()
	return signal().totems
end

function InventoryStore.getTags()
	return signal().tags
end

function InventoryStore.getFlairs()
	return signal().flairs
end

function InventoryStore.getEquippedFlair()
	return signal().equippedFlair
end

function InventoryStore.getConsumables()
	return signal().consumables
end

function InventoryStore.getConsumablesHotbar()
	return signal().consumableHotbar
end

function InventoryStore.getPvPConsumablesHotbar()
	return signal().consumablePVPHotbar
end

function InventoryStore.getPVPMode()
	return signal().pvpMode
end

function InventoryStore.setPVPMode(flag: boolean)
	setStateKey("pvpMode", flag) -- inferred equivalent call
end

function InventoryStore.setHotbar(options)
	setStateKey("hotbar", cloneArray(options)) -- inferred equivalent call
end

function InventoryStore.setPvPHotbar(options)
	setStateKey("pvphotbar", cloneArray(options)) -- inferred equivalent call
end

function InventoryStore.addHotbar(p: string, value: number?)
	local v3 = signal()
	local clone = table.clone(v3)
	clone.hotbar = (function(options)
		local array = cloneArray(options) -- inferred equivalent call

		if table.find(array, p) then
			return array
		end

		for i = 1, value or 4 do
			local item = array[i]

			if item == nil or item == p then
				array[i] = p
				return array
			end
		end

		return array
	end)(v3.hotbar)
	v2(clone)
end

function InventoryStore.addPvPHotbar(p: string, value: number?)
	local v3 = signal()
	local clone = table.clone(v3)
	clone.pvphotbar = (function(options)
		local array = cloneArray(options) -- inferred equivalent call

		if table.find(array, p) then
			return array
		end

		for i = 1, value or 4 do
			local item = array[i]

			if item == nil or item == p then
				array[i] = p
				return array
			end
		end

		return array
	end)(v3.pvphotbar)
	v2(clone)
end

function InventoryStore.removeFromHotbar(p: string)
	local v3 = signal()
	local clone = table.clone(v3)
	local hotbar = {}

	for k, v4 in v3.hotbar or {} do
		hotbar[k] = v4
	end

	local index = table.find(hotbar, p)

	if index then
		table.remove(hotbar, index)
	end

	clone.hotbar = hotbar
	v2(clone)
end

function InventoryStore.removeFromPvPHotbar(p: string)
	local v3 = signal()
	local clone = table.clone(v3)
	local pvphotbar = {}

	for k, v4 in v3.pvphotbar or {} do
		pvphotbar[k] = v4
	end

	local index = table.find(pvphotbar, p)

	if index then
		table.remove(pvphotbar, index)
	end

	clone.pvphotbar = pvphotbar
	v2(clone)
end

function InventoryStore.setSkin(p: string, skin: string)
	local v3 = signal()
	local inventory = cloneInventory(v3.inventory)

	for _, v4 in inventory do
		if v4.name == p and v4.type == "tower" then
			v4.skin = skin
		end
	end

	local clone = table.clone(v3)
	clone.inventory = inventory
	v2(clone)
end

function InventoryStore.setConsumableCounts(items)
	local v3 = signal()
	local consumables = {}

	for k, v4 in v3.consumables or {} do
		consumables[k] = v4
	end

	for k, item in items do
		consumables[k] = item
	end

	local clone = table.clone(v3)
	clone.consumables = consumables
	v2(clone)
end

function InventoryStore.setEquippedConsumables(options)
	setStateKey("consumableHotbar", cloneArray(options)) -- inferred equivalent call
end

function InventoryStore.setEquippedPVPConsumables(options)
	setStateKey("consumablePVPHotbar", cloneArray(options)) -- inferred equivalent call
end

function InventoryStore.setCrates(options)
	setStateKey("crates", cloneDictionary(options)) -- inferred equivalent call
end

function InventoryStore.setStickers(items)
	local v3 = signal()
	local entries = cloneEntries(v3.stickers)

	for k in items do
		if not entries[k] then
			entries[k] = { Equipped = false, Sorting = 999 }
		end
	end

	local clone = table.clone(v3)
	clone.stickers = entries
	v2(clone)
end

function InventoryStore.setEquippedStickers(items)
	local v3 = signal()
	local entries = cloneEntries(v3.stickers)

	for _, entry in entries do
		entry.Equipped = false
		entry.Sorting = 999
	end

	for k, item in items do
		local entry = entries[item]

		if not entry then
			continue
		end

		entry.Equipped = true
		entry.Sorting = k
	end

	local clone = table.clone(v3)
	clone.stickers = entries
	v2(clone)
end

function InventoryStore.setEmotes(items)
	local v3 = signal()
	local entries = cloneEntries(v3.emotes)

	for k, item in items do
		if entries[k] then
			entries[k].Equipped = item.Equipped
		else
			entries[k] = { Equipped = item.Equipped, Sorting = 999 }
		end
	end

	local clone = table.clone(v3)
	clone.emotes = entries
	v2(clone)
end

function InventoryStore.setEquippedEmotes(items)
	local v3 = signal()
	local entries = cloneEntries(v3.emotes)

	for _, entry in entries do
		entry.Equipped = false
		entry.Sorting = 999
	end

	for k, item in items do
		local entry = entries[item]

		if not entry then
			continue
		end

		entry.Equipped = true
		entry.Sorting = k
	end

	local clone = table.clone(v3)
	clone.emotes = entries
	v2(clone)
end

function InventoryStore.setTags(items)
	local v3 = signal()
	local entries = cloneEntries(v3.tags)
	local v4 = "Default"

	for k, entry in entries do
		if entry.Equipped then
			v4 = k
			break
		end
	end

	for _, item in items do
		entries[item] = {
			Equipped = v4 == item
		}
	end

	local clone = table.clone(v3)
	clone.tags = entries
	v2(clone)
end

function InventoryStore.setEquippedFlair(p: string)
	setStateKey("equippedFlair", p) -- inferred equivalent call
end

function InventoryStore.setFlairs(options)
	setStateKey("flairs", cloneArray(options)) -- inferred equivalent call
end

function InventoryStore.setEquippedTag(p: string)
	local v3 = signal()
	local entries = cloneEntries(v3.tags)

	for _, entry in entries do
		entry.Equipped = false
	end

	entries[p] = entries[p] or {}
	entries[p].Equipped = true

	local clone = table.clone(v3)
	clone.tags = entries
	v2(clone)
end

function InventoryStore.setTotems(items)
	local v3 = signal()
	local entries = cloneEntries(v3.totems)
	local v4 = "Default"

	for k, entry in entries do
		if entry.Equipped then
			v4 = k
			break
		end
	end

	for _, item in items do
		entries[item] = {
			Equipped = v4 == item
		}
	end

	local clone = table.clone(v3)
	clone.totems = entries
	v2(clone)
end

function InventoryStore.setEquippedTotem(p: string)
	local v3 = signal()
	local entries = cloneEntries(v3.totems)

	for _, entry in entries do
		entry.Equipped = false
	end

	entries[p] = entries[p] or {}
	entries[p].Equipped = true

	local clone = table.clone(v3)
	clone.totems = entries
	v2(clone)
end

function InventoryStore.setSkins(items)
	local v3 = {}

	for k, item in items do
		local names = {}

		for _, v4 in item do
			table.insert(names, v4.Name)
		end

		v3[k] = names
	end

	setStateKey("skins", v3) -- inferred equivalent call
end

function InventoryStore.setItems(items)
	local v3 = signal()
	local inventory = cloneInventory(v3.inventory)

	for _, item in items do
		local clone = table.clone(item)
		local v4 = false

		for k, v5 in inventory do
			if v5.name == clone.name and v5.type == clone.type then
				inventory[k] = clone
				v4 = true
				break
			end
		end

		if not v4 then
			table.insert(inventory, clone)
		end
	end

	local clone = table.clone(v3)
	clone.inventory = inventory
	v2(clone)
end

function InventoryStore.addItem(p)
	local v3 = signal()
	local inventory = cloneInventory(v3.inventory)
	table.insert(inventory, table.clone(p))

	local clone = table.clone(v3)
	clone.inventory = inventory
	v2(clone)
end

return InventoryStore