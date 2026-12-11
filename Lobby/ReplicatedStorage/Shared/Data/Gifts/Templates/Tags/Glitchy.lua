local BadgeService = game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "glitchy-tag",
	sender = "Tag Reward",
	name = "Glitchy Tag",
	cover = 13690741683,
	icon = 6053790285,
	rewards = {
		{ type = "tag", tag = "Glitchy" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, 2124477833)
		end)

		return success and result
	end
})