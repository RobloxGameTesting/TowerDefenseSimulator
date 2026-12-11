local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-crook-boss",
	sender = "Gamepass Reward",
	name = "Pirate Crook Boss",
	cover = 14318408784,
	icon = 14317921147,
	rewards = {
		{ type = "skin", tower = "Crook Boss", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})