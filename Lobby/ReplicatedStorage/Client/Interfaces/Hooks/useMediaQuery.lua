local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local v = {
	small = 640,
	medium = 768,
	large = 1024,
	xlarge = 1280,
	xxlarge = 1536
}

return function(p: string, flag: boolean?)
	local v2 = useViewportSize(flag)

	local v3 = v[p]
	assert(v3, "Invalid query: " .. p)

	if flag then
		return v2:map(function(p2): boolean
			return v3 <= p2.X
		end)
	end

	return v3 <= v2.X
end