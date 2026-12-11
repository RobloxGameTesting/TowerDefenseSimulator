local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SelectionList = require(script.Parent.SelectionList)
local createElement = React.createElement
local useState = React.useState

local function Component()
	local state, setState = useState("Call To Arms")

	return createElement(SelectionList, {
		Position = UDim2.fromOffset(10, 10),
		Title = "Something something",
		Highlight = { "Automatic" },
		Disabled = { "Mega Brap" },
		Values = { "Automatic", "Call To Arms", "Medic Heal", "Swarmer's Throw", "Mega Brap" },
		Selected = state,
		Clicked = function(p)
			setState(p)
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end