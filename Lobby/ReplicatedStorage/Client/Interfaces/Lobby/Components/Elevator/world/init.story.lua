local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(parentModule, {
			Size = UDim2.fromOffset(720, 480),
			map = "Grass Isle",
			timer = 20,
			onMap = print,
			settings = {
				Capacity = 4,
				Intermission = 20,
				Level = 0,
				Type = "Survival",
				Voting = true
			}
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end