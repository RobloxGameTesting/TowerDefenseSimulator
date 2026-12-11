local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "discovered-farm",
	sender = "Gamepass Reward",
	name = "Discovered Farm",
	cover = 14318408784,
	icon = 103415189994638,
	rewards = {
		{ type = "skin", tower = "Farm", skin = "Discovered" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 1142100573)
		end)

		return success and result
	end
})