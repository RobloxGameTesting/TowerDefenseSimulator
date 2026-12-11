local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local Replaceable = {}

Replaceable.__index = Replaceable
function Replaceable.new(object)
	local v = { ["object"] = object, type = getType(object) }

	if v.type ~= "table" then
		error("Type " .. v.type .. " is not supported in Replaceable!")
	end

	setmetatable(v, Replaceable)

	return v
end

function Replaceable.isReplaceable(p, p2): boolean
	local kind = getType(p)
	return kind == getType(p2) and kind == "table"
end

function Replaceable.forEach(p, callback)
	for k, v in pairs(p.object) do
		callback(v, k, p.object)
	end
end

function Replaceable.get(p, p2)
	return p.object[p2]
end

function Replaceable.set(p, p2, p3)
	p.object[p2] = p3
end

return Replaceable