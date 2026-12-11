local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "vigilante-gladiator",
	sender = "Gamepass Reward",
	name = "Vigilante Gladiator",
	cover = 13850421042,
	icon = 13850119777,
	rewards = {
		{ type = "skin", tower = "Gladiator", skin = "Vigilante" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 193944933)
		end)

		return success and result
	end
})