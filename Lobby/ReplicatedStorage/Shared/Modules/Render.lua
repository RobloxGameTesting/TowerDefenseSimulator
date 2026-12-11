local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local v

if RunService:IsClient() then
	v = RunService.RenderStepped
else
	v = RunService.Stepped
end

local v2 = {}
local count = 0

local function getId() -- 1 equivalent call inferred from this helper
	count += 1
	return string.format("%02x", count)
end

local function removeRender(_, p) -- 1 equivalent call inferred from this helper
	if not v2[p] then
		return
	end

	v2[p]()
	v2[p] = nil
	return true
end

local function addRender(_, p, _, p2)
	if not p then
		p = getId() -- inferred equivalent call
	end

	removeRender(nil, p) -- inferred equivalent call
	v2[p] = Scheduler.add(`Render_{p}`, v, p2)

	return p
end

return { Add = addRender, Remove = removeRender }