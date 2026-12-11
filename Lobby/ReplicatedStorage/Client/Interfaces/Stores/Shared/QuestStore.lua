local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = { State = nil, Loaded = false, Error = nil }

local signal, v2 = Charm.signal(v)
local QuestStore = {}
QuestStore.getState = signal

function QuestStore.setQuestState(state)
	local clone = tbl.deepClone(signal())
	clone.State = state
	clone.Loaded = true
	clone.Error = nil
	v2(clone)
end

function QuestStore.setQuestError(err: string?)
	local clone = tbl.deepClone(signal())
	clone.Error = err
	v2(clone)
end

function QuestStore.clearQuestState()
	v2((tbl.deepClone(v)))
end

return QuestStore