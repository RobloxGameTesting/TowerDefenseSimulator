local v = {}
local Handlers = script:WaitForChild("Handlers")

local function getHandler(childName: string)
	local v2 = v[childName]

	if v2 then
		return v2
	end

	local child = Handlers:FindFirstChild(childName)
	assert(child, "No handler for asset type: " .. childName)

	local module = require(child)
	v[childName] = module
	return module
end

return function(childName, ...)
	local v2 = v[childName]

	if not v2 then
		local child = Handlers:FindFirstChild(childName)
		assert(child, "No handler for asset type: " .. childName)

		v2 = require(child)
		v[childName] = v2
	end

	if v2 then
		return v2(...)
	end
end