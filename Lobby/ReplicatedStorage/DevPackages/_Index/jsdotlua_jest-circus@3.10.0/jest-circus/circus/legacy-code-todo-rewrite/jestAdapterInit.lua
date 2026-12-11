local luaupolyfill = require(script.Parent.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local object = luaupolyfill.Object

local promise = require(script.Parent.Parent.Parent.Parent:WaitForChild("promise"))

local JestAdapterInit = {}

local throat = require(script.Parent.Parent.Parent.Parent:WaitForChild("throat"))
local default = throat.default

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-environment"))

local jesttestresult = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-test-result"))

local createEmptyTestResult = jesttestresult.createEmptyTestResult
require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-types"))

local expect = require(script.Parent.Parent.Parent.Parent:WaitForChild("expect"))
local extractExpectedAssertionsErrors = expect.extractExpectedAssertionsErrors
local getState = expect.getState
local setState = expect.setState
local jesteach = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-each"))
local bind = jesteach.bind
local jestmessageutil = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-message-util"))
local formatExecError = jestmessageutil.formatExecError
local formatResultsErrors = jestmessageutil.formatResultsErrors
local jestsnapshot = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-snapshot"))
local snapshotState = jestsnapshot.SnapshotState

local addSerializer = jestsnapshot.addSerializer
local buildSnapshotResolver = jestsnapshot.buildSnapshotResolver
local parentModule = require(script.Parent.Parent)
local default2 = parentModule.default
local run = require(script.Parent.Parent:WaitForChild("run"))
local default3 = run.default
local state = require(script.Parent.Parent:WaitForChild("state"))
local ROOT_DESCRIBE_BLOCK_NAME = state.ROOT_DESCRIBE_BLOCK_NAME
local addEventHandler = state.addEventHandler
local dispatch = state.dispatch
local getState2 = state.getState
local testCaseReportHandler = require(script.Parent.Parent:WaitForChild("testCaseReportHandler"))
local default4 = testCaseReportHandler.default
local utils = require(script.Parent.Parent:WaitForChild("utils"))
local getTestID = utils.getTestID
local jestExpect = require(script.Parent:WaitForChild("jestExpect"))
local default5 = jestExpect.default

local jestrobloxshared = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-roblox-shared"))
local getRelativePath = jestrobloxshared.getRelativePath

local handleSnapshotStateAfterRetry
local eventHandler
local _addExpectedAssertionErrors
local _addSuppressedErrors

function JestAdapterInit.initialize(data)
	local config = data.config
	local environment = data.environment
	local globalConfig = data.globalConfig
	local localRequire = data.localRequire
	local parentProcess = data.parentProcess
	local sendMessageToJest = data.sendMessageToJest
	local setGlobalsForRuntime = data.setGlobalsForRuntime
	local testPath = data.testPath

	return promise.resolve():andThen(function()
		if globalConfig.testTimeout ~= nil and globalConfig.testTimeout > 0 then
			local state2 = getState2()
			state2.testTimeout = globalConfig.testTimeout
		end

		local v = default(globalConfig.maxConcurrency)

		local globals = object.assign({}, default2, {
			fdescribe = default2.describe.only,
			fit = default2.it.only,
			xdescribe = default2.describe.skip,
			xit = default2.it.skip,
			xtest = default2.it.skip
		})

		local test = globals.test

		local test2 = globals.test

		local function concurrent_(p: string, callback, p2: number?)
			local v2 = v(function()
				return callback()
			end)

			v2:catch(function() end)

			globals.test(p, function()
				return v2
			end, p2)
		end
		local object2 = setmetatable({}, {
			__call = function(_, p: string, p2, p3: number?)
				concurrent_(p, p2, p3)
			end
		})

		local function only_(p: string, callback, p2: number?)
			local v2 = v(function()
				return callback()
			end)

			test2.only(p, function()
				return v2
			end, p2)
		end
		local object3 = setmetatable({}, {
			__call = function(_, p: string, p2, p3: number?)
				return only_(p, p2, p3)
			end
		})

		object2.only = object3
		object2.skip = test2.skip

		object2.each = bind(test2, false)
		object2.skip.each = bind(test2.skip, false)
		object3.each = bind(test2.only, false)
		test.concurrent = object2

		addEventHandler(eventHandler)

		if environment.handleTestEvent ~= nil then
			local handleTestEvent = environment.handleTestEvent
			addEventHandler(function(...)
				return handleTestEvent(environment, ...)
			end)
		end

		local runtimeGlobals = object.assign({}, globals, { expect = default5(globalConfig) })
		runtimeGlobals.expectExtended = runtimeGlobals.expect
		setGlobalsForRuntime(runtimeGlobals)

		if config.injectGlobals then
			object.assign(environment.global, runtimeGlobals)
		end

		dispatch({
			name = "setup",
			parentProcess = parentProcess,
			runtimeGlobals = runtimeGlobals,
			testNamePattern = globalConfig.testNamePattern
		}):expect()

		if config.testLocationInResults then
			dispatch({ name = "include_test_location_in_result" }):expect()
		end

		array.forEach(array.reverse(array.concat(config.snapshotSerializers)), function(p)
			return addSerializer(localRequire(p))
		end)

		local expand = globalConfig.expand
		local updateSnapshot = globalConfig.updateSnapshot
		local snapshotPath = buildSnapshotResolver(config, localRequire):expect():resolveSnapshotPath(testPath)

		local snapshotState2 = snapshotState.new(snapshotPath, {
			expand = expand,
			snapshotFormat = config.snapshotFormat,
			updateSnapshot = updateSnapshot
		})

		setState({ snapshotState = snapshotState2, testPath = testPath })

		addEventHandler(handleSnapshotStateAfterRetry(snapshotState2))

		if sendMessageToJest ~= nil then
			addEventHandler(default4(getRelativePath(testPath), sendMessageToJest))
		end

		return { globals = globals, snapshotState = snapshotState2 }
	end)
end

function JestAdapterInit.runAndTransformResultsToJestFormat(data)
	local config = data.config
	local globalConfig = data.globalConfig
	local testPath = data.testPath

	return promise.resolve():andThen(function()
		local expect2 = promise.resolve(default3()):expect()

		local count = 0
		local count2 = 0
		local count3 = 0
		local count4 = 0

		local mapped = array.map(expect2.testResults, function(data2)
			local status

			if data2.status == "skip" then
				status = "pending"
				count3 += 1
			elseif data2.status == "todo" then
				status = "todo"
				count4 += 1
			elseif #data2.errors == 0 then
				status = "passed"
				count2 += 1
			else
				status = "failed"
				count += 1
			end

			local filtered = array.filter(data2.testPath, function(p): boolean
				return p ~= ROOT_DESCRIBE_BLOCK_NAME
			end)

			local v = table.remove(filtered)

			local v2 = {
				ancestorTitles = filtered,
				duration = data2.duration,
				failureDetails = data2.errorsDetailed,
				failureMessages = data2.errors,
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

			v2.fullName = fullName

			v2.invocations = data2.invocations
			v2.location = data2.location

			v2.retryReasons = data2.retryReasons
			v2.status = status
			v2.title = data2.testPath[#data2.testPath]
			return v2
		end)

		local failureMessage = formatResultsErrors(mapped, config, globalConfig, testPath)
		local testExecError

		if #expect2.unhandledErrors ~= 0 then
			testExecError = {
				message = "",
				stack = array.join(expect2.unhandledErrors, "\n")
			}

			failureMessage = (boolean.toJSBoolean(failureMessage) and failureMessage or "") .. "\n\n" .. array.join(array.map(expect2.unhandledErrors, function(p)
				return formatExecError(p, config, globalConfig)
			end), "\n")
		end

		dispatch({ name = "teardown" }):expect()

		return object.assign({}, createEmptyTestResult(), {
			console = object.None,
			displayName = config.displayName,
			failureMessage = failureMessage,
			numFailingTests = count,
			numPassingTests = count2,
			numPendingTests = count3,
			numTodoTests = count4,
			testExecError = testExecError,
			testFilePath = testPath,
			testResults = mapped
		})
	end)
end

handleSnapshotStateAfterRetry = function(object2)
	return function(_, p)
		if p.name == "test_retry" then
			object2:clear()
		end
	end
end

eventHandler = function(_, p)
	return promise.resolve():andThen(function()
		if p.name == "test_start" then
			setState({ currentTestName = getTestID(p.test) })
			return
		end

		if p.name ~= "test_done" then
			return
		end

		_addSuppressedErrors(p.test)
		_addExpectedAssertionErrors(p.test)
	end)
end

_addExpectedAssertionErrors = function(test)
	local v = extractExpectedAssertionsErrors()
	local mapped = array.map(v, function(p)
		return p.error
	end)

	test.errors = array.concat(test.errors, mapped)
end

_addSuppressedErrors = function(test)
	local suppressedErrors = getState().suppressedErrors
	setState({ suppressedErrors = {} })

	if #suppressedErrors ~= 0 then
		test.errors = array.concat(test.errors, suppressedErrors)
	end
end

return JestAdapterInit