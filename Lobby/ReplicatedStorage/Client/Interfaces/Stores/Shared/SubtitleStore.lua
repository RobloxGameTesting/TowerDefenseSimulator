local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local v = {
	speaker = "",
	text = "",
	speakerColor = Color3.fromRGB(255, 255, 255),
	lifetime = 0,
	visible = false,
	delay = nil
}

local signal, v2 = Charm.signal(v)

local signal2, setDirectorPreviewEnabled = Charm.signal(false)

local SubtitleStore = {}
SubtitleStore.getState = signal
SubtitleStore.getDirectorPreviewEnabled = signal2
SubtitleStore.setDirectorPreviewEnabled = setDirectorPreviewEnabled

local function setStateKey(p: string, p2) -- 6 equivalent calls inferred from this helper
	local v3 = signal()

	if v3[p] == p2 then
		return
	end

	local clone = table.clone(v3)
	clone[p] = p2
	v2(clone)
end

function SubtitleStore.setSpeaker(p: string)
	setStateKey("speaker", p) -- inferred equivalent call
end

function SubtitleStore.setText(p: string)
	setStateKey("text", p) -- inferred equivalent call
end

function SubtitleStore.setSpeakerColor(color: Color3)
	setStateKey("speakerColor", color) -- inferred equivalent call
end

function SubtitleStore.setLifetime(p: number)
	setStateKey("lifetime", p) -- inferred equivalent call
end

function SubtitleStore.setVisible(flag: boolean)
	setStateKey("visible", flag) -- inferred equivalent call
end

function SubtitleStore.setDelay(p: number?)
	setStateKey("delay", p) -- inferred equivalent call
end

return SubtitleStore