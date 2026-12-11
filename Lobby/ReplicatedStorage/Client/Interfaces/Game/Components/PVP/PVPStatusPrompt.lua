local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function PVPStatusPrompt(props)
	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.5, 0.12),
		Size = props.Size or UDim2.fromScale(1, 0.12),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.25,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		status = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9),
			Text = props.text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 27,
			TextWrapped = true,
			ZIndex = 2
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 4, Transparency = 0.6 })
		}),
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Image = "rbxassetid://9239716855",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 10, 1, 10),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		}),
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
		uICorner = createElement("UICorner"),
		uISizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(500, 1e999) })
	})
end

return React.memo(PVPStatusPrompt)