game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "cookie-scout",
	sender = "Exclusive Gift",
	name = "Cookie Scout",
	cover = 11865722165,
	icon = 11873201542,
	rewards = {
		{ type = "skin", tower = "Scout", skin = "Cookie" }
	},
	eligible = function(_): boolean
		return false
	end
})