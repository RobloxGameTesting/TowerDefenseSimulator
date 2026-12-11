local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Unit = require(script.Parent.Unit)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local element = createElement(Unit, { Position = UDim2.fromOffset(20, 20) })

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end