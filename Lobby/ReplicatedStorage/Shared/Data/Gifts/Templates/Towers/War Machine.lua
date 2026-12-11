local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "staff:war-machine-3",
	sender = "Exclusive Gift",
	name = "War Machine",
	cover = 7207459146,
	icon = 6883317252,
	rewards = {
		{ type = "tower", tower = "War Machine" }
	},
	eligible = function(object)
		return SharedGameConstants.WM_MECHA_WHITELIST[object.UserId] or object:GetRankInGroup(4914494) >= 5
	end
})