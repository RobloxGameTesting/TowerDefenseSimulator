local promise = require(script.Parent.Parent:WaitForChild("promise"))

local function isPromise(p)
	return promise.is(p)
end

return { default = isPromise }