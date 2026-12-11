local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local MedalClipper = require(ReplicatedStorage.Client.Modules.MedalClipper)

local v = FFlagController.get("medal.autoclipping.enabled", true)
local v2 = FFlagController.get("medal.autoclipping.studio_enabled", false)

local v3 = -1e999
local v4 = {}

local function cleanTagValue(p) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return nil
	end

	local v5 = tostring(p):gsub("%s+", "_")

	if v5 == "" then
		return nil
	end

	return v5:sub(1, 64)
end

local function addTag(contextTags, k, item) -- 1 equivalent call inferred from this helper
	local v5 = cleanTagValue(k) -- inferred equivalent call
	local v6 = cleanTagValue(item) -- inferred equivalent call

	if v5 and v6 then
		contextTags[v5] = v6
	end
end

local function getContextTags(contextTags)
	local contextTags2 = {}

	if contextTags then
		for k, item in contextTags do
			addTag(contextTags2, k, item) -- inferred equivalent call
		end
	end

	return contextTags2
end

local function canClip(p: string, cooldown: number): boolean
	if RunService:IsStudio() and not v2() or not v() then
		return false
	end

	local now = os.clock()
	local v5 = v4[p]

	return not (v5 and now - v5 < cooldown) and not (now - v3 < 12)
end

local function recordClip(p: string) -- 1 equivalent call inferred from this helper
	v3 = os.clock()
	v4[p] = v3
end

return {
	TriggerClip = function(self: string, p: string, options): boolean
		local v5 = options or {}

		if not canClip(self, v5.cooldown or 60) then
			return false
		end

		local success, result = pcall(function()
			MedalClipper:TriggerClip(self, p, {
				duration = v5.duration or 30,
				captureDelayMs = v5.captureDelayMs,
				contextTags = getContextTags(v5.contextTags)
			})
		end)

		if not success then
			warn(`Medal clip trigger failed: {result}`)
			return false
		end

		recordClip(self) -- inferred equivalent call
		return true
	end
}