local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-farm",
	sender = "Gamepass Reward",
	name = "Pirate Farm",
	cover = 14318408784,
	icon = 14318430784,
	rewards = {
		{ type = "skin", tower = "Farm", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})