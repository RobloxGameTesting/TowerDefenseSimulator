local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useTween = ReactFlow.useTween
return React.memo(function(props)
	local textColor = props.textColor or Color3.new(1, 1, 1)
	local color = props.color or Color3.fromRGB(110, 110, 110)
	local _icon = props.icon

	local textColor2, v = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		start = textColor,
		target = textColor
	})

	local imageColor, v2 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		start = color,
		target = color
	})

	useEffect(function()
		v2({ target = color })
	end, { color })

	useEffect(function()
		v({ target = textColor })
	end, { textColor })

	return createElement("Frame", {
		Position = props.Position or UDim2.fromScale(0.00481, 0.876),
		Size = props.Size or UDim2.fromScale(0.99, 0.124),
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder or 1,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		bG2 = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://134572808131205",
			ImageColor3 = imageColor,
			ImageTransparency = props.Transparency,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}),
		currentLevel = createElement("TextLabel", {
			AnchorPoint = props.textAnchorPoint or Vector2.new(0.5, 0.5),
			Position = props.textPosition or UDim2.fromScale(0.5, 0.5),
			Size = props.textSize or UDim2.fromScale(0.828, 0.581),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Text = props.levelText or `Level {props.level}`,
			TextColor3 = textColor2,
			TextTransparency = props.Transparency,
			TextScaled = props.textScale ~= false,
			TextSize = props.fontSize or 14,
			TextWrapped = props.textWrapped ~= false,
			TextXAlignment = props.textXAlignment or Enum.TextXAlignment.Center,
			TextYAlignment = props.textYAlignment or Enum.TextYAlignment.Center,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			)
		}),
		children = createElement(React.Fragment, {}, props.children)
	})
end)