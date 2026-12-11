local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TimescaleButton = require(script.Parent.TimescaleButton)

return function(p)
	local children = {}

	for k, v in {
		{ state = "locked", speed = 1 },
		{ state = "paused", speed = 0 },
		{ state = "normal", speed = 1 },
		{ state = "fast", speed = 2 }
	} do
		children[k] = React.createElement(TimescaleButton, {
			state = v.state,
			speed = v.speed,
			onClick = function()
				print(`clicked {v.state}`)
			end
		})
	end

	local root = ReactRoblox.createRoot(p)
	root:render(React.createElement(
		"Frame",
		{
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1
		},
		{
			Layout = React.createElement("UIGridLayout", {
				CellPadding = UDim2.new(0, 16, 0, 16),
				CellSize = UDim2.new(0, 52, 0, 52),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			Buttons = React.createElement(React.Fragment, {}, children)
		}
	))

	return function()
		root:unmount()
	end
end