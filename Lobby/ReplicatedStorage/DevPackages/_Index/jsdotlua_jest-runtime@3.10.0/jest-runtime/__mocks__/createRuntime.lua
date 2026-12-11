local promise = require(script.Parent.Parent.Parent:WaitForChild("promise"))

local parentModule = require(script.Parent.Parent)

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

return function(_, p)
	return promise.resolve():andThen(function()
		local v = parentModule.new(p)
		v.__mockRootPath = script.Parent.Parent.__tests__.test_root

		return v
	end)
end