local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local TowerSelectionAmount = require(script.Parent.TowerSelectionAmount)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement

local function story()
	local state, setState = React.useState(0)

	React.useEffect(function()
		for i = 1, 5 do
			task.delay(i * 0.5, function()
				setState(i)
			end)
		end
	end, {})

	return createElement(TowerSelectionAmount, {
		amount = 5,
		selected = state,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.2, 0.023)
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end