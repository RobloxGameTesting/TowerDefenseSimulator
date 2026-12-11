local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneSubtitle = require(ReplicatedStorage.Client.Interfaces.Game.Components.CutsceneSubtitle)
local React = require(ReplicatedStorage.Shared.UI.React)
local SubtitleStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SubtitleStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local function CutsceneSubtitleContent(props)
	local text = useCharmSelector(SubtitleStore.getState, function(p)
		return p.text
	end)

	local speaker = useCharmSelector(SubtitleStore.getState, function(p)
		return p.speaker
	end)

	local speakerColor = useCharmSelector(SubtitleStore.getState, function(p)
		return p.speakerColor
	end)

	local visible = useCharmSelector(SubtitleStore.getState, function(p)
		return p.visible
	end)

	return React.createElement(CutsceneSubtitle, {
		size = props.size,
		position = props.position,
		anchorPoint = props.anchorPoint,
		text = text,
		speaker = speaker,
		speakerColor = speakerColor,
		visible = visible
	})
end

return CutsceneSubtitleContent