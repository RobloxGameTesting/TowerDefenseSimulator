require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local dispatchSync

local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error

local luauregexp = require(script.Parent.Parent.Parent:WaitForChild("luau-regexp"))

local types = require(script.Parent:WaitForChild("types"))
local TEST_TIMEOUT_SYMBOL = types.TEST_TIMEOUT_SYMBOL

local utils = require(script.Parent:WaitForChild("utils"))
local addErrorToEachTestUnderDescribe = utils.addErrorToEachTestUnderDescribe
local describeBlockHasTests = utils.describeBlockHasTests
local getTestDuration = utils.getTestDuration
local invariant = utils.invariant
local makeDescribe = utils.makeDescribe
local makeTest = utils.makeTest

local function eventHandler(_, data, state)
	if data.name == "include_test_location_in_result" then
		state.includeTestLocationInResult = true
	elseif data.name == "hook_start" then
		data.hook.seenDone = false
	elseif data.name == "start_describe_definition" then
		local blockName = data.blockName
		local mode = data.mode

		local currentDescribeBlock = state.currentDescribeBlock
		local currentlyRunningTest = state.currentlyRunningTest

		if currentlyRunningTest ~= nil then
			table.insert(
				currentlyRunningTest.errors,
				err.new(("Cannot nest a describe inside a test. Describe block \"%s\" cannot run because it is nested within \"%s\"."):format(
					blockName,
					currentlyRunningTest.name
				))
			)

			return
		end

		local describe = makeDescribe(blockName, currentDescribeBlock, mode)
		table.insert(currentDescribeBlock.children, describe)
		state.currentDescribeBlock = describe
	elseif data.name == "finish_describe_definition" then
		local currentDescribeBlock = state.currentDescribeBlock
		invariant(currentDescribeBlock, "currentDescribeBlock must be there")

		if not boolean.toJSBoolean(describeBlockHasTests(currentDescribeBlock)) then
			array.forEach(currentDescribeBlock.hooks, function(p)
				p.asyncError.message = ("Invalid: %s() may not be used in a describe block containing no tests."):format(p.type)

				table.insert(state.unhandledErrors, p.asyncError)
			end)
		end

		local v

		if currentDescribeBlock.mode == "only" then
			v = array.some(currentDescribeBlock.children, function(p): boolean
				return p.type == "test" and p.mode == "only"
			end)
		else
			v = false
		end

		if not v then
			array.forEach(currentDescribeBlock.children, function(state2)
				if state2.type == "test" and not boolean.toJSBoolean(state2.mode) then
					state2.mode = currentDescribeBlock.mode
				end
			end)
		end

		if
			not boolean.toJSBoolean(state.hasFocusedTests)
			and currentDescribeBlock.mode ~= "skip"
			and array.some(currentDescribeBlock.children, function(p): boolean
				return p.type == "test" and p.mode == "only"
			end)
		then
			state.hasFocusedTests = true
		end

		if currentDescribeBlock.parent ~= nil then
			state.currentDescribeBlock = currentDescribeBlock.parent
		end
	elseif data.name == "add_hook" then
		local currentDescribeBlock = state.currentDescribeBlock
		local currentlyRunningTest = state.currentlyRunningTest
		local hasStarted = state.hasStarted

		local asyncError = data.asyncError
		local fn = data.fn
		local hookType = data.hookType
		local timeout = data.timeout

		if currentlyRunningTest ~= nil then
			table.insert(
				currentlyRunningTest.errors,
				err.new(("Hooks cannot be defined inside tests. Hook of type \"%s\" is nested within \"%s\"."):format(
					hookType,
					currentlyRunningTest.name
				))
			)
		elseif boolean.toJSBoolean(hasStarted) then
			table.insert(
				state.unhandledErrors,
				err.new("Cannot add a hook after tests have started running. Hooks must be defined synchronously.")
			)
		else
			table.insert(currentDescribeBlock.hooks, {
				asyncError = asyncError,
				fn = fn,
				parent = currentDescribeBlock,
				seenDone = false,
				timeout = timeout,
				type = hookType
			})
		end
	elseif data.name == "add_test" then
		local currentDescribeBlock = state.currentDescribeBlock
		local currentlyRunningTest = state.currentlyRunningTest
		local hasStarted = state.hasStarted

		local asyncError = data.asyncError
		local fn = data.fn
		local mode = data.mode
		local testName = data.testName
		local timeout = data.timeout
		local failing = data.failing

		if currentlyRunningTest ~= nil then
			table.insert(
				currentlyRunningTest.errors,
				err.new(("Tests cannot be nested. Test \"%s\" cannot run because it is nested within \"%s\"."):format(
					testName,
					currentlyRunningTest.name
				))
			)

			return
		end

		if boolean.toJSBoolean(hasStarted) then
			table.insert(
				state.unhandledErrors,
				err.new("Cannot add a test after tests have started running. Tests must be defined synchronously.")
			)

			return
		end

		local test = makeTest(fn, mode, testName, currentDescribeBlock, timeout, asyncError, failing)

		if currentDescribeBlock.mode ~= "skip" and test.mode == "only" then
			state.hasFocusedTests = true
		end

		table.insert(currentDescribeBlock.children, test)
		table.insert(currentDescribeBlock.tests, test)
	elseif data.name == "hook_failure" then
		local test = data.test
		local describeBlock = data.describeBlock
		local err2 = data.error
		local hook = data.hook
		local asyncError = hook.asyncError
		local kind = hook.type

		if kind == "beforeAll" then
			invariant(describeBlock, "always present for `*All` hooks")

			addErrorToEachTestUnderDescribe(describeBlock, err2, asyncError)
		else
			if kind == "afterAll" then
				table.insert(state.unhandledErrors, { err2, asyncError })
				return
			end

			invariant(test, "always present for `*Each` hooks")

			table.insert(test.errors, { err2, asyncError })
		end
	elseif data.name == "test_skip" then
		data.test.status = "skip"
	elseif data.name == "test_todo" then
		data.test.status = "todo"
	elseif data.name == "test_done" then
		data.test.duration = getTestDuration(data.test)
		data.test.status = "done"
		state.currentlyRunningTest = nil
	elseif data.name == "test_start" then
		state.currentlyRunningTest = data.test
		data.test.startedAt = DateTime.now().UnixTimestampMillis
		data.test.invocations += 1
	elseif data.name == "test_fn_start" then
		data.test.seenDone = false
	elseif data.name == "test_fn_failure" then
		local v = { data.error, data.test.asyncError }
		table.insert(data.test.errors, v)
	elseif data.name == "test_retry" then
		data.test.errors = {}
	elseif data.name == "run_start" then
		state.hasStarted = true

		if boolean.toJSBoolean(_G[TEST_TIMEOUT_SYMBOL]) then
			state.testTimeout = _G[TEST_TIMEOUT_SYMBOL]
		end
	else
		if data.name == "run_finish" then
			return
		end

		if data.name == "setup" then
			if boolean.toJSBoolean(data.testNamePattern) then
				state.testNamePattern = luauregexp(data.testNamePattern, "i")
			end
		else
			if data.name == "teardown" then
				return
			end

			if data.name == "error" then
				if state.currentlyRunningTest == nil then
					table.insert(state.unhandledErrors, data.error)
				else
					table.insert(state.currentlyRunningTest.errors, data.error)
				end
			end
		end
	end
