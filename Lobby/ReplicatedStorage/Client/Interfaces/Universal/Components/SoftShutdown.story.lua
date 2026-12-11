local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SoftShutdown = require(script.Parent.SoftShutdown)

local createElement = React.createElement

local function Story()
	return React.createElement(SoftShutdown, {}, {})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Story))

	return function()
		root:unmount()
	end
end