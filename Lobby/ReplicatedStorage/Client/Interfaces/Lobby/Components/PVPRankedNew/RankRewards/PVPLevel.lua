local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useTween = ReactFlow.useTween
return React.memo(function(props)
	local color = props.color or Color3.fromRGB(110, 110, 110)
	local v, v2 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		start = color,
		target = color
	})

	useEffect(function()
		v2({ target = color })
	end, { color })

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
		uiAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		bG1 = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://90548260210429",
			ImageColor3 = v,
			ImageTransparency = 0.4,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.75, 0.75),
			ZIndex = -1
		}, {
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
			uiStroke = createElement("UIStroke", { Color = v, Thickness = 2, Transparency = 0 })
		}),
		bG2 = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://85205412837336",
			ImageColor3 = v,
			ImageTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.2, 1.2)
		}),
		blur = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://103656828580888",
			ImageColor3 = v,
			ImageTransparency = 0.75,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.1, 1.1),
			ZIndex = -2
		}),
		shadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://120984827765904",
			ImageColor3 = Color3.fromRGB(),
			ImageTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.55),
			Size = UDim2.fromScale(1, 1),
			ZIndex = -3
		}),
		icon = createElement(ImageLabel, {
			Position = UDim2.fromScale(0.5, 0.525),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.8),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = props.levelIcon or 116954190056947,
			ZIndex = 2
		}),
		UserRankLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.8),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0.125),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 3,
			Text = props.levelText
		}, {
			UIStroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Transparency = 0,
				Thickness = 2
			})
		}),
		XPLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1.175),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.8, 0.175),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 5,
			Text = not (props.rank > 0) and "Starter" or props.rank
		}, {
			UIStroke = React.createElement("UIStroke", {
				Thickness = 1,
				Color = v,
				Transparency = 0.75
			}),
			UIGradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, color),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				}),
				Rotation = -90
			})
		}),
		children = createElement(React.Fragment, {}, props.children)
	})
end)