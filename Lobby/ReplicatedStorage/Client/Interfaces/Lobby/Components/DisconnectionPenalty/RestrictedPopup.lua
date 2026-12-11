local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation

local Spring = ReactFlow.Spring

local function RestrictedPopup(props)
	local visible = props.Visible
	local onClose = props.OnClose
	local timeLeft = props.TimeLeft

	local v, v2 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0,
				framePosition = Spring({
					target = UDim2.new(0.5, 0, 0.5, 0),
					speed = 15,
					damper = 0.6
				}),
				frameSize = Spring({
					target = UDim2.new(0.2, 200, 0.2, 200),
					speed = 30,
					damper = 0.4
				}),
				rotation = Spring({ target = 0, speed = 35, damper = 0.1 })
			},
			{
				timestamp = 0.1,
				warningSignSize = Spring({
					target = UDim2.fromScale(0.6, 0.6),
					speed = 20,
					damper = 0.4
				}),
				warningSignRotation = Spring({ target = 0, speed = 25, damper = 0.1 }),
				warningSignTransparency = Spring({ target = 0, speed = 15, damper = 1 })
			},
			{
				timestamp = 0.2,
				textFrameT1 = Spring({ target = 0, speed = 25, damper = 1 }),
				textFrameT2 = Spring({ target = 0.9, speed = 25, damper = 1 }),
				disclaimerFrameSize = Spring({
					target = UDim2.fromScale(0.7, 0.2),
					speed = 20,
					damper = 0.5
				})
			},
			{
				timestamp = 0.3,
				clockFrameSize = Spring({
					target = UDim2.new(0.175, 0, 0.12, 0),
					speed = 20,
					damper = 0.45
				})
			},
			{
				timestamp = 0.4,
				buttonSize = Spring({
					target = UDim2.new(0.3, 0, 0.15, 0),
					speed = 20,
					damper = 0.45
				})
			}
		}),
		disable = useAnimation({
			framePosition = Spring({ target = UDim2.new(0.5, 0, 2, 0), speed = 14, damper = 0.5 }),
			frameSize = Spring({ target = UDim2.new(1, 200, 1, 200), speed = 15, damper = 0.5 }),
			rotation = Spring({ target = -45, speed = 25, damper = 0.3 }),
			warningSignSize = Spring({ target = UDim2.fromScale(2, 2), speed = 15, damper = 0.5 }),
			warningSignRotation = Spring({ target = -90, speed = 20, damper = 0.4 }),
			warningSignTransparency = Spring({ target = 1, speed = 15, damper = 1 }),
			textFrameT1 = Spring({ target = 1, speed = 15, damper = 1 }),
			textFrameT2 = Spring({ target = 1, speed = 15, damper = 1 }),
			disclaimerFrameSize = Spring({
				target = UDim2.fromScale(0, 0),
				speed = 20,
				damper = 0.4
			}),
			clockFrameSize = Spring({ target = UDim2.new(0, 0, 0, 0), speed = 25, damper = 0.3 }),
			buttonSize = Spring({ target = UDim2.fromScale(0, 0), speed = 15, damper = 0.4 })
		})
	}, {
		framePosition = UDim2.new(0.5, 0, 2, 0),
		frameSize = UDim2.new(1, 200, 1, 200),
		rotation = -45,
		warningSignRotation = -90,
		warningSignSize = UDim2.fromScale(2, 2),
		warningSignTransparency = 1,
		clockFrameSize = UDim2.new(0, 0, 0, 0),
		textFrameT1 = 1,
		textFrameT2 = 1,
		buttonSize = UDim2.fromScale(0, 0),
		disclaimerFrameSize = UDim2.fromScale(0, 0)
	})

	useReactBindings(function(p)
		if p then
			v2("enable")
		else
			v2("disable")
		end
	end, { visible })

	return React.createElement("Frame", {
		Visible = props.Visible,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v.framePosition,
		Rotation = v.rotation,
		Size = v.frameSize,
		BackgroundTransparency = 0.25,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", { AspectRatio = 2 }),
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
		UIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 3,
			Transparency = 0.75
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
		WarningSign = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, -0.3),
			Position = UDim2.new(0.5, 0, -0.25, 0),
			Size = v.warningSignSize,
			Rotation = v.warningSignRotation,
			Image = "rbxassetid://130313514632637",
			ImageTransparency = v.warningSignTransparency,
			BackgroundTransparency = 1,
			BorderSizePixel = 0
		}, {
			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 1
			})
		}),
		TopStripe = React.createElement("ImageLabel", {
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
		DisclaimerFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.4, 0),
			Size = v.disclaimerFrameSize,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v.textFrameT2
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
			DisclaimerText = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.fromScale(0.94, 0.675),
				TextScaled = true,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v.textFrameT1,
				RichText = true,
				Text = "You are currently <i>restricted</i> from matchmaking for leaving the match!",
				TextYAlignment = Enum.TextYAlignment.Center,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1
			})
		}),
		TimerFrame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.575, 0),
			Size = v.clockFrameSize,
			BackgroundColor3 = Color3.fromRGB(255, 74, 74),
			BackgroundTransparency = 0.8
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
			UIStroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(255, 74, 74),
				Thickness = 2,
				Transparency = 0.5
			}),
			TimerText = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.45, 0),
				Size = UDim2.fromScale(1, 0.8),
				TextScaled = true,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				TextColor3 = Color3.fromRGB(255, 74, 74),
				Text = timeLeft:map(function(p)
					local v3 = p < 0 and 0 or p

					local v4 = math.floor(v3 / 60)
					local v5 = v3 % 60
					return string.format("%02d:%02d", v4, v5)
				end),
				TextYAlignment = Enum.TextYAlignment.Center,
				TextXAlignment = Enum.TextXAlignment.Center,
				BackgroundTransparency = 1
			})
		}),
		DismissButton = React.createElement(GlowButton, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0.93, 0),
			Size = v.buttonSize,
			LayoutOrder = 1,
			text = "I Understand",
			textColor = Color3.fromRGB(255, 255, 255),
			color = Color3.fromRGB(255, 43, 43),
			clicked = onClose
		})
	})
end

return RestrictedPopup