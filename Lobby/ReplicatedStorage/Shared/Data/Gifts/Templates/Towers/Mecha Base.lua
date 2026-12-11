local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local Types = require(script.Parent.Parent.Parent.Types)

return Types({
	id = "staff:mecha-base-3",
	sender = "Exclusive Gift",
	name = "Mecha Base",
	cover = 7207459146,
	icon = 6883292239,
	rewards = {
		{ type = "tower", tower = "Mecha Base" }
	},
	eligible = function(object)
		return SharedGameConstants.WM_MECHA_WHITELIST[object.UserId] or object:GetRankInGroup(4914494) >= 10
	end
})