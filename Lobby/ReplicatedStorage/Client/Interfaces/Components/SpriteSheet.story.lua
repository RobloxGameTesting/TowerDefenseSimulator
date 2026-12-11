local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local SpriteSheet = require(script.Parent.SpriteSheet)
local createElement = React.createElement

local function Component()
	return createElement(SpriteSheet, {
		Size = UDim2.fromOffset(200, 200),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		playing = true,
		sheets = {
			{
				id = 2632484460,
				grid = Vector2.new(6, 9),
				size = Vector2.new(113.67, 113.67),
				max = 50
			}
		}
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end