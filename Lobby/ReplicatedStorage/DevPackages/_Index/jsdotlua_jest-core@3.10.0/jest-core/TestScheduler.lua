local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object
local set = luaupolyfill.Set
local weakMap = luaupolyfill.WeakMap

local promise = require(script.Parent.Parent:WaitForChild("promise"))

local TestScheduler = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local exit = jestrobloxshared.nodeUtils.exit
local jestreporters = require(script.Parent.Parent:WaitForChild("jest-reporters"))

local defaultReporter = jestreporters.DefaultReporter

local summaryReporter = jestreporters.SummaryReporter
local verboseReporter = jestreporters.VerboseReporter
local jesttestresult = require(script.Parent.Parent:WaitForChild("jest-test-result"))

local addResult = jesttestresult.addResult
local buildFailureTestResult = jesttestresult.buildFailureTestResult
local makeEmptyAggregatedTestResult = jesttestresult.makeEmptyAggregatedTestResult

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestmessageutil = require(script.Parent.Parent:WaitForChild("jest-message-util"))
local formatExecError = jestmessageutil.formatExecError
require(script.Parent.Parent:WaitForChild("jest-runner"))

require(script.Parent.Parent:WaitForChild("jest-runtime"))

local ReporterDispatcher = require(script.Parent:WaitForChild("ReporterDispatcher"))
local default = ReporterDispatcher.default

require(script.Parent:WaitForChild("TestWatcher"))

local testSchedulerHelper = require(script.Parent:WaitForChild("testSchedulerHelper"))
local shouldRunInBand = testSchedulerHelper.shouldRunInBand

require(script.Parent:WaitForChild("types"))

local class = nil
local invariant
local createAggregatedResults
local getEstimatedTime

function TestScheduler.createTestScheduler(p, p2)
	return promise.resolve():andThen(function()
		local v = class.new(p, p2)
		v:_setupReporters():expect()
		return v
	end)
end

class = {}
class.__index = class

function class.new(globalConfig, context)
	local self = setmetatable({}, class)
	self._context = context
	self._dispatcher = default.new()
	self._globalConfig = globalConfig
	return self
end

function class:addReporter(p)
	self._dispatcher:register(p)
end

function class:removeReporter(callback)
	self._dispatcher:unregister(callback)
end

