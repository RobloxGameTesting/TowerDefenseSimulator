local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({ ValidInstancesOrRefs = {} })
local TutorialStore = {}
TutorialStore.getState = signal

function TutorialStore.setUnlockedTower(unlockedTower: string?)
	local clone = tbl.deepClone(signal())
	clone.UnlockedTower = unlockedTower
	v(clone)
end

function TutorialStore.setSpotlightKeyName(spotlightKeyName: string?)
	local clone = tbl.deepClone(signal())
	clone.SpotlightKeyName = spotlightKeyName
	v(clone)
end

function TutorialStore.addValidInstanceOrRef(p: string, p2)
	local clone = tbl.deepClone(signal())
	clone.ValidInstancesOrRefs[p] = p2
	v(clone)
end

function TutorialStore.removeValidInstanceOrRef(p: string)
	local clone = tbl.deepClone(signal())
	clone.ValidInstancesOrRefs[p] = nil
	v(clone)
end

function TutorialStore.setSpotlightId(spotlightId: string?)
	local clone = tbl.deepClone(signal())
	clone.SpotlightId = spotlightId
	v(clone)
end

return TutorialStore