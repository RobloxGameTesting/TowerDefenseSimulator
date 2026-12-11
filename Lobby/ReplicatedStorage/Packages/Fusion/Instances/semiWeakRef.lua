local parent = script.Parent.Parent
require(parent.PubTypes)
local isAccessible = require(parent.Instances.isAccessible)

local v = { __mode = "v" }
local v2 = { __mode = "" }

local v3 = {}
setmetatable(v3, { __mode = "k" })

local function semiWeakRef_impl(instance)
	if instance == nil then
		return { type = "SemiWeakRef", instance = nil }
	end

	if v3[instance] then
		return v3[instance]
	end

	local v4 = { type = "SemiWeakRef", instance = instance }

	v3[instance] = v4

	local function updateStrength()
		if v4.instance ~= nil then
			local v5 = if isAccessible(v4.instance) then v2 else v
			setmetatable(v4, v5)
		end
	end

	v4.instance.AncestryChanged:Connect(updateStrength)
	task.defer(updateStrength)

	return v4
end

return semiWeakRef_impl