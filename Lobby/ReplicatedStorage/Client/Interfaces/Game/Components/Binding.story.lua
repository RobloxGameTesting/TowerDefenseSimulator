local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Binding = require(script.Parent.Binding)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

return function(p)
	local element = createElement(Binding, {
		Size = UDim2.fromOffset(50, 50),
		Position = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0, 0)
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end