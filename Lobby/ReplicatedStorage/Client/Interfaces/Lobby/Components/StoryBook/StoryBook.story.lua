local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

local parentModule = require(script.Parent)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(parentModule, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end