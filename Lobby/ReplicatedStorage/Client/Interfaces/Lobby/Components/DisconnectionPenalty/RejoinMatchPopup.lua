local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation
local useSpring = ReactFlow.useSpring

local Spring = ReactFlow.Spring

local function RejoinMatchPopup(props)
	local visible = props.Visible
	local onClose = props.OnClose
	local onRejoin = props.OnRejoin
	local offset = props.Offset

	local v, v2 = useSpring({ damper = 0.5, speed = 15, start = offset:getValue(), target = 0 })

	local v3, v4 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0,
				framePosition = Spring({
					target = UDim2.new(0.5, 0, 0.5, 0),
					speed = 20,
					damper = 0.4
				}),
				frameSize = Spring({
					target = UDim2.new(0.15, 200, 0.15, 200),
					speed = 15,
					damper = 0.4
				}),
				rotation = Spring({ target = 0, speed = 25, damper = 0.25 })
			},
			{
				timestamp = 0.1,
				disclaimer1Size = Spring({
					target = UDim2.new(0.875, 0, 0.18, 0),
					speed = 20,
					damper = 0.4
				})
			},
			{
				timestamp = 0.2,
				disclaimer2Size = Spring({
					target = UDim2.new(0.75, 0, 0.25, 0),
					speed = 20,
					damper = 0.4
				})
			},
			{
				timestamp = 0.3,
				buttonSize = Spring({ target = UDim2.fromScale(0.475, 1), speed = 20, damper = 0.4 })
			}
		}),
		disable = useAnimation({
			framePosition = Spring({ target = UDim2.new(0.5, 0, 0.75, 0), speed = 14, damper = 0.5 }),
			frameSize = Spring({ target = UDim2.new(0, 50, 0, 50), speed = 15, damper = 0.5 }),
			rotation = Spring({ target = 0, speed = 25, damper = 0.3 }),
			disclaimer2Size = Spring({ target = UDim2.new(0, 0, 0, 0), speed = 20, damper = 0.4 }),
			disclaimer1Size = Spring({ target = UDim2.new(0, 0, 0, 0), speed = 20, damper = 0.4 }),
			buttonSize = Spring({ target = UDim2.fromScale(0, 0), speed = 15, damper = 0.4 })
		})
	}, {
		framePosition = UDim2.new(0.5, 0, 0.75, 0),
		frameSize = UDim2.new(0, 50, 0, 50),
		disclaimer1Size = UDim2.fromScale(0, 0),
		disclaimer2Size = UDim2.fromScale(0, 0),
		buttonSize = UDim2.fromScale(0, 0),
		rotation = 0
	})

	useReactBindings(function(p)
		if p then
			v4("enable")
		else
			v4("disable")
		end
	end, { visible })

	useReactBindings(function(target)
		v2({ target = target })
	end, { offset })

	return React.createElement("Frame", {
		Visible = props.Visible,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v3.framePosition,
		Size = v3.frameSize,
		Rotation = v3.rotation,
		BackgroundTransparency = 0.25,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", { AspectRatio = 2 }),
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
		UIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2,
			Transparency = 0.75
		}),
		Stripe = React.createElement("ImageLabel", {
			Size = UDim2.new(1, 0, 0.1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Image = "rbxassetid://135054013494272",
			ImageTransparency = 0.8,
			ZIndex = 0
		}, {
			UIGradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		BottomStripe = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, 0, 0.1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Rotation = 180,
			Image = "rbxassetid://135054013494272",
			ImageTransparency = 0.8,
			ZIndex = 0
		}, {
			UIGradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		DropShadow = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromScale(1.25, 1.245),
			Image = "rbxassetid://129907606498721",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.5,
			BackgroundTransparency = 1,
			BorderSizePixel = 0
		}, {
			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 2
			})
		}),
		FillFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(255, 0, 0),
			BackgroundTransparency = 0.85,
			BorderSizePixel = 0,
			ZIndex = -1
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
			UIGradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.49, 0),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Offset = v:map(function(p)
					return Vector2.new(p, 0)
				end)
			})
		}),
		ButtonsFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.85),
			Size = UDim2.new(0.775, 0, 0.175, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0.12, 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			RejoinButton = React.createElement(GlowButton, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 0),
				Size = v3.buttonSize,
				LayoutOrder = 1,
				text = "Rejoin",
				textColor = Color3.fromRGB(255, 255, 255),
				color = Color3.fromRGB(43, 255, 149),
				clicked = onRejoin
			}),
			PenalizeButton = React.createElement(GlowButton, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 0),
				Size = v3.buttonSize,
				LayoutOrder = 2,
				text = "Dismiss",
				textColor = Color3.fromRGB(255, 255, 255),
				color = Color3.fromRGB(255, 43, 43),
				clicked = onClose
			})
		}),
		DisclaimerFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.145, 0),
			Size = v3.disclaimer1Size,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.9
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
			DisclaimerText = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.fromScale(0.95, 0.565),
				TextScaled = true,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Text = "Your last match is still in progress!",
				TextYAlignment = Enum.TextYAlignment.Center,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1
			})
		}),
		DisclaimerFrame2 = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.37, 0),
			Size = v3.disclaimer2Size,
			BackgroundColor3 = Color3.fromRGB(255, 74, 74),
			BackgroundTransparency = 0.75,
			BorderSizePixel = 0
		}, {
			UIGradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			DisclaimerText = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.fromScale(0.6, 0.8),
				TextScaled = true,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Italic
				),
				TextColor3 = Color3.fromRGB(255, 74, 74),
				RichText = true,
				Text = "Not rejoining will result in a <u>penalty</u>!",
				TextYAlignment = Enum.TextYAlignment.Center,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1
			})
		})
	})
end

return RejoinMatchPopup