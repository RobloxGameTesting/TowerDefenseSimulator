local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TextBox = require(ReplicatedStorage.Client.Interfaces.Components.TextBox)

local createElement = React.createElement

return function(props)
	local placeholderText = props.placeholderText or "Type to search"

	return createElement("Frame", {
		BackgroundColor3 = props.backgroundColor or Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = props.backgroundTransparency or 0.5,
		Position = props.position or UDim2.fromOffset(512, 32),
		Size = props.size or UDim2.fromOffset(240, 24),
		BorderSizePixel = props.borderSizePixel or 0,
		BorderColor3 = props.borderColor or Color3.fromRGB(0, 0, 0),
		ZIndex = props.zIndex or 1
	}, {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uiStroke = createElement("UIStroke", { Color = Color3.fromRGB(255, 255, 255) }),
		searchBox = createElement(TextBox, {
			FontWeight = "Bold",
			PlaceholderText = placeholderText,
			Text = "",
			TextColor3 = props.textColor,
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0.9, 0, 0, 35),
			AutoLocalize = false,
			OnTextChanged = function(p)
				if props.onTextChanged then
					props.onTextChanged(p.Text)
				end
			end
		}, {
			uiTextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
		})
	})
end