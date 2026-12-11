local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent.Parent
local Types = require(parent.Types)

local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local Timezone = require(ReplicatedStorage.Shared.Data.Events.Timezone)

local function getTime(p)
	if not SharedGameConstants.IS_PROD then
		p = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
	end

	return Timezone("EST")(p)
end

local dateTime = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

local v = {
	name = "Adidas2026",
	startsAt = Timezone("EST")(dateTime),
	endsAt = Timezone("EST")(DateTime.fromUniversalTime(2026, 6, 12, 12, 0)),
	nights = 0,
	init = 0,
	intro = 0,
	unlock = 0,
	countDown = 0
}

local dateTime2 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime2 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

local v2 = { map = "Map1Adidas", startsAt = Timezone("EST")(dateTime2) }

local dateTime3 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime3 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

local nights = {
	v2,
	{ map = "Map2Adidas", startsAt = Timezone("EST")(dateTime3) },
	nil
}

local dateTime4 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)

if not SharedGameConstants.IS_PROD then
	dateTime4 = DateTime.fromUniversalTime(2025, 10, 18, 17, 0)
end

nights[3] = { map = "Map3Adidas", startsAt = Timezone("EST")(dateTime4) }
v.nights = nights

function v.init(_)
	warn("Adidas 2026 Statue initialized")
end

function v.intro(_)
	warn("Adidas 2026 Statue intro")
end

function v.unlock(_)
	warn("Adidas 2026 Statue unlocked")
end

function v.countDown(_, _: number) end

return Types(v)