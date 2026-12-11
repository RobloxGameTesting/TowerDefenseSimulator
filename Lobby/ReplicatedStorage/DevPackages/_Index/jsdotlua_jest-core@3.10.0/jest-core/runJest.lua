local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object
local set = luaupolyfill.Set
local console = luaupolyfill.console
local boolean = luaupolyfill.Boolean

local promise = require(script.Parent.Parent:WaitForChild("promise"))

local jestconsole = require(script.Parent.Parent:WaitForChild("jest-console"))
local customConsole = jestconsole.CustomConsole
local jesttestresult = require(script.Parent.Parent:WaitForChild("jest-test-result"))

local formatTestResults = jesttestresult.formatTestResults
local makeEmptyAggregatedTestResult = jesttestresult.makeEmptyAggregatedTestResult

require(script.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent.Parent:WaitForChild("jest-runtime"))

local SearchSource = require(script.Parent:WaitForChild("SearchSource"))
local default = SearchSource.default

local TestScheduler = require(script.Parent:WaitForChild("TestScheduler"))

local createTestScheduler = TestScheduler.createTestScheduler
require(script.Parent:WaitForChild("TestWatcher"))

local getNoTestsFoundMessage = require(script.Parent:WaitForChild("getNoTestsFoundMessage"))
local default2 = getNoTestsFoundMessage.default

require(script.Parent:WaitForChild("types"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local nodeUtils = jestrobloxshared.nodeUtils
local process = nodeUtils.process
local exit = nodeUtils.exit

local json = nodeUtils.JSON
local ensureDirectoryExists = jestrobloxshared.ensureDirectoryExists
local getDataModelService = jestrobloxshared.getDataModelService
local dataModelService = getDataModelService("FileSystemService")
local dataModelService2 = getDataModelService("CoreScriptSyncService")

local function getTestPaths(p, object2, _, p2, _: nil, p3) -- 1 equivalent call inferred from this helper
	return promise.resolve():andThen(function()
		local expect = object2:getTestPaths(p, p2, p3):expect()

		local expect2 = promise.all(array.map(expect.tests, function(_)
			return promise.resolve(true)
		end)):expect()

		local filtered = array.filter(expect.tests, function(_, p4)
			return expect2[p4]
		end)

		return object.assign({}, expect, {
			allTests = #filtered,
			tests = filtered
		})
	end)
end

local function processResults(p, data) -- 1 equivalent call inferred from this helper
	return promise.resolve():andThen(function()
		local outputFile = data.outputFile
		local json2 = data.json
		local onComplete = data.onComplete

		p.openHandles = {}

		if json2 then
			if outputFile and dataModelService and boolean.toJSBoolean(outputFile) then
				ensureDirectoryExists(outputFile)
				dataModelService:WriteFile(outputFile, json.stringify(formatTestResults(p)))
				process.stdout:write(("Test results written to: %s\n"):format((tostring(outputFile))))
			else
				process.stdout:write(json.stringify(formatTestResults(p)))
			end
		end

		if onComplete ~= nil then
			onComplete(p)
		end
	end)
end

local v = { firstRun = true, previousSuccess = true }

local function runJest(data)
	local contexts = data.contexts
	local v2 = data.globalConfig
	local outputStream = data.outputStream
	local testWatcher = data.testWatcher

	local startRun = data.startRun
	local _changedFilesPromise = data.changedFilesPromise
	local onComplete = data.onComplete
	local _failedTestsCache = data.failedTestsCache
	local filter = data.filter
	return promise.resolve():andThen(function()
		local joined = {}

		local mapped = array.map(contexts, function(p)
			return default.new(p)
		end)

		local expect = promise.all(array.map(contexts, function(context, p)
			return promise.resolve():andThen(function()
				local v3 = mapped[p]

				local expect = getTestPaths(v2, v3, nil, nil, nil, filter):expect() -- inferred equivalent call
				joined = array.concat(joined, expect.tests)

				return { context = context, matches = expect }
			end)
		end)):expect()

		if v2.listTests then
			local v3 = array.from(set.new(array.map(joined, function(p)
				if dataModelService2 then
					return dataModelService2:GetScriptFilePath(p.script)
				end

				return p.path
			end)))

			if v2.json then
				console.log(json.stringify(v3))
			else
				console.log(array.join(v3, "\n"))
			end

			if onComplete ~= nil then
				onComplete(makeEmptyAggregatedTestResult())
			end
		else
			if #joined > 0 then
				if #joined == 1 and v2.silent ~= true and v2.verbose ~= false then
					local v3 = object.assign({}, v2, { verbose = true })
					v2 = object.freeze(v3)
				end
			else
				local v3 = default2(expect, v2)
				local exitWith0 = v3.exitWith0
				local message = v3.message

				if exitWith0 then
					customConsole.new(outputStream, outputStream):log(message)
				else
					customConsole.new(outputStream, outputStream):error(message)

					exit(1)
				end
			end

			processResults( -- inferred equivalent call
				createTestScheduler(v2, object.assign({}, { startRun = startRun }, v)):expect():scheduleTests(
					joined,
					testWatcher
				):expect(),
				{
					collectHandles = nil,
					json = v2.json,
					onComplete = onComplete,
					outputFile = v2.outputFile,
					outputStream = outputStream
				}
			):expect()
		end
	end)
end

return { default = runJest }