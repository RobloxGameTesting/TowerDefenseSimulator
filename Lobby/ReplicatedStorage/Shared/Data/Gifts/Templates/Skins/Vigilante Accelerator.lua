local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "vigilante-accelerator",
	sender = "Gamepass Reward",
	name = "Vigilante Accelerator",
	cover = 13850421042,
	icon = 13850120783,
	rewards = {
		{ type = "skin", tower = "Accelerator", skin = "Vigilante" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 193944933)
		end)

		return success and result
	end
})