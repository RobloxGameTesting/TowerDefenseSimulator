local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-mortar",
	sender = "Gamepass Reward",
	name = "Pirate Mortar",
	cover = 14318408784,
	icon = 14317919453,
	rewards = {
		{ type = "skin", tower = "Mortar", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})