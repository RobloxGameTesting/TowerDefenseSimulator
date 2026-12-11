local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FakeKickMessage = require(ReplicatedStorage.Client.Interfaces.Components.FakeKickMessage)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

local function render()
	return createElement(FakeKickMessage, {
		kickMessage = "You were kicked from this experience: You are too good\n(Error Code: 267)"
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render))

	return function()
		root:unmount()
	end
end