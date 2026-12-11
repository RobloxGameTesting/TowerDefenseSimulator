local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "prime-raven",
	sender = "Exclusive Gift",
	name = "Prime Raven",
	cover = 11116438103,
	icon = 11123385398,
	rewards = {
		{ type = "skin", tower = "Scout", skin = "Prime Raven" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:PlayerOwnsAsset(p, 10911743463)
		end)

		return success and result
	end
})