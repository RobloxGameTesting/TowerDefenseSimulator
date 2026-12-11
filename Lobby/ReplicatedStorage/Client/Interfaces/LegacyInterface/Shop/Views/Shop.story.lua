local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Children = Fusion.Children
local New = Fusion.New

local Shop = require(script.Parent.Shop)

local ViewController2 = require(script.Parent.Parent.Parent.Controllers.ViewController)
ViewController = ViewController2

return function(parent)
	ViewController:init()
	ViewController:setView("Shop")

	local v = New("Frame")({
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		[Children] = { Shop({}) }
	})

	v.Parent = parent
	return function()
		v:destroy()
	end
end