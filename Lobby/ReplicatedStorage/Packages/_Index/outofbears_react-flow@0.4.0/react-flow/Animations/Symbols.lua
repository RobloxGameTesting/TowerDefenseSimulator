local function symbol(p: string)
	local v = {}

	setmetatable(v, { __tostring = `Symbol({p})` })

	return v
end

local spring = {}

setmetatable(spring, { __tostring = "Symbol(Spring)" })
local tween = {}

setmetatable(tween, { __tostring = "Symbol(Tween)" })

return { Spring = spring, Tween = tween, [spring] = "Spring", [tween] = "Tween" }