game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "cowboy",
	sender = "Map Reward",
	name = "Cowboy Tower",
	cover = 11116454415,
	icon = 11122577300,
	rewards = {
		{ type = "tower", tower = "Cowboy" }
	},
	eligible = function(_): boolean
		return false
	end
})