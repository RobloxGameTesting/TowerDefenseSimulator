local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local function RadioCloseButton(props)
	return React.createElement("TextButton", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 60, 60),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Position = props.Position or UDim2.fromScale(0.969, 0.0208),
		Size = props.Size or UDim2.fromScale(0.15, 0.1),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		ZIndex = props.ZIndex,
		ref = props.ButtonRef,
		[React.Event.Activated] = props.onActivated
	}, {
		uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.167, 0) }),
		uIStroke = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(168, 58, 58),
			Thickness = 2
		}),
		imageLabel = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://132339685519457",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.533, 0.533)
		}),
		uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint"),
		uITextSizeConstraint = React.createElement("UITextSizeConstraint", { MaxTextSize = 38 })
	})
end

return RadioCloseButton