local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerCountdown = require(script.Parent.PlayerCountdown)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function Story()
	return React.createElement(PlayerCountdown, {
		Visible = true,
		endTime = tick() + 10
	}, {})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Story))

	return function()
		root:unmount()
	end
end