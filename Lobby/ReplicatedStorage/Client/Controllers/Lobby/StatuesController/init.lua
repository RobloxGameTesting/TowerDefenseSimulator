local CollectionService = game:GetService("CollectionService")

local Animated = require(script.Types.Animated)
local Challenge = require(script.Types.Challenge)
local Christmas = require(script.Types.Christmas)
local Event = require(script.Types.Event)
local Night = require(script.Types.Night)
local Purchase = require(script.Types.Purchase)
local UGCAnimated = require(script.Types.UGCAnimated)

local StatuesController = {
	Animated = {},
	Purchase = {},
	Night = {},
	UGCAnimated = {},
	Christmas = {},
	Event = {},
	Challenge = {}
}

local function connectTagToStatue(p, tag, p2)
	local v = StatuesController[p]

	if not v then
		warn("Invalid statue type: " .. p)
		return
	end

	local function addStatue(p3)
		if v[p3] then
			return
		end

		v[p3] = p2.new(p3)
	end

	local function removeStatue(p3)
		local v2 = v[p3]

		if v2 then
			if v2.Destroy then
				v2:Destroy()
			end

			v[p3] = nil
		end
	end

	CollectionService:GetInstanceAddedSignal(tag):Connect(addStatue)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removeStatue)

	for _, v2 in ipairs(CollectionService:GetTagged(tag)) do
		task.spawn(addStatue, v2)
	end
end

task.spawn(({
	init = function()
		connectTagToStatue("Animated", "STATUE", Animated)
		connectTagToStatue("Purchase", "PURCHASE_STATUE", Purchase)
		connectTagToStatue("Night", "NIGHT_STATUE", Night)
		connectTagToStatue("UGCAnimated", "UGC_STATUE", UGCAnimated)
		connectTagToStatue("Christmas", "CHRISTMAS_STATUE", Christmas)
		connectTagToStatue("Event", "EVENT_STATUE", Event)
		connectTagToStatue("Challenge", "CHALLENGE_STATUE", Challenge)
	end
}).init)

return StatuesController