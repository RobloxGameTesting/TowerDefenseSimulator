local _dispatchDescribe

require(script.Parent.Parent:WaitForChild("jest-types"))

local jesteach = require(script.Parent.Parent:WaitForChild("jest-each"))
local bind = jesteach.bind
local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local errorWithStack = jestutil.ErrorWithStack
local convertDescriptorToString = jestutil.convertDescriptorToString
local isPromise = jestutil.isPromise
local state = require(script:WaitForChild("state"))
local dispatchSync = state.dispatchSync
local state2 = require(script:WaitForChild("state"))
local Circus = {}

Circus.setState = state2.setState
Circus.getState = state2.getState
Circus.resetState = state2.resetState
local run = require(script:WaitForChild("run"))
Circus.run = run.default

require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local v = nil
v = setmetatable({}, {
	__call = function(_, p, p2)
		return _dispatchDescribe(p2, p, v)
	end
})

local only = nil
only = setmetatable({}, {
	__call = function(_, p, p2)
		return _dispatchDescribe(p2, p, only, "only")
	end
})

local skip = nil
skip = setmetatable({}, {
	__call = function(_, p, p2)
		return _dispatchDescribe(p2, p, skip, "skip")
	end
})

v.each = bind(v, false)

only.each = bind(only, false)

skip.each = bind(skip, false)

v.only = only
v.skip = skip

local describe = v

_dispatchDescribe = function(callback, blockName, p, mode)
	local asyncError = errorWithStack.new(nil, p)

	if callback == nil then
		asyncError.message = "Missing second argument. It must be a callback function."
		error(asyncError)
	end

	if typeof(callback) ~= "function" then
		asyncError.message = ("Invalid second argument, %s. It must be a callback function."):format(callback)
		error(asyncError)
	end

	local _, result, v2 = xpcall(function()
		blockName = convertDescriptorToString(blockName)
	end, function(p2)
		asyncError.message = p2.message
		error(asyncError)
	end)

	if v2 then
		return result
	end

	dispatchSync({
		asyncError = asyncError,
		blockName = blockName,
		mode = mode,
		name = "start_describe_definition"
	})

	local v3 = callback()

	if isPromise(v3) then
		error(errorWithStack.new(
			"Returning a Promise from \"describe\" is not supported. Tests must be defined synchronously.",
			p
		))
	elseif v3 ~= nil then
		error(errorWithStack.new("A \"describe\" callback must not return a value.", p))
	end

	dispatchSync({ blockName = blockName, mode = mode, name = "finish_describe_definition" })
end

local function _addHook(fn, hookType, callback, timeout: number?)
	local asyncError = errorWithStack.new(nil, callback)

	if typeof(fn) ~= "function" then
		asyncError.message = "Invalid first argument. It must be a callback function."
		error(asyncError)
	end

	dispatchSync({
		asyncError = asyncError,
		fn = fn,
		hookType = hookType,
		name = "add_hook",
		timeout = timeout
	})
end

local function beforeEach(fn, timeout)
	return _addHook(fn, "beforeEach", beforeEach, timeout)
end

local function beforeAll(fn, timeout)
	return _addHook(fn, "beforeAll", beforeAll, timeout)
end

local function afterEach(fn, timeout)
	return _addHook(fn, "afterEach", afterEach, timeout)
end

local function afterAll(fn, timeout)
	return _addHook(fn, "afterAll", afterAll, timeout)
end

local _addTest

local v2 = nil
v2 = setmetatable({}, {
	__call = function(_, p, p2, p3: number?)
		return _addTest(p, nil, p2, v2, p3)
	end
})

local skip2 = nil
skip2 = setmetatable({}, {
	__call = function(_, p, p2, p3: number?)
		return _addTest(p, "skip", p2, skip2, p3)
	end
})

local object = setmetatable({}, {
	__call = function(_, p, p2, p3: number?)
		return _addTest(p, "only", p2, v2.only, p3)
	end
})

function bindFailing(p)
	function failing(p2, p3, p4: number?)
		return _addTest(p2, p, p3, failing, p4, true)
	end

	return failing
end

function v2.todo(value, ...)
	if #{ ... } > 0 or typeof(value) ~= "string" then
		error(errorWithStack.new("Todo must be called with only a description.", v2.todo))
	end

	return _addTest(value, "todo", function() end, v2.todo)
end

_addTest = function(testName, mode, fn, callback, timeout: number?, failing: boolean?)
	local asyncError = errorWithStack.new(nil, callback)
	local flag = false

	local _, result, v3 = xpcall(function()
		testName = convertDescriptorToString(testName)
	end, function(p)
		asyncError.message = p.message
		flag = true
	end)

	if v3 then
		return result
	end

	if flag then
		error(asyncError)
	end

	if fn == nil then
		asyncError.message = "Missing second argument. It must be a callback function. Perhaps you want to use `test.todo` for a test placeholder."

		error(asyncError)
	end

	if typeof(fn) ~= "function" then
		asyncError.message = ("Invalid second argument, %s. It must be a callback function."):format((tostring(fn)))
		error(asyncError)
	end

	local v4 = {
		asyncError = asyncError,
		fn = fn,
		failing = nil,
		mode = nil,
		name = "add_test",
		testName = nil,
		timeout = nil
	}

	if failing == nil then
		failing = false
	end

	v4.failing = failing
	v4.mode = mode

	v4.testName = testName
	v4.timeout = timeout
	return dispatchSync(v4)
end

v2.each = bind(v2)
object.each = bind(object)
skip2.each = bind(skip2)

object.failing = bindFailing("only")
skip2.failing = bindFailing("skip")

v2.failing = bindFailing()
v2.only = object
v2.skip = skip2
local v3 = v2

Circus.afterAll = afterAll
Circus.afterEach = afterEach
Circus.beforeAll = beforeAll
Circus.beforeEach = beforeEach
Circus.describe = describe
Circus.it = v3
Circus.test = v3
Circus.default = {
	afterAll = afterAll,
	afterEach = afterEach,
	beforeAll = beforeAll,
	beforeEach = beforeEach,
	describe = describe,
	it = v3,
	test = v3
}

return Circus