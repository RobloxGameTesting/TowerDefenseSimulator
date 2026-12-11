local BadgeService = game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "null-and-void-tag",
	sender = "Tag Reward",
	name = "Null and Void Tag",
	cover = 80938705941296,
	icon = 138240479196531,
	rewards = {
		{ type = "tag", tag = "NullAndVoid" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, 1142864453046577)
		end)

		return success and result
	end
})