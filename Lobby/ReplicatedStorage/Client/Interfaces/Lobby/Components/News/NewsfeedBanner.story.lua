local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewsfeedBanner = require(script.Parent.NewsfeedBanner)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(NewsfeedBanner, {
		Size = UDim2.new(0.5, 0, 0, 125),
		Position = UDim2.fromScale(0.5, 0.1),
		AnchorPoint = Vector2.new(0.5, 0),
		Version = "v1.36.0",
		ImageId = 107789968183999,
		Title = "🎃 Halloween Countdown 🎃"
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end