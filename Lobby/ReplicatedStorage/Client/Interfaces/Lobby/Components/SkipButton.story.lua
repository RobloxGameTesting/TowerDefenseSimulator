local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SkipButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.SkipButton)

local function render()
	return React.createElement(SkipButton, {
		visible = true,
		barColor = Color3.fromRGB(0, 0, 0),
		aspectRatio = 7 / 3,
		zIndex = 999
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end