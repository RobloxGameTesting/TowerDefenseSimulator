local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Watermark = require(script.Parent.Watermark)

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(createElement(Watermark, { Text = "OnlyTwentyCharacters (123456789)" }), p)

	return function()
		root:unmount()
	end
end