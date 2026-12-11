local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local RadioCloseButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation

local Spring = ReactFlow.Spring
local createElement = React.createElement

local function HalloweenArrivalPrompt(props)
	local visible = props.visible

	local v, v2 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0,
				backgroundPosition = Spring({
					target = UDim2.fromScale(0.5, 0.5),
					speed = 14,
					damper = 0.5
				}),
				backgroundSize = Spring({
					target = UDim2.fromScale(1, 1),
					speed = 13,
					damper = 0.475
				}),
				backgroundRotation = Spring({ target = 0, speed = 13, damper = 0.475 })
			},
			{
				timestamp = 0.05,
				actionButtonPosition = Spring({
					target = UDim2.fromScale(0.5, 0.775),
					speed = 10,
					damper = 0.475
				})
			},
			{
				timestamp = 0.1,
				eventTextTransparency = Spring({ target = 0, speed = 15 })
			},
			{
				timestamp = 0.2,
				descriptionTextTransparency = Spring({ target = 0, speed = 10 })
			}
		}),
		disable = useAnimation({
			backgroundPosition = Spring({ target = UDim2.fromScale(0.5, 0.75), speed = 14 }),
			backgroundSize = Spring({ target = UDim2.new(0, 0, 0, 0), speed = 14 }),
			backgroundRotation = Spring({ target = 10, speed = 13 }),
			descriptionTextTransparency = Spring({ target = 1, speed = 10 }),
			eventTextTransparency = Spring({ target = 1, speed = 10 }),
			actionButtonPosition = Spring({ target = UDim2.fromScale(0.5, 1.2), speed = 12 })
		})
	}, {
		backgroundPosition = UDim2.fromScale(0.5, 0.75),
		backgroundSize = UDim2.new(0, 0, 0, 0),
		backgroundRotation = 10,
		actionButtonPosition = UDim2.fromScale(0.5, 1.2),
		descriptionTextTransparency = 1,
		eventTextTransparency = 1
	})

	useReactBindings(function(p)
		if p then
			v2("enable")
		else
			v2("disable")
		end
	end, { visible })

	return createElement("Frame", {
		Visible = props.visible,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.4, 50, 0.4, 50),
		BackgroundTransparency = 1,
		BorderSizePixel = 0
	}, {
		ContainerFrame = createElement("Frame", {
			Visible = props.visible,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v.backgroundPosition,
			Size = v.backgroundSize,
			BackgroundColor3 = Color3.fromRGB(54, 32, 88),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Rotation = v.backgroundRotation
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 1.75
			}),
			UIShadow = createElement("UIShadow", {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = 0,
				BlurRadius = UDim.new(0.2, 0)
			}),
			UIStroke = createElement(
				"UIStroke",
				{
					Color = Color3.fromRGB(255, 255, 255),
					Thickness = 4,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					Transparency = 0
				},
				{
					UIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 196, 91)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(157, 67, 191))
						}),
						Rotation = 90
					})
				}
			),
			EventLogo = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, -0.228),
				ImageColor3 = Color3.fromRGB(200, 200, 200),
				Size = UDim2.fromScale(0.5, 0.5),
				Image = "rbxassetid://131709383933532",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = -100
			}),
			EventImage = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				ImageColor3 = Color3.fromRGB(200, 200, 200),
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://127707544654477",
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = -100
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
				Frame = createElement("Frame", {
					BackgroundTransparency = 0,
					BackgroundColor3 = Color3.fromRGB(8, 8, 8),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(1, 0.75)
				}, {
					UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
					UIGradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 1)
						}),
						Rotation = -90
					})
				})
			}),
			EventText = createElement(TextLabel, {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.32),
				Size = UDim2.fromScale(1, 0.14),
				FontWeight = "Black",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v.eventTextTransparency,
				Text = "Solar Requiem",
				TextScaled = true,
				TextWrapped = true,
				ZIndex = 1,
				StrokeThickness = 0.075,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			}, {
				UIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 196, 91)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(157, 67, 191))
					}),
					Rotation = 90
				})
			}),
			DescriptionText = createElement(TextLabel, {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.15),
				FontWeight = "Bold",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v.descriptionTextTransparency,
				Text = "Welcome to the Solar Requiem Event for Halloween 2026! Prepare to play Night 1 of our 4 part event.",
				TextScaled = true,
				TextWrapped = true,
				ZIndex = 1,
				StrokeThickness = 0.125,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			}),
			ActionButton = createElement(GlowButton, {
				text = "Let's Go!",
				color = Color3.fromRGB(83, 255, 83),
				Size = UDim2.fromScale(0.25, 0.15),
				Position = v.actionButtonPosition,
				onActivated = props.onAction
			}),
			CloseButton = createElement(RadioCloseButton, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1.029, -0.051),
				onActivated = props.onClose
			})
		})
	})
end

return HalloweenArrivalPrompt