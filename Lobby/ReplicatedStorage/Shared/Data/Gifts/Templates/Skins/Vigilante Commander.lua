local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "vigilante-commander",
	sender = "Gamepass Reward",
	name = "Vigilante Commander",
	cover = 13850421042,
	icon = 17507649270,
	rewards = {
		{ type = "skin", tower = "Commander", skin = "Vigilante" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 193944933)
		end)

		return success and result
	end
})