local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "leaderboard-tag",
	sender = "Tag Reward",
	name = "Champion Tag",
	cover = 13690741683,
	icon = 18553360651,
	rewards = {
		{ type = "tag", tag = "Champion" }
	},
	eligible = function(instance): boolean
		return instance:GetAttribute("CanClaimLeaderboardTag") == true
	end
})