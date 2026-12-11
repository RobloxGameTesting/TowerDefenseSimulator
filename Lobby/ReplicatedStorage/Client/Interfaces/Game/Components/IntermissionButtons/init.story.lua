local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local element = createElement(parentModule, {
		Size = UDim2.fromOffset(600, 100),
		Position = UDim2.new(0.5, 0, 0, 693),
		AnchorPoint = Vector2.new(0.5, 1)
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end