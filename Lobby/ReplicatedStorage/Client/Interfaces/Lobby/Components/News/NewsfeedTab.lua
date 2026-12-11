local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local Event = React.Event

return function(props)
	local v = props.SelectedVersion == props.Version
	local v2 = {}
	v2.Size = UDim2.new(0, 80, 0, 25)
	v2.AutomaticSize = Enum.AutomaticSize.Y
	v2.BackgroundTransparency = 0.5
	v2.LayoutOrder = props.LayoutOrder
	v2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	v2.BorderSizePixel = 0
	v2.Text = props.Version
	v2.TextSize = 18
	local textColor

	if v then
		textColor = Color3.fromRGB(255, 255, 255)
	else
		textColor = Color3.fromRGB(147, 147, 147)
	end

	v2.TextColor3 = textColor

	v2.FontFace = Font.fromEnum(Enum.Font.SourceSansBold)
	v2.TextStrokeTransparency = 0.5
	v2.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

	v2[Event.Activated] = function()
		if props.OnActivated then
			props.OnActivated()
		end
	end

	return createElement("TextButton", v2, {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		banner = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(1, 0, 0, 18),
			ZIndex = 2,
			BackgroundTransparency = 1,
			Text = "New!",
			TextSize = 17,
			Visible = props.IsNew,
			TextColor3 = Color3.fromRGB(255, 255, 0),
			FontFace = Font.fromEnum(Enum.Font.SourceSansBold),
			TextStrokeTransparency = 0.4,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		})
	})
end