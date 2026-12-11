local useCache = require(script.Parent.useCache)

return function(p: string)
	return useCache(`Sandbox.Unlocks.{p}`, {})
end