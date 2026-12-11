local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({
	rewards = {},
	title = "",
	description = "",
	thumbnail = "",
	smallDescription = "",
	objective = ""
})

local EventStore = {}
EventStore.getState = signal

local function setField(p: string, p2) -- 5 equivalent calls inferred from this helper
	local v2 = signal()

	if v2[p] == p2 then
		return
	end

	local clone = tbl.clone(v2)
	clone[p] = p2
	v(clone)
end

function EventStore.setRewards(p)
	local v2 = signal()

	if tbl.deepCompare(v2.rewards, p) then
		return
	end

	local clone = tbl.clone(v2)
	clone.rewards = tbl.deepClone(p)
	v(clone)
end

function EventStore.setTitle(p: string)
	setField("title", p) -- inferred equivalent call
end

function EventStore.setDescription(p: string)
	setField("description", p) -- inferred equivalent call
end

function EventStore.setThumbnail(p: string)
	setField("thumbnail", p) -- inferred equivalent call
end

function EventStore.setSmallDescription(p: string)
	setField("smallDescription", p) -- inferred equivalent call
end

function EventStore.setObjective(p: string)
	setField("objective", p) -- inferred equivalent call
end

return EventStore