end

local luaupolyfill2 = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array2 = luaupolyfill2.Array

local v = {
	listeners = function(self, ...)
		return {}
	end
}

local function uncaught(err2)
	dispatchSync({ error = err2, name = "error" })
end

local Combined = {}
Combined.eventHandler = eventHandler

function Combined.injectGlobalErrorHandlers(object)
	local slice = array2.slice(v:listeners("uncaughtException"))
	local slice2 = array2.slice(v:listeners("unhandledRejection"))
	object:removeAllListeners("uncaughtException")
	object:removeAllListeners("unhandledRejection")
	object:on("uncaughtException", uncaught)
	object:on("unhandledRejection", uncaught)
	return { uncaughtException = slice, unhandledRejection = slice2 }
end

function Combined.restoreGlobalErrorHandlers(object, p)
	object:removeListener("uncaughtException", uncaught)
	object:removeListener("unhandledRejection", uncaught)

	for _, v2 in ipairs(p.uncaughtException) do
		object:on("uncaughtException", v2)
	end

	for _, v2 in ipairs(p.unhandledRejection) do
		object:on("unhandledRejection", v2)
	end
end

require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))

local promise = require(script.Parent.Parent.Parent:WaitForChild("promise"))

local formatNodeAssertErrors = require(script.Parent:WaitForChild("formatNodeAssertErrors"))
local default = formatNodeAssertErrors.default

local types2 = require(script.Parent:WaitForChild("types"))
local STATE_SYM = types2.STATE_SYM
local utils2 = require(script.Parent:WaitForChild("utils"))
local makeDescribe2 = utils2.makeDescribe
local v2 = { eventHandler, default }

local state_ = require(script.Parent:WaitForChild("state_"))
local ROOT_DESCRIBE_BLOCK_NAME = state_.ROOT_DESCRIBE_BLOCK_NAME

Combined.ROOT_DESCRIBE_BLOCK_NAME = ROOT_DESCRIBE_BLOCK_NAME
local function createState()
	local describe = makeDescribe2(ROOT_DESCRIBE_BLOCK_NAME)
	return {
		currentDescribeBlock = describe,
		currentlyRunningTest = nil,
		expand = nil,
		hasFocusedTests = false,
		hasStarted = false,
		includeTestLocationInResult = false,
		parentProcess = nil,
		rootDescribeBlock = describe,
		testNamePattern = nil,
		testTimeout = 5000,
		unhandledErrors = {}
	}
end

local function resetState() -- 1 equivalent call inferred from this helper
	_G[STATE_SYM] = createState()
end
Combined.resetState = resetState
resetState() -- inferred equivalent call
local getState = state_.getState

Combined.getState = getState
function Combined.setState(p)
	_G[STATE_SYM] = p
	return _G[STATE_SYM]
end
function Combined.dispatch(p)
	return promise.resolve():andThen(function()
		for _, v3 in ipairs(v2) do
			local v4 = v3(nil, p, getState())

			if v4 ~= nil then
				v4:expect()
			end
		end
	end)
end
dispatchSync = function(p)
	for _, v3 in ipairs(v2) do
		v3(nil, p, getState())
	end
end
Combined.dispatchSync = dispatchSync
function Combined.addEventHandler(p)
	table.insert(v2, p)
end

return Combined