local modulesByName = {}

for _, moduleScript in script:GetChildren() do
	local name = tonumber(moduleScript.Name)
	local module = require(moduleScript)
	modulesByName[name] = module
end

local function proxy(p: string)
	local function index(_, p2: number)
		return (modulesByName[math.floor(p2 / 1000)] or modulesByName[0])[p][p2]
	end

	return (setmetatable({}, { __index = index }))
end

return { Count = 3220, Values = proxy("Values"), Eases = proxy("Eases") }