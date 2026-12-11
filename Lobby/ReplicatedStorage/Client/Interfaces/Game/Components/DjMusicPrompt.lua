local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)

local PromptTextInput = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal.PromptTextInput)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local color = Color3.fromRGB(10, 220, 80)
local color2 = Color3.fromRGB(39, 39, 39)

local function DjMusicPrompt(props)
	return createElement(PromptModal, {
		visible = props.visible,
		subject = "DJ Booth",
		description = not props.songTitle and "Enter a Roblox audio ID to play it from your DJ Booth." or `Now playing: {props.songTitle}`,
		playClick = props.playClick,
		body = createElement(PromptTextInput, {
			text = props.audioId,
			placeholder = "Enter ID Here",
			onTextChanged = props.onAudioIdChanged,
			onSubmit = props.onPlay
		}),
		actions = {
			{
				key = "play",
				text = props.requesting and "Playing..." or "Play",
				color = color,
				onClick = function()
					props.onPlay(props.audioId)
				end
			},
			{ key = "close", text = "Close", color = color2, onClick = props.onClose }
		}
	})
end

return DjMusicPrompt