local BadgeService = game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "elfcamp",
	sender = "Map Reward",
	name = "Elf Camp Tower",
	cover = 11865722165,
	icon = 11865830821,
	rewards = {
		{ type = "tower", tower = "Elf Camp" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, 2129985629)
		end)

		return success and result
	end
})