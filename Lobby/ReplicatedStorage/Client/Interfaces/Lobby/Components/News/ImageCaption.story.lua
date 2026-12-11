local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(script.Parent.ImageCaption)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(ImageCaption, {
		Text = "Flexing on you",
		Image = 111655722531143,
		Size = UDim2.fromOffset(546, 273),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5)
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end