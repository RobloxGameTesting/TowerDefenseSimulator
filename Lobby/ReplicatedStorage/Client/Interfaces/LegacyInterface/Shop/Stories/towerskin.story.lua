local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Children = Fusion.Children

Components = script.Parent.Parent.Components
SharedComponents = script.Parent.Parent.Parent.Components

local TowerSkin2 = require(Components.TowerSkin)
TowerSkin = TowerSkin2
local Button2 = require(SharedComponents.Button)
Button = Button2

return function(parent)
	local v = TowerSkin({
		Size = UDim2.fromScale(0.25, 0.8),
		Position = UDim2.fromScale(0, 0),
		AnchorPoint = Vector2.new(0, 0),
		Tower = "SCOUT",
		Skin = "Black Ops",
		Rarity = "Common",
		[Children] = { Button({
				Size = UDim2.fromScale(0.8, 0.12),
				Position = UDim2.fromScale(0.5, 1.02),
				AnchorPoint = Vector2.new(0.5, 0.5)
			}) }
	})

	v.Parent = parent
	return function()
		v:destroy()
	end
end