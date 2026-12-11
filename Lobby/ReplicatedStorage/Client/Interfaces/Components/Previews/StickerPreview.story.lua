local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local StickerPreview = require(script.Parent.StickerPreview)
local createElement = React.createElement

return function(p)
	local element = createElement(StickerPreview, {
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(600, 600),
		AnchorPoint = Vector2.new(0.5, 0.5),
		name = "GG"
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end