local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Crosshair = require(script.Parent.Crosshair)

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(React.createElement(Crosshair, { spread = 5 }))

	return function()
		root:unmount()
	end
end