local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowIconButton = require(script.Parent.GlowIconButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(GlowIconButton, {
		Position = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromOffset(100, 100),
		color = Color3.fromRGB(255, 60, 60),
		icon = 133222778627608,
		iconSize = UDim2.fromScale(0.5, 0.5)
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end