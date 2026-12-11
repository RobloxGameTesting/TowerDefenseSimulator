local MarketplaceService = game:GetService("MarketplaceService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "rainbow-tag",
	sender = "Tag Reward",
	name = "Rainbow Tag",
	cover = 13690741683,
	icon = 6053790285,
	rewards = {
		{ type = "tag", tag = "Rainbow" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(p.UserId, 10518590)
		end)

		return success and result
	end
})