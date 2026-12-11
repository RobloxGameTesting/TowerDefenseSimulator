local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactUtils = require(ReplicatedStorage.Shared.UI.ReactUtils)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
return React.memo(function(props)
	local v, v2 = React.useBinding(30)
	local v3 = useTransparencyModifier(props.transparency)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(177, 177, 177),
		BackgroundTransparency = v3(0.94),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		AnchorPoint = props.anchorPoint,
		Position = props.position or UDim2.fromScale(0, 0.044758),
		Size = props.size or UDim2.fromScale(1, 0.20442),
		[React.Change.AbsoluteSize] = function(p)
			v2(p.AbsoluteSize.Y / 2)
		end
	}, {
		displayName = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.039, 0.05),
			Size = UDim2.fromScale(0.7, 0.5),
			Text = props.displayName or props.userName or "Player",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = v:map(function(value)
				return (math.floor((math.clamp(value, 8, 50))))
			end),
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = v3(0)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 3, Transparency = v3(0) })
		}),
		username = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.037, 0.5),
			Size = UDim2.fromScale(0.7, 0.4),
			Text = ReactUtils.map(props.userName, function(value)
				return `@{value or "Player"}`
			end),
			TextColor3 = Color3.fromRGB(222, 222, 222),
			TextSize = v:map(function(p)
				return (math.floor((math.clamp(p * 0.8, 8, 50))))
			end),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = v3(0)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = v3(0) })
		}),
		characterPortrait = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = v3(0),
			Image = ReactUtils.map(props.userId, function(value)
				return `rbxthumb://type=AvatarHeadShot&id={value or 19004289}&w=352&h=352`
			end),
			Position = UDim2.fromScale(0.98, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.85, 0.85),
			SizeConstraint = Enum.SizeConstraint.RelativeYY
		})
	})
end)