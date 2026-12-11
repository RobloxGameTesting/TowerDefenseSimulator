local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)

local PromptTextInput = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal.PromptTextInput)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local color = Color3.fromRGB(10, 220, 80)
local color2 = Color3.fromRGB(39, 39, 39)

local function CodesPrompt(props)
	return createElement(PromptModal, {
		visible = props.visible,
		subject = "Codes",
		description = "Enter a code to claim its reward.",
		playClick = props.playClick,
		body = createElement(PromptTextInput, {
			text = props.code,
			placeholder = "Enter code",
			onTextChanged = props.onCodeChanged,
			onSubmit = props.onRedeem
		}),
		actions = {
			{
				key = "redeem",
				text = props.redeeming and "Redeeming..." or "Redeem",
				color = color,
				onClick = function()
					props.onRedeem(props.code)
				end
			},
			{ key = "close", text = "Close", color = color2, onClick = props.onClose }
		}
	})
end

return CodesPrompt