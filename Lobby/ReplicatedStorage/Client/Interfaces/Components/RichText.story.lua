local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local RichText = require(script.Parent.RichText)
local createElement = React.createElement

local function Component()
	return createElement(RichText, {
		Size = UDim2.new(1, 0, 0, 40),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Animated = true,
		Text = "<rainbow>bears</rainbow>. <fallen>of polar variety</fallen>"
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end