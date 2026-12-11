local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean

local promise = require(script.Parent.Parent.Parent:WaitForChild("promise"))

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local state = require(script.Parent:WaitForChild("state"))
local dispatch = state.dispatch
local getState = state.getState
local types = require(script.Parent:WaitForChild("types"))
local RETRY_TIMES = types.RETRY_TIMES
local utils = require(script.Parent:WaitForChild("utils"))
local callAsyncCircusFn = utils.callAsyncCircusFn
local getAllHooksForDescribe = utils.getAllHooksForDescribe
local getEachHooksForTest = utils.getEachHooksForTest
local getTestID = utils.getTestID
local invariant = utils.invariant
local makeRunResult = utils.makeRunResult

local _runTestsForDescribeBlock
local _runTest
local _callCircusHook
local _callCircusTest

local function run()
	return promise.resolve():andThen(function()
		local rootDescribeBlock = getState().rootDescribeBlock

		dispatch({ name = "run_start" }):expect()
		_runTestsForDescribeBlock(rootDescribeBlock):expect()
		dispatch({ name = "run_finish" }):expect()
		return makeRunResult(getState().rootDescribeBlock, getState().unhandledErrors)
	end)
end

_runTestsForDescribeBlock = function(rootDescribeBlock)
	return promise.resolve():andThen(function()
		dispatch({ describeBlock = rootDescribeBlock, name = "run_describe_start" }):expect()
		local allHooksForDescribe = getAllHooksForDescribe(rootDescribeBlock)
		local beforeAll = allHooksForDescribe.beforeAll
		local afterAll = allHooksForDescribe.afterAll

		local v = rootDescribeBlock.mode == "skip"

		if not v then
			for _, hook in ipairs(beforeAll) do
				_callCircusHook({ describeBlock = rootDescribeBlock, hook = hook }):expect()
			end
		end

		local v2 = tonumber(_G[RETRY_TIMES], 10)
		local v3 = v2 == nil and 0 or v2
		local children = {}

		for _, child in ipairs(rootDescribeBlock.children) do
			if child.type == "describeBlock" then
				_runTestsForDescribeBlock(child):expect()
			elseif child.type == "test" then
				local v4 = #child.errors > 0
				_runTest(child, v):expect()

				if v4 == false and v3 > 0 and #child.errors > 0 then
					table.insert(children, child)
				end
			end
		end

		for _, test in ipairs(children) do
			local v4 = v3

			while v4 > 0 and #test.errors > 0 do
				dispatch({ name = "test_retry", test = test }):expect()

				_runTest(test, v):expect()
				v4 -= 1
			end
		end

		if not v then
			for _, hook in ipairs(afterAll) do
				_callCircusHook({ describeBlock = rootDescribeBlock, hook = hook }):expect()
			end
		end

		dispatch({ describeBlock = rootDescribeBlock, name = "run_describe_finish" }):expect()
	end)
end

_runTest = function(test, flag: boolean)
	return promise.resolve():andThen(function()
		dispatch({ name = "test_start", test = test }):expect()
		local testContext = {}
		local state2 = getState()
		local hasFocusedTests = state2.hasFocusedTests
		local testNamePattern = state2.testNamePattern

		if
			flag
			or test.mode == "skip"
			or hasFocusedTests and test.mode ~= "only"
			or testNamePattern and not testNamePattern:test(getTestID(test))
		then
			dispatch({ name = "test_skip", test = test }):expect()
			return
		end

		if test.mode == "todo" then
			dispatch({ name = "test_todo", test = test }):expect()
			return
		end

		local eachHooksForTest = getEachHooksForTest(test)
		local afterEach = eachHooksForTest.afterEach
		local beforeEach = eachHooksForTest.beforeEach

		for _, hook in ipairs(beforeEach) do
			if #test.errors > 0 then
				break
			end

			_callCircusHook({ hook = hook, test = test, testContext = testContext }):expect()
		end

		_callCircusTest(test, testContext):expect()

		for _, hook in ipairs(afterEach) do
			_callCircusHook({ hook = hook, test = test, testContext = testContext }):expect()
		end

		dispatch({ name = "test_done", test = test }):expect()
	end)
end

_callCircusHook = function(data)
	local hook = data.hook
	local test = data.test
	local describeBlock = data.describeBlock
	local testContext = data.testContext
	return promise.resolve():andThen(function()
		dispatch({ hook = hook, name = "hook_start" }):expect()
		local timeout

		if boolean.toJSBoolean(hook.timeout) and hook.timeout ~= nil then
			timeout = hook.timeout
		else
			timeout = getState().testTimeout
		end

		local success, result = pcall(function()
			callAsyncCircusFn(hook, testContext, { isHook = true, timeout = timeout }):expect()
			dispatch({
				describeBlock = describeBlock,
				hook = hook,
				name = "hook_success",
				test = test
			}):expect()
		end)

		if not success then
			dispatch({
				describeBlock = describeBlock,
				error = result,
				hook = hook,
				name = "hook_failure",
				test = test
			}):expect()
		end
	end)
end

_callCircusTest = function(test, p)
	return promise.resolve():andThen(function()
		dispatch({ name = "test_fn_start", test = test }):expect()
		local timeout = boolean.toJSBoolean(test.timeout) and test.timeout or getState().testTimeout
		invariant(test.fn, "Tests with no 'fn' should have 'mode' set to 'skipped'")

		if #test.errors > 0 then
			return
		end

		local success, result = pcall(function()
			callAsyncCircusFn(test, p, { isHook = false, timeout = timeout }):expect()

			if not test.failing then
				dispatch({ name = "test_fn_success", test = test }):expect()

				return
			end

			test.asyncError.message = "Failing test passed even though it was supposed to fail. Remove `.failing` to remove error."

			dispatch({ error = test.asyncError, name = "test_fn_failure", test = test })
		end)

		if not success then
			if test.failing then
				dispatch({ name = "test_fn_success", test = test })
			else
				dispatch({ error = result, name = "test_fn_failure", test = test }):expect()
			end
		end
	end)
end

return { default = run }