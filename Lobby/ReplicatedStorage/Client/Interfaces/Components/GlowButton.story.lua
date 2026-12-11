local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowButton = require(script.Parent.GlowButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(GlowButton, {
		Position = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromOffset(150, 35),
		color = Color3.fromRGB(255, 60, 60),
		text = "Skip"
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end