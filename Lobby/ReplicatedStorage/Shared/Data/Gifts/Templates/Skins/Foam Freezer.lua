local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "foam-freezer",
	sender = "Exclusive Gift",
	name = "Foam Freezer",
	cover = 11122113309,
	icon = 11122112129,
	rewards = {
		{ type = "skin", tower = "Freezer", skin = "Foam" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:PlayerOwnsAsset(p, 8072333951)
		end)

		return success and result
	end
})