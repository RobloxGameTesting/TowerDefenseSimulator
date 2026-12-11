local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RichText = require(ReplicatedStorage.Client.Interfaces.Components.RichText)

local createElement = React.createElement

local function GlitchEventText(p)
	return createElement(
		"Frame",
		{
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		},
		{
			GlitchEventText = createElement(RichText, {
				Size = UDim2.new(1, 0, 0, 50),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Text = `<staticglitch>{p.text}</staticglitch>`
			})
		}
	)
end

return React.memo(GlitchEventText)