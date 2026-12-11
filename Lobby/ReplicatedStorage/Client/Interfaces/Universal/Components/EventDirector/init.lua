local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommandsPanel = require(script.CommandsPanel)
local Controls = require(script.Controls)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
require(script.Types)
local WindowFrame = require(script.Parent.Inventory.WindowFrame)

local createElement = React.createElement

local v = { phase = "Idle", environment = "Not connected" }
local v2 = {}

local function EventDirectorPanel(props)
	local status = props.status or v
	local capabilities = props.capabilities or v2
	local busy = props.busy == true or props.retryable == true

	local v3 = (props.retryable and 56 or 0) + 72

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -32, 1, -32),
		Active = true,
		SelectionGroup = true
	}, {
		Constraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1320, 940) }),
		Window = createElement(WindowFrame, {
			size = UDim2.fromScale(1, 1),
			position = UDim2.new(),
			anchorPoint = Vector2.zero,
			filterSize = UDim2.new(1, 0, 0, 64),
			filterBackgroundTransparency = 0.12
		}, {
			Title = createElement(TextLabel, {
				Text = "EVENT DIRECTOR",
				TextSize = 24,
				TextScaled = false,
				Font = "GothamSSm",
				FontWeight = "Bold",
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.zero,
				Position = UDim2.fromOffset(18, 0),
				Size = UDim2.new(1, -112, 1, 0),
				StrokeColor = Color3.new(),
				StrokeTransparency = 0.35,
				StrokeThickness = 2
			}),
			Close = props.onClose and createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -80, 0, 8),
					Size = UDim2.fromOffset(68, 48)
				},
				{
					Button = createElement(Controls.Button, {
						text = "Close",
						onActivated = props.onClose
					})
				}
			),
			otherChildren = {
				Retry = props.retryable and props.onRetry and createElement(
					"Frame",
					{
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(16, 72),
						Size = UDim2.new(1, -32, 0, 48)
					},
					{
						Button = createElement(Controls.Button, {
							text = "Retry unconfirmed request",
							disabled = props.busy,
							onActivated = props.onRetry
						})
					}
				),
				Body = createElement("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(16, v3),
					Size = UDim2.new(1, -32, 1, -v3 - 18)
				}, {
					Commands = createElement(CommandsPanel, {
						actions = props.actions,
						status = status,
						capabilities = capabilities,
						busy = busy,
						onRunCommand = props.onRunCommand,
						onSendLiveMessage = function(message)
							props.onAction("send-live-message", { message = message })
						end,
						onStop = function()
							props.onAction("stop")
						end
					})
				})
			}
		})
	})
end

return EventDirectorPanel