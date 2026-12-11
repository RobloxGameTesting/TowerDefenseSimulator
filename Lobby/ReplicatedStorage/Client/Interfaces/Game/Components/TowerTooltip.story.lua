local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TowerTooltip = require(script.Parent.TowerTooltip)
local createElement = React.createElement

return function(p)
	local element = createElement(TowerTooltip, {
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Name = ({ "Scout", "Minigunner", "Commander", "Sniper" })[math.random(1, 4)],
		Level = math.random(1, 5)
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end