local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement(Button, {
		Color = props.imageColor3,
		Clicked = function()
			if props.onClick then
				props.onClick()
			end
		end,
		Icon = props.image,
		Text = props.text,
		TextScaled = true,
		TextStrokeColor = Color3.new(0, 0, 0),
		TextStrokeTransparency = 0,
		Size = UDim2.fromOffset(57, 57),
		Position = UDim2.fromScale(0.284, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		LayoutOrder = props.layoutOrder or 1,
		IconScale = 0.56,
		TextStrokeThickness = 2.5
	})
end