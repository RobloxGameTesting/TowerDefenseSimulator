local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Cutscenes = require(script.Parent.Cutscenes)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(Cutscenes, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end