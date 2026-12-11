local Components = script.Parent.Parent.Components

local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local Children = Fusion.Children
local value = Fusion.Value

local Navbar2 = require(Components.Navbar)
Navbar = Navbar2

return function(parent)
	local currentPage = value("Home")

	local v = New("Frame")({
		Size = UDim2.fromOffset(1000, 525),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		[Children] = { Navbar({
				Size = UDim2.fromOffset(0, 60),
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				CurrentPage = currentPage,
				Pages = {
					{
						Name = "Home",
						Icon = "rbxassetid://6053791066",
						Size = UDim2.fromOffset(80, 44)
					},
					{ Name = "Skins", Icon = "rbxassetid://6053789775" },
					{ Name = "Gamepasses", Icon = "rbxassetid://6053790285" },
					{ Name = "Credits", Icon = "rbxassetid://6053833680" }
				}
			}) }
	})

	v.Parent = parent

	return function()
		v:Destroy()
	end
end