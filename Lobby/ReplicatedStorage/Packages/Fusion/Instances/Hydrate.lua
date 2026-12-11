local parent = script.Parent.Parent
require(parent.PubTypes)
local semiWeakRef = require(parent.Instances.semiWeakRef)
local applyInstanceProps = require(parent.Instances.applyInstanceProps)

local function Hydrate(p)
	return function(p2)
		applyInstanceProps(p2, semiWeakRef(p))
		return p
	end
end

return Hydrate