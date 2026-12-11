local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Charm = require(ReplicatedStorage.Packages.Charm)
local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local React = require(ReplicatedStorage.Packages.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)

local useEffect = React.useEffect

local atom = Charm.atom({
	towers = {},
	crates = {},
	skins = {},
	modifiers = {},
	consumables = {},
	stickers = {},
	emotes = {},
	totems = {},
	flairs = {},
	nametags = {}
})

local context = React.createContext(atom())

local v = {}
local v2 = nil

local function subscribeToInventory()
	local v3 = next(v) ~= nil
	local function fn()
		v[fn] = nil

		if v2 and next(v) == nil then
			v2()
			v2 = nil
		end
	end

	if v3 then
		return fn
	end

	local cache = Cache("Inventory.Troops")
	local cache2 = Cache("Inventory.Crates")
	local cache3 = Cache("Inventory.Skins")
	local cache4 = Cache("Inventory.Modifiers")
	local cache5 = Cache("Inventory.Consumables")
	local cache6 = Cache("Inventory.Stickers")
	local cache7 = Cache("Inventory.Emotes")
	local cache8 = Cache("Inventory.Totems")
	local cache9 = Cache("Inventory.Flairs")
	local cache10 = Cache("Inventory.Nametags")

	for _, v4 in {
		cache,
		cache2,
		cache3,
		cache4,
		cache5,
		cache6,
		cache7,
		cache8,
		cache9,
		cache10
	} do
		if not v4:GetValue() then
			v4:Download()
		end
	end

	local computed = Charm.computed(function()
		local towers = cache:GetValue() or {}
		local crates = cache2:GetValue() or {}
		local value = cache3:GetValue() or {}
		local modifiers = cache4:GetValue() or {}
		local consumables = cache5:GetValue() or {}
		local value2 = cache6:GetValue() or {}
		local value3 = cache7:GetValue() or {}
		local totems = cache8:GetValue() or {}
		local flairs = cache9:GetValue() or {}
		local nametags = cache10:GetValue() or {}

		return {
			towers = towers,
			skins = Sift.Dictionary.map(value, function(p, _)
				return Sift.Array.map(p, function(p2)
					return p2.Name
				end)
			end),
			crates = crates,
			modifiers = modifiers,
			consumables = consumables,
			stickers = Sift.Dictionary.keys(value2),
			emotes = Sift.Dictionary.keys(value3),
			totems = totems,
			flairs = flairs,
			nametags = nametags
		}
	end)

	v2 = CharmUtil.watch(computed, function(p)
		atom(p)
	end)

	return fn
end

local InventoryContext = {}

function InventoryContext.getInventory()
	return atom()
end

InventoryContext.inventoryContext = context

function InventoryContext.inventoryProvider(p)
	local v3 = useAtom(atom)

	useEffect(function()
		return subscribeToInventory()
	end, {})

	return React.createElement(context.Provider, { value = v3 }, p.children)
end

function InventoryContext.useInventory()
	return (React.useContext(context))
end

return InventoryContext