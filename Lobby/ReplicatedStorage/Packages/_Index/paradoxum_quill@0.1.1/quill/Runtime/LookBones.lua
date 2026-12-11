require(script.Parent.Parent.Types)

local v = {}
local LookBones = {}

function LookBones.register(p: string, p2)
	v[p] = p2
end

function LookBones.get(p: string)
	return v[p]
end

return LookBones