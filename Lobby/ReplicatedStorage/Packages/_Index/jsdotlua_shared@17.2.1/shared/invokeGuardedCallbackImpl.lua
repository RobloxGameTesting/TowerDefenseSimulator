local ErrorHandlingroblox = require(script.Parent:WaitForChild("ErrorHandling.roblox"))
local describeError = ErrorHandlingroblox.describeError

local function invokeGuardedCallbackProd(p, _, callback, p2, ...)
	local result = nil
	local success

	if _G.__YOLO__ then
		success = true

		if p2 == nil then
			callback(...)
		else
			callback(p2, ...)
		end
	elseif p2 == nil then
		success, result = xpcall(callback, describeError, ...)
	else
		success, result = xpcall(callback, describeError, p2, ...)
	end

	if not success then
		p.onError(result)
	end
end

local __DEV__ = _G.__DEV__

return invokeGuardedCallbackProd