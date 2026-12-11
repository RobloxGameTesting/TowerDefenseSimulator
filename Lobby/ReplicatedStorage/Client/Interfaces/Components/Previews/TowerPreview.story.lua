local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TowerPreview = require(script.Parent.TowerPreview)
local createElement = React.createElement

return function(p)
	local element = createElement(TowerPreview, {
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(600, 600),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageTransparency = 0,
		ClipsDescendants = true,
		shadow = false,
		icon = false,
		cameraOffset = CFrame.new(0, 0.2, -1.75),
		tower = "Star Cannon",
		skin = "Default",
		level = 4,
		path = 0
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end