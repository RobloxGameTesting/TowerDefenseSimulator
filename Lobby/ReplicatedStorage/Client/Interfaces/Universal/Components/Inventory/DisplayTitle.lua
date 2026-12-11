local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function DisplayTitle(p)
	return createElement("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Position = UDim2.fromScale(0.1, 0),
		Size = UDim2.fromScale(1, 0.068347),
		Text = p.title,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2
	}, {
		uIStroke = createElement("UIStroke", { Thickness = 2 })
	})
end

return React.memo(DisplayTitle)