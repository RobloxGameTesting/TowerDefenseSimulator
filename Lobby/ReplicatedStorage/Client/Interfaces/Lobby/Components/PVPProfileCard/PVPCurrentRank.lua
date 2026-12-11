local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactUtils = require(ReplicatedStorage.Shared.UI.ReactUtils)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
return React.memo(function(props)
	local v = useTransparencyModifier(props.transparency)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(195, 24, 24),
		BackgroundTransparency = v(0),
		AnchorPoint = props.anchorPoint,
		Position = props.position or UDim2.fromScale(0, 0.276243),
		Size = props.size or UDim2.fromScale(0.491713, 0.723757)
	}, {
		imageLabel = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = v(0),
			Image = ReactUtils.map(props.rankIcon, function(value)
				return `rbxassetid://{value or 79552995243967}`
			end),
			Position = UDim2.fromScale(0.5, 0.45),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(1.1, 1.1)
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		}),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.88),
			Size = UDim2.fromScale(2, 0.1),
			Text = props.rankName,
			TextColor3 = Color3.new(1, 1, 1),
			TextTransparency = v(0),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = v(0) }),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 30 })
		}),
		uIGradient = createElement("UIGradient", {
			Transparency = v(NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.4625),
				NumberSequenceKeypoint.new(1, 1)
			}))
		}),
		uICorner = createElement("UICorner", {
			CornerRadius = UDim.new(props.physical and 0 or 0.11236, 0)
		})
	})
end)