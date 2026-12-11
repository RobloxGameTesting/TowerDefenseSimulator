local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HudPlayButton = require(script.Parent.HudPlayButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(HudPlayButton, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end