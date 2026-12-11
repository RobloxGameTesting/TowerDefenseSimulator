local BadgeService = game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "hexscaped-tag",
	sender = "Tag Reward",
	name = "Hexscaped Tag",
	cover = 79515767807016,
	icon = 84057604550894,
	rewards = {
		{ type = "tag", tag = "Hexscaped" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, 1619512511715482)
		end)

		return success and result
	end
})