game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "warden",
	sender = "Map Reward",
	name = "Warden Tower",
	cover = 11401458801,
	icon = 11401184517,
	rewards = {
		{ type = "tower", tower = "Warden" }
	},
	eligible = function(_) end
})