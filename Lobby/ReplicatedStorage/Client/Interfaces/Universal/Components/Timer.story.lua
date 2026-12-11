local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Timer = require(script.Parent.Timer)

local createElement = React.createElement

return function(p)
	local element = createElement(Timer, { TimeLeft = 518400, TimerTemplate = "Restock in %s" })

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end