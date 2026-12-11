local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({
	enabled = false,
	skipEnabled = false,
	letterboxEnabled = false,
	aspectRatio = nil,
	titleCard = nil
})

local CutsceneStore = {}
CutsceneStore.getState = signal

local function setStateKey(p: string, p2) -- 5 equivalent calls inferred from this helper
	local v2 = signal()

	if v2[p] == p2 then
		return
	end

	local clone = table.clone(v2)
	clone[p] = p2
	v(clone)
end

function CutsceneStore.setEnabled(flag: boolean)
	setStateKey("enabled", flag) -- inferred equivalent call
end

function CutsceneStore.setSkipEnabled(flag: boolean)
	setStateKey("skipEnabled", flag) -- inferred equivalent call
end

function CutsceneStore.setLetterboxEnabled(flag: boolean)
	setStateKey("letterboxEnabled", flag) -- inferred equivalent call
end

function CutsceneStore.setAspectRatio(p: number?)
	setStateKey("aspectRatio", p) -- inferred equivalent call
end

function CutsceneStore.setTitleCard(p)
	setStateKey("titleCard", p) -- inferred equivalent call
end

return CutsceneStore