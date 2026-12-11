local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local _, _ = React.useState(true)

		return createElement(
			parentModule,
			{
				size = UDim2.fromScale(0.2, 0.2),
				position = UDim2.fromScale(0.5, 0.5),
				aspectRatio = 0.904651
			},
			{}
		)
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end