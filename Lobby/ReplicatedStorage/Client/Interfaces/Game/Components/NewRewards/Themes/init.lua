local Halloween2026 = require(script.Halloween2026)

local v = {}

for _, v2 in { Halloween2026 } do
	for _, gamemode in v2.gamemodes do
		v[gamemode] = v2
	end
end

return {
	get = function(p: string?)
		if p then
			return v[p]
		end

		return nil
	end
}