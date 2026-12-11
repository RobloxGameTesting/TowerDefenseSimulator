local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "pirate-warden",
	sender = "Gamepass Reward",
	name = "Pirate Warden",
	cover = 14318408784,
	icon = 14317918912,
	rewards = {
		{ type = "skin", tower = "Warden", skin = "Pirate" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 224102025)
		end)

		return success and result
	end
})