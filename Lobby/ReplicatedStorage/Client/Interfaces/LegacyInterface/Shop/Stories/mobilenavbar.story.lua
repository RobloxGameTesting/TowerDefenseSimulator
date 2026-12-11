local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local value = Fusion.Value

Components = script.Parent.Parent.Components
local MobileNavBar2 = require(Components.MobileNavBar)
MobileNavBar = MobileNavBar2

return function(parent)
	local currentPage = value("Home")
	local v = MobileNavBar({
		CurrentPage = currentPage,
		Pages = {
			{ Name = "Home", Icon = "rbxassetid://6053791066", Size = UDim2.fromOffset(80, 44) },
			{ Name = "Skins", Icon = "rbxassetid://6053789775" },
			{ Name = "Gamepasses", Icon = "rbxassetid://6053790285" },
			{ Name = "Credits", Icon = "rbxassetid://6053833680" }
		}
	})

	v.Parent = parent
	return function()
		v:destroy()
	end
end