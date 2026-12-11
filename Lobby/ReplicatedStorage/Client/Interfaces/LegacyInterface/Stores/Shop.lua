local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Charm = require(ReplicatedStorage.Packages.Charm)

local function shouldPopulate(dateTime, dateTime2) -- 1 equivalent call inferred from this helper
	if not RunService:IsRunning() then
		return dateTime
	end

	if dateTime2 == nil then
		return {}
	end

	return dateTime2
end

local function cloneValue(items)
	if type(items) ~= "table" then
		return items
	end

	local result = {}

	for k, item in items do
		result[k] = cloneValue(item)
	end

	return result
end

local dateTime = DateTime.fromUnixTimestamp(workspace:GetServerTimeNow())

local v = {
	Expires = shouldPopulate(DateTime.fromUnixTimestamp(dateTime.UnixTimestamp + 86400), dateTime), -- inferred equivalent call
	Bundles = 0,
	Rotations = 0,
	Featured = 0
}
RunService:IsRunning()
v.Bundles = {}
v.Rotations = RunService:IsRunning() and {} or {
	Emotes = { "Monster Mash", "Dab", "Beggin", "Smug" },
	Crates = { "Basic", "Golden", "Premium", "Deluxe" },
	Skins = {
		{ Troop = "Ace Pilot", Skin = "Navy", Crate = "Basic" },
		{ Troop = "Minigunner", Skin = "Golden", Crate = "Golden" },
		{ Troop = "Cowboy", Skin = "Retired", Crate = "Deluxe" },
		{ Troop = "Scout", Skin = "Intern", Crate = "Premium" },
		{ Troop = "Warden", Skin = "Pirate", Crate = "Pirate" }
	},
	Tags = { "Sunset", "Sour", "Retro", "Red", "Orange", "Noob", "Inverted", "Green" }
}

v.Featured = {
	{ Type = "Tower", Value = "Minigunner" },
	{ Type = "Tower", Value = "Accelerator" },
	{ Type = "Tower", Value = "Ace Pilot" },
	{ Type = "Crate", Value = "Basic" },
	{ Type = "Crate", Value = "Golden" },
	{ Type = "Crate", Value = "Deluxe" }
}

local signal, v2 = Charm.signal(v)
local Shop = {}
Shop.getState = signal

function Shop.getBundles()
	return signal().Bundles
end

function Shop.getExpires()
	return signal().Expires
end

function Shop.getFeatured()
	return signal().Featured
end

function Shop.getRotation(p: string)
	return signal().Rotations[p] or {}
end

function Shop.getRotations()
	return signal().Rotations
end

function Shop.setBundles(p)
	local value = cloneValue(signal())
	value.Bundles = cloneValue(p)
	v2(value)
end

function Shop.setExpires(expires)
	local value = cloneValue(signal())
	value.Expires = expires
	v2(value)
end

function Shop.setRotation(p: string, p2)
	local value = cloneValue(signal())
	value.Rotations[p] = cloneValue(p2)
	v2(value)
end

return Shop