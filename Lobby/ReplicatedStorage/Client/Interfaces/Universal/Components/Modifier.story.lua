local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local Modifier = require(script.Parent.Modifier)
local modifier = Modifier.Modifier
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	local element = createElement(modifier, {
		Name = "Fallen",
		Title = "Fallen",
		Description = "You are a fallen angel. You have a chance to get a special hat.",
		AdditionalText = "x1.2",
		Icon = 6739682029,
		Scale = 1.5,
		Position = UDim2.new(0, 0, 0.5, -120),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1
	})

	React.mount(element, p)

	return function()
		root:unmount()
	end
end