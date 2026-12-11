local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "vigilante-pyromancer",
	sender = "Gamepass Reward",
	name = "Vigilante Pyromancer",
	cover = 13850421042,
	icon = 13850121921,
	rewards = {
		{ type = "skin", tower = "Pyromancer", skin = "Vigilante" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 193944933)
		end)

		return success and result
	end
})