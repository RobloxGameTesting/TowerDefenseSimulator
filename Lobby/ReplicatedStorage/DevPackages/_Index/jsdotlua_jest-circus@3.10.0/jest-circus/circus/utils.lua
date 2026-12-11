local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error

local promise = require(script.Parent.Parent.Parent:WaitForChild("promise"))

local makeTestResults
local getTestID
local _getError
local getErrorStack
local invariant

local luauregexp = require(script.Parent.Parent.Parent:WaitForChild("luau-regexp"))

local function separateMessageFromStack(message: string)
	if not message then
		return { message = "", stack = "" }
	end

	local v = luauregexp("^(\\s*.*:\\d+)?(: )?(.*)$"):exec(message)
	local stack

	if v then
		message = v[4]
		stack = v[2]
	else
		stack = ""
	end

	return { message = message, stack = stack }
end

local Utils = {}

local jestrobloxshared = require(script.Parent.Parent.Parent:WaitForChild("jest-roblox-shared"))
local dedent = jestrobloxshared.dedent

require(script.Parent.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent.Parent:WaitForChild("jest-util"))
local errorWithStack = jestutil.ErrorWithStack
local convertDescriptorToString = jestutil.convertDescriptorToString
local formatTime = jestutil.formatTime
local prettyformat = require(script.Parent.Parent.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local state_ = require(script.Parent:WaitForChild("state_"))
local ROOT_DESCRIBE_BLOCK_NAME = state_.ROOT_DESCRIBE_BLOCK_NAME
local getState = state_.getState

local function takesDoneCallback(p): boolean
	return debug.info(p, "a") > 1
end

local function isGeneratorFunction(_): boolean
	return false
end

function Utils.makeDescribe(p, parent, mode)
	if parent ~= nil and not boolean.toJSBoolean(mode) then
		mode = parent.mode
	end

	return {
		type = "describeBlock",
		children = {},
		hooks = {},
		mode = mode,
		name = convertDescriptorToString(p),
		parent = parent,
		tests = {}
	}
end

function Utils.makeTest(fn, mode, p, parent, timeout: number?, asyncError, failing: boolean)
	return {
		type = "test",
		asyncError = asyncError,
		duration = nil,
		errors = {},
		failing = failing,
		fn = fn,
		invocations = 0,
		mode = mode,
		name = convertDescriptorToString(p),
		parent = parent,
		retryReasons = {},
		seenDone = false,
		startedAt = nil,
		status = nil,
		timeout = timeout
	}
end

local function hasEnabledTest(p)
	local state = getState()
	local hasFocusedTests = state.hasFocusedTests
	local testNamePattern = state.testNamePattern
	return array.some(p.children, function(p2)
		if p2.type == "describeBlock" then
			return (hasEnabledTest(p2))
		end

		return p2.mode ~= "skip"
			and (not hasFocusedTests or p2.mode == "only")
			and (not testNamePattern or testNamePattern:test(getTestID(p2)))
			and true
			or false
	end)
end

function Utils.getAllHooksForDescribe(p)
	local allHooksForDescribe = { afterAll = {}, beforeAll = {} }
	local state = getState()
	local hasFocusedTests = state.hasFocusedTests
	local testNamePattern = state.testNamePattern

	if not array.some(p.children, function(p2)
		if p2.type == "describeBlock" then
			return (hasEnabledTest(p2))
		end

		return p2.mode ~= "skip"
			and (not hasFocusedTests or p2.mode == "only")
			and (not testNamePattern or testNamePattern:test(getTestID(p2)))
			and true
			or false
	end) then
		return allHooksForDescribe
	end

	for _, hook in ipairs(p.hooks) do
		if hook.type == "beforeAll" then
			table.insert(allHooksForDescribe.beforeAll, hook)
		elseif hook.type == "afterAll" then
			table.insert(allHooksForDescribe.afterAll, hook)
		end
	end

	return allHooksForDescribe
end

function Utils.getEachHooksForTest(p)
	local parent = p.parent
	local eachHooksForTest = { afterEach = {}, beforeEach = {} }

	while true do
		local hooks = {}

		for _, hook in ipairs(parent.hooks) do
			if hook.type == "beforeEach" then
				table.insert(hooks, hook)
			elseif hook.type == "afterEach" then
				table.insert(eachHooksForTest.afterEach, hook)
			end
		end

		eachHooksForTest.beforeEach = array.concat({}, hooks, eachHooksForTest.beforeEach)

		parent = parent.parent

		if not boolean.toJSBoolean(parent) then
			return eachHooksForTest
		end
	end
end

local function describeBlockHasTests(p)
	return array.some(p.children, function(p2)
		return p2.type == "test" or describeBlockHasTests(p2)
	end)
end

Utils.describeBlockHasTests = describeBlockHasTests

local function _makeTimeoutMessage(timeout: number, isHook: boolean)
	return ("Exceeded timeout of %s for a %s.\nUse jest.setTimeout(newTimeout) to increase the timeout value, if this is a long-running test."):format(
		formatTime(timeout),
		isHook and "hook" or "test"
	)
end

local setTimeout = luaupolyfill.setTimeout
local clearTimeout = luaupolyfill.clearTimeout

local function checkIsError(p)
	return boolean.toJSBoolean(p) and boolean.toJSBoolean(p.message) and boolean.toJSBoolean(p.stack)
end

function Utils:callAsyncCircusFn(p, p2)
	local isHook = p2.isHook
	local timeout = p2.timeout
	local v = nil
	local v2 = false

	local fn = self.fn
	local asyncError = self.asyncError

	return promise.new(function(callback, callback2)
		v = setTimeout(function()
			return callback2(_makeTimeoutMessage(timeout, isHook))
		end, timeout)

		if debug.info(fn, "a") > 1 then
			local v3 = nil
			local function done(p3)
				local v4 = errorWithStack.new(nil, done)

				if v2 or not self.seenDone then
					self.seenDone = true
				else
					v4.message = "Expected done to be called once, but it was called multiple times."

					if boolean.toJSBoolean(p3) then
						v4.message ..= " Reason: " .. format(p3, { maxDepth = 3 })
					end

					callback2(v4)
					error(v4)
				end

				promise.delay(0):andThen(function()
					if v3 ~= nil then
						asyncError.message = dedent(("\n      Test functions cannot both take a 'done' callback and return something. Either use a 'done' callback, or return a promise.\n      Returned value: %s\n      "):format(format(v3, {
							maxDepth = 3
						})))

						return callback2(asyncError)
					end

					local v5 = p3
					local v6

					if
						boolean.toJSBoolean(v5)
						and boolean.toJSBoolean(v5.message)
						and boolean.toJSBoolean(v5.stack)
					then
						v6 = p3
					else
						v6 = v4
						v4.message = ("Failed: %s"):format(format(p3, { maxDepth = 3 }))
					end

					if v2 and boolean.toJSBoolean(p3) then
						v6.message = "Caught error after test environment was torn down\n\n" .. v6.message

						error(v6)
					end

					if boolean.toJSBoolean(p3) then
						return (callback2(v6))
					end

					return (callback())
				end)
			end

			v3 = fn(p, done)
		else
			local result = nil

			if false then
				error("Generator functions are not supported in Lua")
			else
				local success
				success, result = pcall(fn, p)

				if not success then
					callback2(result)
					return
				end
			end

			if typeof(result) == "table" and result ~= nil and typeof(result.andThen) == "function" then
				result:andThen(function()
					return callback()
				end, callback2)
			elseif isHook or result == nil then
				callback()
			else
				callback2((dedent(("\ntest functions can only return Promise or undefined.\n      Returned value: %s\n      "):format(format(result, {
					maxDepth = 3
				})))))
			end
		end
	end):andThen(function()
		v2 = true

		clearTimeout(v)
	end):catch(function(message)
		v2 = true

		clearTimeout(v)

		if typeof(message) == "string" then
			local v3 = separateMessageFromStack(message)
			local v4 = err.new(v3.message)
			v4.__stack = v3.stack
			err.__recalculateStacktrace(v4)
			error(v4)
		end

		error(message)
	end)
end

function Utils.getTestDuration(p)
	local startedAt = p.startedAt

	if typeof(startedAt) == "number" then
		return DateTime.now().UnixTimestampMillis - startedAt
	end

	return nil
end

function Utils.makeRunResult(p, p2)
	return {
		testResults = makeTestResults(p),
		unhandledErrors = array.map(array.map(p2, _getError), getErrorStack)
	}
end

local function makeSingleTestResult(child)
	local _includeTestLocationInResult = getState().includeTestLocationInResult

	local status = child.status
	invariant(status, "Status should be present after tests are run.")
	local v = child
	local v2 = {}

	repeat
		table.insert(v2, 1, v.name)

		v = v.parent
	until v == nil

	local mapped = array.map(child.errors, _getError)

	return {
		duration = child.duration,
		errors = array.map(mapped, getErrorStack),
		errorsDetailed = mapped,
		invocations = child.invocations,
		location = nil,
		retryReasons = array.map(array.map(child.retryReasons, _getError), getErrorStack),
		status = status,
		testPath = array.from(v2)
	}
end

Utils.makeSingleTestResult = makeSingleTestResult

makeTestResults = function(p)
	local joined = {}

	for _, child in ipairs(p.children) do
		if child.type == "describeBlock" then
			joined = array.concat(joined, makeTestResults(child))
		elseif child.type == "test" then
			table.insert(joined, makeSingleTestResult(child))
		end
	end

	return joined
end

getTestID = function(p)
	local v = {}

	repeat
		table.insert(v, 1, p.name)

		p = p.parent
	until p == nil

	table.remove(v, 1)
	return array.join(v, " ")
end

Utils.getTestID = getTestID

_getError = function(list)
	local v, v2

	if array.isArray(list) then
		v = list[1]
		v2 = list[2]
	else
		v2 = err.new()
		v = list
	end

	if v ~= nil and (typeof(v.stack) == "string" or boolean.toJSBoolean(v.message)) then
		return v
	end

	v2.message = ("thrown: %s"):format(format(v, { maxDepth = 3 }))

	return v2
end

getErrorStack = function(p)
	if typeof(p.stack) ~= "string" then
		return p.message
	end

	if string.find(p.stack, p.message, nil, true) then
		return p.stack
	end

	return p.message .. "\n" .. p.stack
end

local function addErrorToEachTestUnderDescribe(child, p, p2)
	for _, child2 in ipairs(child.children) do
		if child2.type == "describeBlock" then
			addErrorToEachTestUnderDescribe(child2, p, p2)
		elseif child2.type == "test" then
			table.insert(child2.errors, { p, p2 })
		end
	end
end
Utils.addErrorToEachTestUnderDescribe = addErrorToEachTestUnderDescribe

invariant = function(status, p: string?)
	if not boolean.toJSBoolean(status) then
		error(err.new(p))
	end
end
Utils.invariant = invariant

function Utils.parseSingleTestResult(data)
	local status

	if data.status == "skip" then
		status = "pending"
	elseif data.status == "todo" then
		status = "todo"
	else
		status = if #data.errors > 0 then "failed" else "passed"
	end

	local filtered = array.filter(data.testPath, function(p): boolean
		return p ~= ROOT_DESCRIBE_BLOCK_NAME
	end)

	local v = table.remove(filtered)

	local singleTestResult = {
		ancestorTitles = filtered,
		duration = data.duration,
		failureDetails = data.errorsDetailed,
		failureMessages = array.from(data.errors),
		fullName = 0,
		invocations = 0,
		location = 0,
		numPassingAsserts = 0,
		retryReasons = 0,
		status = 0,
		title = 0
	}
	local fullName

	if boolean.toJSBoolean(v) then
		fullName = array.join(array.concat(filtered, v), " ")
	else
		fullName = array.join(filtered, " ")
	end

	singleTestResult.fullName = fullName

	singleTestResult.invocations = data.invocations
	singleTestResult.location = data.location

	singleTestResult.retryReasons = array.from(data.retryReasons)
	singleTestResult.status = status
	singleTestResult.title = data.testPath[#data.testPath]
	return singleTestResult
end

return Utils