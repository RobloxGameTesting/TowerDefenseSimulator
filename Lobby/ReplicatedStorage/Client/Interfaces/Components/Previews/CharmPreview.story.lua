local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmPreview = require(script.Parent.CharmPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

return function(p)
	local element = createElement(CharmPreview, {
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(600, 600),
		AnchorPoint = Vector2.new(0.5, 0.5),
		name = "Gunslinger",
		flat = true
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end