local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({
	gamemodeData = {},
	visible = false,
	voted = false,
	readyCount = 0,
	readyVisible = true,
	selected = nil
})

local DifficultyStore = {}
DifficultyStore.getState = signal

function DifficultyStore.resetVote()
	local v2 = signal()
	local clone = tbl.clone(v2)
	clone.voted = false
	clone.readyCount = 0
	clone.readyVisible = true
	clone.selected = nil
	v(clone)
end

local function setField(p: string, p2) -- 6 equivalent calls inferred from this helper
	local v2 = signal()

	if v2[p] == p2 then
		return
	end

	local clone = tbl.clone(v2)
	clone[p] = p2
	v(clone)
end

function DifficultyStore.setGamemodeData(p)
	setField("gamemodeData", p) -- inferred equivalent call
end

function DifficultyStore.setDifficultyVisible(flag: boolean)
	setField("visible", flag) -- inferred equivalent call
end

function DifficultyStore.setReadyCount(p: number)
	setField("readyCount", p) -- inferred equivalent call
end

function DifficultyStore.setReadyVisible(flag: boolean)
	setField("readyVisible", flag) -- inferred equivalent call
end

function DifficultyStore.setSelected(p)
	setField("selected", p) -- inferred equivalent call
end

function DifficultyStore.setVoted(flag: boolean)
	setField("voted", flag) -- inferred equivalent call
end

return DifficultyStore