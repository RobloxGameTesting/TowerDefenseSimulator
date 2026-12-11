local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(script:WaitForChild("Types"))

local Events = require(ReplicatedStorage.Shared.Data.Events)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local channel = Network.Channel("Seasons")

local updatedSeasons = Signal.new()

local modulesByName = {}

local function isSeasonActive(value): boolean
	if typeof(value) == "string" then
		value = modulesByName[value]

		if not value then
			return false
		end
	end

	if
		value.disabled
		or value.activeCondition and not value.activeCondition()
		or value.event and not Events.isActive(value.event)
	then
		return false
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	if serverTimeNow < value.startsAt.UnixTimestamp then
		return false
	end

	return not (value.endsAt and value.endsAt.UnixTimestamp < serverTimeNow)
end

local activeSeasons = {}
local inactiveSeasons = {}
local v = {}

for _, moduleScript in pairs(script:WaitForChild("Templates"):GetChildren()) do
	local module = require(moduleScript)

	table.sort(module.tiers, function(a, b): boolean
		return a.experience < b.experience
	end)

	modulesByName[module.name] = module
end

local function evaluateActivity()
	for _, v2 in pairs(modulesByName) do
		local seasonActive = isSeasonActive(v2)
		local v3 = seasonActive and activeSeasons or inactiveSeasons
		local v4 = seasonActive and inactiveSeasons or activeSeasons
		local v5 = v3[v2.name]
		local v6 = v4[v2.name]

		v3[v2.name] = v2
		v4[v2.name] = nil

		if v3[v2.name] ~= v5 or v4[v2.name] ~= v6 then
			updatedSeasons:Fire(v2.name)
		end
	end
end

channel:On("Experience", function(p: string, p2: number)
	local v2 = modulesByName[p]

	if not v2 then
		warn("Received experience for unknown season: " .. p)
	elseif not isSeasonActive(v2) then
		warn("Received experience for inactive season: " .. p)
	elseif v[p] then
		v[p]:Fire(p2)
	end
end)

evaluateActivity()
local Seasons = {}
Seasons.isSeasonActive = isSeasonActive

function Seasons.isSeasonPartTwo(p): boolean
	local nextPartAt = p.nextPartAt

	if nextPartAt then
		return workspace:GetServerTimeNow() > nextPartAt.UnixTimestamp
	end

	return false
end

function Seasons.getLastInactiveSeason()
	if next(activeSeasons) then
		return nil
	end

	local v2 = nil

	for _, v3 in pairs(inactiveSeasons) do
		if not v3.endsAt then
			continue
		end

		if v2 then
			if v3.endsAt.UnixTimestamp > v2.endsAt.UnixTimestamp then
				v2 = v3
			end
		else
			v2 = v3
		end
	end

	return v2
end

function Seasons.getSeasonChangedSignal(p: string)
	local v2 = modulesByName[p]

	if not v2 then
		warn("Unknown season: " .. p)
		return
	end

	if not isSeasonActive(v2) then
		warn("Inactive season: " .. p)
		return
	end

	local v3 = v[p]

	if not v3 then
		v3 = Signal.new()
		v[p] = v3
	end

	return v3
end

Seasons.evaluateActivity = evaluateActivity

function Seasons.getActiveSeasonById(value)
	if type(value) ~= "string" then
		return
	end

	local v2 = activeSeasons[value]

	if not v2 then
		return
	end

	if isSeasonActive(v2) then
		return v2
	end
end

Seasons.Seasons = modulesByName
Seasons.ActiveSeasons = activeSeasons
Seasons.InactiveSeasons = inactiveSeasons
Seasons.UpdatedSeasons = updatedSeasons
return Seasons