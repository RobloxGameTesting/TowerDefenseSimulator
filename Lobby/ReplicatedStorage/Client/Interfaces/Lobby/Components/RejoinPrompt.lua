local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local color = Color3.fromRGB(82, 255, 163)
local color2 = Color3.fromRGB(255, 124, 124)

local function RejoinPrompt(props)
	return createElement(PromptModal, {
		visible = props.visible,
		subject = "Rejoin Your Match?",
		description = "The match you left is still in progress.",
		playClick = props.playClick,
		actions = {
			{ key = "rejoin", text = "Rejoin", color = color, onClick = props.onRejoin },
			{ key = "cancel", text = "Cancel", color = color2, onClick = props.onCancel }
		}
	})
end

return RejoinPrompt