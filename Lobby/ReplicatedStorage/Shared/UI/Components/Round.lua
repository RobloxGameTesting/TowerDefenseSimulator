local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Computed = Fusion.Computed

return function(object, value)
	local v = 10 ^ (value or 0)
	return Computed(function()
		return math.floor(object:get() * v) / v
	end)
end