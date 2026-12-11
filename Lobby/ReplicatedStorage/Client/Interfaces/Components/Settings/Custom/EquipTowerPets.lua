local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local ToggleButton = require(ReplicatedStorage.Client.Interfaces.Components.ToggleButton)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local clicked = p.Clicked or function(_) end

	local v = useSound("Click")

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 2
		},
		{
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			toggle = createElement(ToggleButton, {
				Enabled = p.Current,
				Clicked = function()
					v()

					clicked(not p.Current)
				end
			})
		}
	)
end