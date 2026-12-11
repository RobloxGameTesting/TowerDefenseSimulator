local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

return function(props)
	return createElement(ImageLabel, {
		Size = props.Size or UDim2.new(1, 0, 0, 125),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		ImageColor3 = Color3.fromRGB(126, 126, 126),
		Image = "rbxassetid://" .. props.ImageId,
		ImageTransparency = props.Transparency,
		ScaleType = Enum.ScaleType.Crop
	}, {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		uiAspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 3.5,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Height
		}),
		logo = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.078),
			Size = UDim2.fromScale(0.412, 0.481),
			ZIndex = 2,
			BackgroundTransparency = 1,
			Image = "rbxassetid://8013123216",
			ScaleType = Enum.ScaleType.Fit,
			ImageTransparency = props.Transparency
		}, {
			uiAspect = createElement("UIAspectRatioConstraint", {
				AspectRatio = 3,
				AspectType = Enum.AspectType.ScaleWithParentSize,
				DominantAxis = Enum.DominantAxis.Height
			})
		}),
		detail = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.717),
			Size = UDim2.fromScale(0.75, 0.155),
			ZIndex = 1,
			FontWeight = "Bold",
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 30,
			TextScaled = true,
			TextTransparency = props.Transparency,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 3,
			StrokeTransparency = props.Transparency
		}, {
			textSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 25 })
		}),
		version = createElement(TextLabel, {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(0.99, 0.99),
			Size = UDim2.fromScale(0.765, 0.146),
			ZIndex = 1,
			FontWeight = "Medium",
			Text = props.Version,
			TextTransparency = props.Transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 14,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 3,
			StrokeTransparency = props.Transparency
		}, {
			textSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 21 })
		})
	})
end