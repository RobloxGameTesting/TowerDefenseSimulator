local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-hunter",
	sender = "Gamepass Reward",
	name = "Pirate Hunter",
	cover = 14318408784,
	icon = 14317920001,
	rewards = {
		{ type = "skin", tower = "Hunter", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})