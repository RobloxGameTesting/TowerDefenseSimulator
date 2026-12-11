local function resultHandler(thread: thread, flag: boolean, ...)
	if not flag then
		local v = ...
		error(debug.traceback(thread, v), 2)
	end

	if coroutine.status(thread) ~= "dead" then
		error(debug.traceback(thread, "attempt to yield"), 2)
	end

	return ...
end

local function noYield(callback, ...)
	local thread = coroutine.create(callback)

	return resultHandler(thread, coroutine.resume(thread, ...))
end

return noYield