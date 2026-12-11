local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.Button)
local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)
local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local color = Color3.fromRGB(210, 55, 55)

local function SandboxExitButton(p)
	local state, setState = React.useState(false)
	local scale = useScale(1.5)

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		ExitButtonContainer = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 24, 1, -24),
				Size = UDim2.fromOffset(210, 60)
			},
			{
				UIScale = createElement("UIScale", { Scale = scale }),
				ExitButton = createElement(Button, {
					anchorPoint = Vector2.new(0.5, 0.5),
					color = color,
					dontScale = true,
					loading = p.exiting,
					onClick = function()
						if p.exiting then
							return
						end

						setState(true)
					end,
					position = UDim2.fromScale(0.5, 0.5),
					size = UDim2.fromScale(1, 1),
					text = p.exiting and "Returning..." or "Return to Lobby",
					textSize = 20
				})
			}
		),
		Prompt = createElement(PromptModal, {
			actions = {
				{
					key = "returnToLobby",
					color = color,
					onClick = function()
						setState(false)
						p.onExit()
					end,
					text = "Return to Lobby"
				},
				{
					key = "cancel",
					color = Color3.fromRGB(39, 39, 39),
					onClick = function()
						setState(false)
					end,
					text = "Cancel"
				}
			},
			description = "Are you sure you want to return to the lobby?",
			subject = "Leave Sandbox?",
			visible = state
		})
	})
end

return SandboxExitButton