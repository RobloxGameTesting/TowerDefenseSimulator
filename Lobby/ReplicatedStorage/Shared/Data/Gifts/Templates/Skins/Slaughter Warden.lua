local BadgeService = game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "slaughter-warden",
	sender = "Map Reward",
	name = "Slaughter Warden",
	cover = 11401458801,
	icon = 11417502802,
	rewards = {
		{ type = "skin", tower = "Warden", skin = "Slaughter" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, 2129234540)
		end)

		return success and result
	end
})