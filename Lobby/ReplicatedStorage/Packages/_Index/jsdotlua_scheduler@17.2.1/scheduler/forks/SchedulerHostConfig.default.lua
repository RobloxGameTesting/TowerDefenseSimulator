local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))

local object = luaupolyfill.Object
local Shared = require(script.Parent.Parent.Parent:WaitForChild("shared"))
local console = Shared.console
local errorToString = Shared.errorToString
local describeError = Shared.describeError

local setTimeout = luaupolyfill.setTimeout
local clearTimeout = luaupolyfill.clearTimeout

local v = false
local v2 = nil
local v3 = object.None

local v4 = 15
local v5 = 0

local function shouldYieldToHost(): boolean
	local v6 = os.clock() * 1000

	return v5 <= v6
end

local function forceFrameRate(p)
	if p < 0 or p > 125 then
		console.warn("forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported")
	elseif p > 0 then
		v4 = math.floor(1000 / p)
	else
		v4 = 5
	end
end

local function performWorkUntilDeadline()
	if v2 == nil then
		v = false
	else
		local v6 = os.clock() * 1000

		v5 = v6 + v4

		local function doWork(): nil -- 1 equivalent call inferred from this helper
			if v2(true, v6) then
				task.delay(0, performWorkUntilDeadline)
			else
				v = false
				v2 = nil
			end

			return nil
		end

		local success, result

		if _G.__YOLO__ then
			doWork() -- inferred equivalent call
			success = true
		else
			success, result = xpcall(doWork, describeError)
		end

		if not success then
			task.delay(0, performWorkUntilDeadline)

			error(errorToString(result))
		end
	end
end

local function wrapPerformWorkWithCoroutine(performWorkUntilDeadline2) -- 1 equivalent call inferred from this helper
	local thread = coroutine.create(function()
		while true do
			local success, result = pcall((coroutine.wrap(performWorkUntilDeadline2)))
			coroutine.yield(success, result)
		end
	end)

	return function()
		local _, v6, v7 = coroutine.resume(thread)

		if not v6 then
			error(v7)
		end
	end
end
performWorkUntilDeadline = wrapPerformWorkWithCoroutine(performWorkUntilDeadline) -- inferred equivalent call
local Default = {}

function Default.requestHostCallback(p)
	v2 = p

	if not v then
		v = true

		task.delay(0, performWorkUntilDeadline)
	end
end

function Default.cancelHostCallback()
	v2 = nil
end

function Default.requestHostTimeout(callback, p)
	v3 = setTimeout(function()
		callback(os.clock() * 1000)
	end, p)
end

function Default.cancelHostTimeout()
	clearTimeout(v3)
	v3 = object.None
end

Default.shouldYieldToHost = shouldYieldToHost

function Default.requestPaint() end

function Default.getCurrentTime()
	return os.clock() * 1000
end

Default.forceFrameRate = forceFrameRate
return Default