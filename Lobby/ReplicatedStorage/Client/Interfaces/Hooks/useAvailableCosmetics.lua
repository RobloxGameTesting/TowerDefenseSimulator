local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local useStickers = require(ReplicatedStorage.Client.Interfaces.Hooks.useStickers)

local useCache = require(Hooks.useCache)
local useEmotes = require(Hooks.useEmotes)
local useFlairs = require(Hooks.useFlairs)
local useTags = require(Hooks.useTags)
local useTotems = require(Hooks.useTotems)

local useMemo = React.useMemo

local function useAvailableCosmetics(flag: boolean?)
	local v = useStickers()
	local v2 = useEmotes()
	local v3 = useTotems()
	local v4 = useTags()
	local v5 = useFlairs()

	local v6 = useCache("Inventory.Nametags", { "Default", "Birds" }, flag)
	local v7 = useCache("Inventory.Flairs", { "Developer" }, flag)
	local v8 = useCache("Inventory.Stickers", { Clown = true, Flex = true, ["Sad Scout"] = true }, flag)

	local v9 = useCache("Inventory.Totems", { "Rift Walker", "Null Scout", "Default" }, flag)
	local v10 = useCache("Inventory.Emotes", v2, flag)

	local tags = useCache("Equipped.Nametag", "Default", flag)
	local totems = useCache("Equipped.Totem", "Default", flag)
	local flairs = useCache("Equipped.Flair", "", flag)
	local stickers = useCache("Equipped.Stickers", {}, flag)
	local emotes = useCache("Equipped.Emotes", {}, flag)

	return (useMemo(function()
		return {
			equipped = {
				stickers = stickers,
				emotes = emotes,
				totems = totems,
				tags = tags,
				flairs = flairs
			},
			inventory = {
				stickers = Sift.Dictionary.map(v8, function(_, p)
					return v[p]
				end),
				emotes = Sift.Dictionary.map(v10, function(_, p)
					return v2[p]
				end),
				totems = Sift.Dictionary.map(v9, function(p)
					return v3[p], p
				end),
				tags = Sift.Dictionary.map(v6, function(p)
					return v4[p], p
				end),
				flairs = Sift.Dictionary.map(v7, function(p)
					return v5[p], p
				end)
			}
		}
	end, {
		v,
		v2,
		v3,
		v4,
		v5,
		v8,
		v10,
		v9,
		v6,
		v7,
		stickers,
		emotes,
		totems,
		tags,
		flairs
	}))
end

return useAvailableCosmetics