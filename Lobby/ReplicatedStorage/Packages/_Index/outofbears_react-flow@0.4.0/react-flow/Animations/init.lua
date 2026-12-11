local Symbols = require(script.Symbols)

local Animations = { Spring = require(script.Types.Spring), Tween = require(script.Types.Tween) }

function Animations.fromDefinition(list)
	local item = list[1]
	local item2 = list[2]
	return Animations[Symbols[item]].new(item2)
end

return Animations