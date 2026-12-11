local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bar = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Level.Bar)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local useSpring = ReactFlow.useSpring
local createElement = React.createElement
local useEffect = React.useEffect
local memo = React.memo

local v = memo(function(p)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = p.transparency:map(function(p2)
			return (math.lerp(0.6, 1, p2))
		end),
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.00847, 1)
	})
end)

local v2 = memo(function(p)
	local children = {}

	for _ = 1, 6 do
		table.insert(children, createElement(v, p))
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		ZIndex = 2,
		Size = UDim2.fromScale(1, 1)
	}, {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		createElement(React.Fragment, nil, children)
	})
end)

return (memo(function(props)
	local v3, v4 = useSpring({ damper = 1, speed = 15, start = 0, target = 0 })

	useEffect(function()
		v4({ force = -800 })
	end, { props.exp })

	return createElement("Frame", {
		Size = props.size or UDim2.fromScale(0.787, 0.333),
		Position = props.position or UDim2.fromScale(0.5, 0.917),
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 1),
		BackgroundTransparency = props.transparency:map(function(p)
			return (math.lerp(0.3, 1, p))
		end),
		BackgroundColor3 = Color3.new(1, 1, 1)
	}, {
		corner = createElement("UICorner"),
		gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(74, 74, 74)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
			}),
			Rotation = 90
		}),
		stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(22, 22, 22),
			Transparency = props.transparency,
			Thickness = 2
		}),
		marker = createElement(v2, { transparency = props.transparency }),
		bar = createElement(Bar, { progress = props.progress, transparency = props.transparency }),
		currentExp = createElement(TextLabel, {
			Size = UDim2.fromScale(0.979, 0.9),
			Position = v3:map(function(p)
				return UDim2.fromScale(0.5, 0.5 + p * 0.01)
			end),
			Text = `{props.exp} Exp`,
			FontWeight = "Black",
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3,
			StrokeThickness = 1,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			TextTransparency = props.transparency,
			StrokeTransparency = props.transparency
		}, {
			textSize = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
		}),
		requiredExp = createElement(TextLabel, {
			Size = UDim2.fromScale(0.979, 0.9),
			Position = UDim2.fromScale(0.5, 0.5),
			Text = Comma(props.maxExp),
			FontWeight = "Black",
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
			StrokeThickness = 1,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			TextTransparency = props.transparency,
			StrokeTransparency = props.transparency
		}, {
			textSize = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
		}),
		dropShadow = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = "rbxassetid://9239716855",
			ImageTransparency = props.transparency:map(function(p)
				return (math.lerp(0.2, 1, p))
			end),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 16, 1, 16),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		})
	})
end))