local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(script:WaitForChild("Types"))
local Events = require(ReplicatedStorage.Shared.Data.Events)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local updated = Signal.new()

local modulesByName = {}
local activeNights = {}

local function isNightsActive(data): boolean
	if RunService:IsStudio() then
		return true
	end

	if data.disabled or data.event and not Events.isActive(data.event) then
		return false
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	if data.startsAt ~= nil and serverTimeNow < data.startsAt.UnixTimestamp then
		return false
	end

	if data.endsAt == nil or not (data.endsAt.UnixTimestamp < serverTimeNow) then
		return true
	end

	warn("return false here")
	return false
end

local function isNightIndexActive(p, p2: number): boolean
	if RunService:IsStudio() then
		return true
	end

	if not isNightsActive(p) then
		return false
	end

	local night = p.nights[p2]

	if not (p and p.startsAt) then
		return false
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	if serverTimeNow < night.startsAt.UnixTimestamp then
		return false
	end

	return not (night.endsAt and night.endsAt.UnixTimestamp < serverTimeNow)
end

local function evaluateActivity()
	for _, v in pairs(modulesByName) do
		local nightsActive = isNightsActive(v)

		local name = v.name

		if not nightsActive then
			v = nil
		end

		activeNights[name] = v
	end
end

local function getActiveNights()
	evaluateActivity()
	return activeNights
end

for _, moduleScript in pairs(script:WaitForChild("Templates"):GetChildren()) do
	local module = require(moduleScript)
	modulesByName[module.name] = module
end

evaluateActivity()

return {
	getActiveNights = getActiveNights,
	isNightsActive = isNightsActive,
	isNightIndexActive = isNightIndexActive,
	evaluateActivity = evaluateActivity,
	Nights = modulesByName,
	ActiveNights = activeNights,
	Updated = updated
}