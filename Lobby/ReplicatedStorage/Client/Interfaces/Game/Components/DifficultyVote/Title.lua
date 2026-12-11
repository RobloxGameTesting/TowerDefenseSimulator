local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	return createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = "Vote For a Difficulty",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 32,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 32),
		Visible = p.Visible
	}, {
		uIStroke = createElement("UIStroke", { Thickness = 4, Transparency = 0.5 })
	})
end