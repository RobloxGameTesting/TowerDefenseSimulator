game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ToggleButton = require(script.Parent.ToggleButton)
local createElement = React.createElement
local useState = React.useState

local function Component()
	local state, setState = useState(false)

	return createElement(ToggleButton, {
		Size = UDim2.fromOffset(100, 80),
		Position = UDim2.fromOffset(50, 50),
		AnchorPoint = Vector2.new(0, 0),
		Enabled = state,
		Clicked = function()
			setState(not state)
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