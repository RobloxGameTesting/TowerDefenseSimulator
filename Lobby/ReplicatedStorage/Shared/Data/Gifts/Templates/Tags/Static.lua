game:GetService("BadgeService")

local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "static-tag",
	sender = "Tag Reward",
	name = "Static Tag",
	cover = 13690741683,
	icon = 6053790285,
	rewards = {
		{ type = "tag", tag = "Static" }
	},
	eligible = function(object)
		local success, result = pcall(function(): boolean
			return object:GetRankInGroup(4914494) >= 251
		end)

		return success and result
	end
})