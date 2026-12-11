local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function ArcheTitle(p)
	local v

	if p.color then
		if typeof(p.color) == "Color3" then
			v = p.color
		else
			v = p.color.Keypoints[1].Value
		end
	end

	return createElement("TextLabel", {
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.fromScale(0.1, 0.0672858),
		Size = UDim2.fromScale(1, 0.041235),
		Text = p.title,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
		TextColor3 = v or Color3.new(1, 1, 1)
	}, {
		uIStroke = createElement("UIStroke", { Thickness = 2 })
	})
end

return React.memo(ArcheTitle)