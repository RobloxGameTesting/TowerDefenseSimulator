local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattlepassButton = require(script.Parent.BattlepassButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(BattlepassButton, {
		Position = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromOffset(200, 50),
		text = "Skip",
		icon = 1197061307
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end