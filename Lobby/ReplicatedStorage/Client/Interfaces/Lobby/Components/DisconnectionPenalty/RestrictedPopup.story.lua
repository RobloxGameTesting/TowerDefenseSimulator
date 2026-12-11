local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RestrictedPopup = require(script.Parent.RestrictedPopup)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local visible, v = React.useBinding(true)

	local timeLeft = React.useBinding(20)
	return React.createElement(RestrictedPopup, {
		Visible = visible,
		TimeLeft = timeLeft,
		OnClose = function()
			v(false)
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end