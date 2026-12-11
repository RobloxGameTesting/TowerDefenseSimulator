local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local reactCurrentBatchConfig = Shared.ReactSharedInternals.ReactCurrentBatchConfig

return {
	NoTransition = 0,
	requestCurrentTransition = function()
		return reactCurrentBatchConfig.transition
	end
}