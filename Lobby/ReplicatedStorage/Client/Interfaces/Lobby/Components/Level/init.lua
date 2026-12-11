local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelBar = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Level.LevelBar)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local memo = React.memo

local Tween = ReactFlow.Tween
local Spring = ReactFlow.Spring
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useSpring = ReactFlow.useSpring

return (memo(function(props)
	local visible = props.visible ~= false
	local progress, v = useBinding((math.clamp(props.exp / props.maxExp, 0, 1)))

	local v2, v3 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.15) }),
			position = Spring({ target = UDim2.fromScale(0.5, 0.5), speed = 20, damper = 0.5 })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			position = Spring({ target = UDim2.fromScale(0.5, 1), speed = 20, damper = 0.5 })
		})
	}, { position = UDim2.fromScale(0.5, 1), transparency = 1 })

	local v4, v5 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	useEffect(function()
		v3(visible and "enable" or "disable")
	end, { visible })

	useEffect(function()
		v((math.clamp(props.exp / props.maxExp, 0, 1)))
	end, { props.exp, props.maxExp })

	useEffect(function()
		v5({ force = -800 })
	end, { props.level })

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 1),
		Position = props.position,
		Size = props.size or UDim2.fromScale(0.787, 0.333),
		LayoutOrder = props.layoutOrder or 0,
		Visible = v2.transparency:map(function(p): boolean
			return p < 1
		end),
		BackgroundTransparency = 1
	}, {
		uiAspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 12.5 }),
		uiSize = createElement("UISizeConstraint", {
			MaxSize = Vector2.new(1e999, useMediaQuery("large") and 45 or 30)
		}),
		content = createElement(
			"Frame",
			{
				Position = v2.position,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1
			},
			{
				container = createElement(LevelBar, {
					progress = progress,
					transparency = v2.transparency,
					exp = props.exp,
					maxExp = props.maxExp
				}),
				currentLevel = createElement(TextLabel, {
					Size = UDim2.fromScale(0.1, 0.583),
					Position = v4:map(function(p)
						return UDim2.fromScale(0, 1 + p * 0.01)
					end),
					AnchorPoint = Vector2.yAxis,
					FontWeight = "Black",
					StrokeColor = Color3.fromRGB(21, 56, 94),
					StrokeMode = Enum.ApplyStrokeMode.Contextual,
					StrokeLineJoinMode = Enum.LineJoinMode.Round,
					Text = props.level,
					TextScaled = true,
					StrokeThickness = 2,
					Transparency = v2.transparency
				}, {
					gradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 60, 255)),
							ColorSequenceKeypoint.new(0.249, Color3.fromRGB(35, 152, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(207, 251, 255))
						}),
						Rotation = -90
					}),
					textSize = createElement("UITextSizeConstraint", { MaxTextSize = 28 })
				}),
				nextLevel = createElement(TextLabel, {
					Size = UDim2.fromScale(0.1, 0.5),
					Position = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.one,
					FontWeight = "Black",
					StrokeColor = Color3.fromRGB(21, 56, 94),
					StrokeMode = Enum.ApplyStrokeMode.Contextual,
					StrokeLineJoinMode = Enum.LineJoinMode.Round,
					Text = props.level + 1,
					TextScaled = true,
					TextColor3 = Color3.fromRGB(148, 177, 202),
					StrokeThickness = 2,
					TextTransparency = v2.transparency,
					StrokeTransparency = v2.transparency
				}, {
					textSize = createElement("UITextSizeConstraint", { MaxTextSize = 28 })
				}),
				title = createElement(TextLabel, {
					Size = UDim2.fromScale(0.1, 0.375),
					Position = v4:map(function(p)
						return UDim2.fromScale(0, p * 0.01)
					end),
					AnchorPoint = Vector2.zero,
					Text = "Lv.",
					TextScaled = true,
					FontWeight = "Black",
					StrokeColor = Color3.fromRGB(33, 33, 33),
					StrokeLineJoinMode = Enum.LineJoinMode.Round,
					StrokeMode = Enum.ApplyStrokeMode.Contextual,
					Transparency = v2.transparency,
					StrokeThickness = 2
				}, {
					textSize = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
				})
			}
		)
	})
end))