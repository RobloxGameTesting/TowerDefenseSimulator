game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SegmentedButton = require(script.Parent.SegmentedButton)
local createElement = React.createElement
local useState = React.useState

local function Component()
	local values = { "Test1", "Test2", "Test3" }
	local state, setState = useState(values[1])

	return createElement(SegmentedButton, {
		Size = UDim2.fromOffset(88, 48),
		Position = UDim2.fromOffset(50, 50),
		AnchorPoint = Vector2.new(0, 0),
		Selected = state,
		Values = values,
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