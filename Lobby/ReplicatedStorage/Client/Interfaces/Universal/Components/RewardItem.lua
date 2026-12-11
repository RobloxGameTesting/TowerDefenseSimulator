local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		Size = props.Size,
		Position = props.Position,
		BackgroundTransparency = 0.8,
		BackgroundColor3 = Color3.fromRGB(124, 124, 124),
		LayoutOrder = props.LayoutOrder
	}, {
		uicorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		uistroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 1,
			Transparency = 0.5,
			Color = Color3.fromRGB(0, 0, 0)
		}),
		imageLabel = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(109, 109, 109),
			BackgroundTransparency = 0.5,
			Position = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.fromScale(0.8, 0.8),
			Image = props.Icon
		}, {
			uiAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			uistroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Color = Color3.fromRGB(255, 255, 255),
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 2,
				Transparency = 0.8
			})
		}),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -14),
			Size = UDim2.new(1, -20, 0, 32),
			ZIndex = 2,
			Text = props.RewardText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			FontFace = Font.fromEnum(Enum.Font.GothamBlack)
		}, {
			uistroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Color = Color3.fromRGB(0, 0, 0),
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 2,
				Transparency = 0
			})
		})
	})
end