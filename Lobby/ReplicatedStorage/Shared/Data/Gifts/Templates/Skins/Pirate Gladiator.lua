local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-gladiator",
	sender = "Gamepass Reward",
	name = "Pirate Gladiator",
	cover = 14318408784,
	icon = 14317920498,
	rewards = {
		{ type = "skin", tower = "Gladiator", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})