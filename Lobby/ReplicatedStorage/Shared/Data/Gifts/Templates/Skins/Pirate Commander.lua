local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-commander",
	sender = "Gamepass Reward",
	name = "Pirate Commander",
	cover = 14318408784,
	icon = 14317921604,
	rewards = {
		{ type = "skin", tower = "Commander", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})