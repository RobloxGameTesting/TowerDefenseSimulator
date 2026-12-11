local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Setting = require(script.Parent.Setting)
local createElement = React.createElement

local function Component()
	return createElement(Setting, {
		Size = UDim2.fromOffset(400, 80),
		Position = UDim2.fromOffset(50, 50),
		AnchorPoint = Vector2.new(0, 0),
		Icon = 11857757188,
		Title = "Music Volume",
		Description = "Adjust how loud in-game music plays"
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end