function class:scheduleTests(list, object2)
	return promise.resolve():andThen(function()
		local onFailure

		local function fn(...)
			return self._dispatcher:onTestFileStart(...)
		end

		local durations = {}
		local v = set.new()
		array.forEach(list, function(p)
			v:add(p.context)

			local duration = p.duration or 0

			if duration > 0 then
				table.insert(durations, duration)
			end
		end)

		local v2 = createAggregatedResults(#list)
		local estimatedTime = math.ceil(getEstimatedTime(durations, self._globalConfig.maxWorkers) / 1000)

		local v3 = shouldRunInBand(list, durations, self._globalConfig)

		local function onResult(p, p2)
			return promise.resolve():andThen(function()
				if object2:isInterrupted() then
					return promise.resolve()
				end

				if #p2.testResults == 0 then
					return onFailure(p, {
						message = "Your test suite must contain at least one test.",
						stack = err.new("Your test suite must contain at least one test.").stack
					})
				end

				if boolean.toJSBoolean(p2.leaks) then
					local message = ("%sYour test suite is leaking memory. Please ensure all references are cleaned.\n"):format((tostring(chalk.red:bold("EXPERIMENTAL FEATURE!\n")))) .. "\nThere is a number of things that can leak memory:\n  - Async operations that have not finished (e.g. fs.readFile).\n  - Timers not properly mocked (e.g. setInterval, setTimeout).\n  - Keeping references to the global scope."

					return onFailure(p, { message = message, stack = err.new(message).stack })
				end

				addResult(v2, p2)
				self._dispatcher:onTestFileResult(p, p2, v2):expect()
				return self:_bailIfNeeded(v, v2, object2)
			end)
		end

		onFailure = function(p, p2)
			return promise.resolve():andThen(function()
				if object2:isInterrupted() then
					return
				end

				local failureTestResult = buildFailureTestResult(p.path, p2)
				failureTestResult.failureMessage = formatExecError(
					failureTestResult.testExecError,
					p.context.config,
					self._globalConfig,
					p.path
				)

				addResult(v2, failureTestResult)
				self._dispatcher:onTestFileResult(p, failureTestResult, v2):expect()
			end)
		end

		local function updateSnapshotState()
			return promise.resolve():andThen(function()
				local expect = promise.all(array.map(array.from(v), function(p)
					return promise.resolve():andThen(function()
						return { p }
					end)
				end)):expect()

				array.forEach(expect, function(_)
					local v4 = { filesRemoved = 0, filesRemovedList = {} }

					v2.snapshot.filesRemoved += v4.filesRemoved
					v2.snapshot.filesRemovedList = array.concat(
						v2.snapshot.filesRemovedList == nil and {} or v2.snapshot.filesRemovedList,
						v4.filesRemovedList
					)
				end)
				local didUpdate = self._globalConfig.updateSnapshot == "all"
				v2.snapshot.didUpdate = didUpdate
				v2.snapshot.failure = not didUpdate
					and (v2.snapshot.unchecked > 0 or v2.snapshot.unmatched > 0 or v2.snapshot.filesRemoved > 0)
			end)
		end

		self._dispatcher:onRunStart(v2, {
			estimatedTime = estimatedTime,
			showStatus = not boolean.toJSBoolean(v3)
		}):expect()

		local defaultsByRunner = {}
		local v4 = weakMap.new()
		local v5 = array.from(v)
		local mapped = array.map(v5, promise.promisify(function(p)
			local config = p.config

			if not boolean.toJSBoolean(defaultsByRunner[config.runner]) then
				local jestrunner = require(script.Parent.Parent:WaitForChild("jest-runner"))
				local default2 = jestrunner.default.new(self._globalConfig, {
					changedFiles = self._context.changedFiles,
					sourcesRelatedToTestsInChangedFiles = self._context.sourcesRelatedToTestsInChangedFiles
				})

				defaultsByRunner[config.runner] = default2
				v4:set(default2, p)
			end
		end))

		promise.all(mapped):expect()

		local partitionTests = self:_partitionTests(defaultsByRunner, list)

		if partitionTests ~= nil then
			local success, result = pcall(function()
				for _, v6 in object.keys(defaultsByRunner) do
					local v7 = defaultsByRunner[v6]
					local context = v4:get(v7)

					invariant(context)

					local partitionTest = partitionTests[v6]

					local v8 = {
						serial = v3 or boolean.toJSBoolean(v7.isSerial)
					}

					if v7.__PRIVATE_UNSTABLE_API_supportsEventEmitters__ then
						local function onFileStart(list2)
							return fn(list2[1])
						end

						local function onFileSuccess(list2)
							local v9, v10 = table.unpack(list2, 1, 2)
							return onResult(v9, v10)
						end

						local function onFileFailure(list2)
							local v9, v10 = table.unpack(list2, 1, 2)
							return onFailure(v9, v10)
						end

						local function onCaseResult(list2)
							local Script, v9 = table.unpack(list2, 1, 2)
							local v10 = { context = context, path = Script.Name, script = Script }

							self._dispatcher:onTestCaseResult(v10, v9)
						end

						local v9 = {
							v7:on("test-file-start", onFileStart),
							v7:on("test-file-success", onFileSuccess),
							v7:on("test-file-failure", onFileFailure),
							v7:on("test-case-result", onCaseResult)
						}

						v7:runTests(partitionTest, object2, nil, nil, nil, v8):expect()

						for _, v10 in v9 do
							v10()
						end
					else
						v7:runTests(partitionTest, object2, fn, onResult, onFailure, v8):expect()
					end

					v7:cleanup()
				end
			end)

			if not (success or object2:isInterrupted()) then
				error(result)
			end
		end

		updateSnapshotState():expect()
		v2.wasInterrupted = object2:isInterrupted()
		self._dispatcher:onRunComplete(v, v2):expect()
		local v6

		if v2.numFailedTests == 0 then
			v6 = v2.numRuntimeErrorTestSuites == 0
		else
			v6 = false
		end

		local errors = self._dispatcher:hasErrors()

		v2.success = not v6 or v2.snapshot.failure or errors

		return v2
	end)
end

function class:_partitionTests(p, list)
	if #object.keys(p) > 1 then
		return array.reduce(list, function(p2, p3)
			local runner = p3.context.config.runner

			if not boolean.toJSBoolean(p2[runner]) then
				p2[runner] = {}
			end

			table.insert(p2[runner], p3)
			return p2
		end, {})
	end

	if not (#list > 0) or list[1] == nil then
		return nil
	end

	return object.assign({}, { [list[1].context.config.runner] = list })
end

function class:_shouldAddDefaultReporters(p)
	return p == nil or boolean.toJSBoolean(array.find(p, function(p2): boolean
		return self:_getReporterProps(p2).path == "default"
	end))
end

function class:_setupReporters()
	return promise.resolve():andThen(function()
		if self:_shouldAddDefaultReporters(nil) then
			self:_setupDefaultReporters(false)
		end
	end)
end

function class:_setupDefaultReporters(_: boolean)
	local v

	if self._globalConfig.verbose then
		v = verboseReporter.new(self._globalConfig)
	else
		v = defaultReporter.new(self._globalConfig)
	end

	self:addReporter(v)

	self:addReporter(summaryReporter.new(self._globalConfig))
end

function class:_getReporterProps(path)
	if typeof(path) == "string" then
		return { options = self._options, path = path }
	end

	if array.isArray(path) then
		local path2 = path[1]
		return { options = path[2], path = path2 }
	end

	error(err.new("Reporter should be either a string or an array"))
end

function class:_bailIfNeeded(p, p2, object2)
	return promise.resolve():andThen(function()
		if self._globalConfig.bail ~= 0 and p2.numFailedTests >= self._globalConfig.bail then
			if object2:isWatchMode() then
				object2:setState({ interrupted = true }):expect()
				return
			end

			local v, v2 = self._dispatcher:onRunComplete(p, p2):await()

			exit(self._globalConfig.testFailureExitCode)

			if not v then
				error(v2)
			end
		end
	end)
end

invariant = function(p, p2: string?)
	if not boolean.toJSBoolean(p) then
		error(err.new(p2))
	end
end

createAggregatedResults = function(numTotalTestSuites: number)
	local emptyAggregatedTestResult = makeEmptyAggregatedTestResult()
	emptyAggregatedTestResult.numTotalTestSuites = numTotalTestSuites
	emptyAggregatedTestResult.startTime = DateTime.now().UnixTimestampMillis
	emptyAggregatedTestResult.success = false
	return emptyAggregatedTestResult
end

getEstimatedTime = function(durations, maxWorkers: number)
	if #durations == 0 then
		return 0
	end

	local v = math.max(table.unpack(durations))

	if #durations <= maxWorkers then
		return v
	end

	return (math.max(array.reduce(durations, function(p: number, p2)
		return p + p2
	end) / maxWorkers, v))
end

return TestScheduler