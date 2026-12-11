local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({
	challenge = nil,
	map = nil,
	timeExpires = nil,
	currentTimestamp = 0,
	completed = false,
	rewards = nil
})

local ChallengeMapStore = {}
ChallengeMapStore.getState = signal

local function setField(p: string, p2) -- 6 equivalent calls inferred from this helper
	local v2 = signal()

	if v2[p] == p2 then
		return
	end

	local clone = tbl.clone(v2)
	clone[p] = p2
	v(clone)
end

function ChallengeMapStore.setChallenge(p: string?)
	setField("challenge", p) -- inferred equivalent call
end

function ChallengeMapStore.setMap(p: string?)
	setField("map", p) -- inferred equivalent call
end

function ChallengeMapStore.setTimeExpires(p: number?)
	setField("timeExpires", p) -- inferred equivalent call
end

function ChallengeMapStore.setTimestamp(p: number)
	setField("currentTimestamp", p) -- inferred equivalent call
end

function ChallengeMapStore.setCompleted(flag: boolean)
	setField("completed", flag) -- inferred equivalent call
end

function ChallengeMapStore.setRewards(p)
	setField("rewards", p) -- inferred equivalent call
end

return ChallengeMapStore