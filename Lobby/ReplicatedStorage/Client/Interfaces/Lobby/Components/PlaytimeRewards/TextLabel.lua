local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local function TextLabel(props)
	local clone = table.clone(props.children or {})

	if clone.UIStroke == nil then
		clone.UIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Thickness = 3
		})
	end

	return React.createElement("TextLabel", {
		AnchorPoint = props.AnchorPoint,
		Size = props.Size,
		BackgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(255, 255, 255),
		Position = props.Position,
		BackgroundTransparency = props.BackgroundColor3 == nil and 1 or 0,
		Text = props.Text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		FontFace = Font.fromName("Montserrat", props.FontWeight or Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		TextScaled = true,
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Center,
		LayoutOrder = props.LayoutOrder
	}, clone)
end

return React.memo(TextLabel)