local BadgeService = game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "badlands-cowboy",
	sender = "Map Reward",
	name = "Badlands Cowboy",
	cover = 11116454415,
	icon = 11122525473,
	rewards = {
		{ type = "skin", tower = "Cowboy", skin = "Badlands" }
	},
	eligible = function(p)
		local success, result = pcall(function()
			return BadgeService:UserHasBadgeAsync(p.UserId, 2128794398)
		end)

		return success and result
	end
})