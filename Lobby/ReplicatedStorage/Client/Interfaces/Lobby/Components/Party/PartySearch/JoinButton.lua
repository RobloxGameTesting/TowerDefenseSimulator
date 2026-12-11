local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	return createElement(Button, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -140, 0.5, 16),
		Text = "Join",
		Size = UDim2.fromOffset(160, 40),
		TextStrokeColor = Color3.new(0, 0, 0),
		TextStrokeTransparency = 0,
		Clicked = function()
			if p.onClick then
				p.onClick(p.host)
			end
		end
	})
end