local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local _ = {
	Bumper = "http://www.roblox.com/asset/?id=4833778049",
	PC = "http://www.roblox.com/asset/?id=6362342133",
	Console = "http://www.roblox.com/asset/?id=4833777853",
	DoubleTap = "http://www.roblox.com/asset/?id=4833808674",
	LMB = "http://www.roblox.com/asset/?id=6429468581",
	RMB = "http://www.roblox.com/asset/?id=6429468711"
}

local Keybind = require(script.Parent.Keybind)

local createElement = React.createElement

local function render()
	local children = {}

	for k, v in {
		Rotate = { Key = Enum.KeyCode.R, ActionText = "Rotate", Layout = 1, ScaleMultiplier = 0.6 },
		Place = {
			Key = Enum.KeyCode.ButtonL1,
			ActionText = "Place",
			Layout = 2,
			ScaleMultiplier = 0.6,
			ForceConsole = true
		},
		e = {
			Key = Enum.KeyCode.ButtonB,
			ActionText = "Back",
			Layout = 2,
			ScaleMultiplier = 0.6,
			ForceConsole = true,
			Icon = "http://www.roblox.com/asset/?id=6429468711",
			IconSize = 1.25
		},
		ojk = {
			Key = Enum.KeyCode.F,
			ActionText = "Hi :D",
			Layout = 3,
			ScaleMultiplier = 0.6,
			ForceConsole = true,
			Icon = "http://www.roblox.com/asset/?id=6429468581",
			IconSize = 1.25
		}
	} do
		children[k] = createElement(Keybind, v)
	end

	return createElement(
		"Frame",
		{
			Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5)
		},
		{
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom
			})
		},
		children
	)
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(createElement(render, {}))

	return function()
		root:unmount()
	end
end