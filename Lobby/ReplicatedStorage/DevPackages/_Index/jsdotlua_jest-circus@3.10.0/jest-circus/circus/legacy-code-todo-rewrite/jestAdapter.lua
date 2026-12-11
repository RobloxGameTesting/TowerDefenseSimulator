local luaupolyfill = require(script.Parent.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local promise = require(script.Parent.Parent.Parent.Parent:WaitForChild("promise"))

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-environment"))

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-runtime"))

local jestutil = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-util"))
local deepCyclicCopy = jestutil.deepCyclicCopy
local jestAdapterInit = script.Parent.jestAdapterInit

local _addSnapshotData

local function jestAdapter(globalConfig, config, environment, object, testPath, sendMessageToJest)
	return promise.resolve():andThen(function()
		local v = object:requireInternalModule(jestAdapterInit)
		local initialize = v.initialize
		local runAndTransformResultsToJestFormat = v.runAndTransformResultsToJestFormat

		local expect = initialize({
			config = config,
			environment = environment,
			globalConfig = globalConfig,
			localRequire = function(...)
				return object:requireModule(...)
			end,
			sendMessageToJest = sendMessageToJest,
			setGlobalsForRuntime = function(...)
				object:setGlobalsForRuntime(...)
			end,
			testPath = testPath
		}):expect()
		local globals = expect.globals
		local snapshotState = expect.snapshotState

		environment.fakeTimers:useFakeTimers()

		globals.beforeEach(function()
			if config.resetModules then
				object:resetModules()
			end

			if config.clearMocks then
				object:clearAllMocks()
			end

			if config.resetMocks then
				object:resetAllMocks()

				local toJSBoolean = boolean.toJSBoolean
				local v2

				if boolean.toJSBoolean(config.fakeTimers.enableGlobally) then
					v2 = config.fakeTimers.legacyFakeTimers
				else
					v2 = config.fakeTimers.enableGlobally
				end

				if toJSBoolean(v2) then
					environment.fakeTimers:useFakeTimers()
				end
			end

			if config.restoreMocks then
				object:restoreAllMocks()
			end
		end)

		for _, v2 in config.setupFilesAfterEnv do
			object:requireModule(v2, nil, nil, nil, true)
		end

		object:requireModule(testPath, nil, nil, nil, true)

		local expect2 = runAndTransformResultsToJestFormat({
			config = config,
			globalConfig = globalConfig,
			testPath = testPath
		}):expect()

		_addSnapshotData(expect2, snapshotState)

		return deepCyclicCopy(expect2, { keepPrototype = false })
	end)
end

_addSnapshotData = function(expect, snapshotState)
	array.forEach(expect.testResults, function(p)
		local fullName = p.fullName
		local status = p.status

		if status == "pending" or status == "failed" then
			snapshotState:markSnapshotsAsCheckedForTest(fullName)
		end
	end)

	local uncheckedCount = snapshotState:getUncheckedCount()
	local uncheckedKeys = snapshotState:getUncheckedKeys()

	if boolean.toJSBoolean(uncheckedCount) then
		snapshotState:removeUncheckedKeys()
	end

	local v = snapshotState:save()
	expect.snapshot.fileDeleted = v.deleted
	expect.snapshot.added = snapshotState.added
	expect.snapshot.matched = snapshotState.matched
	expect.snapshot.unmatched = snapshotState.unmatched
	expect.snapshot.updated = snapshotState.updated
	expect.snapshot.unchecked = v.deleted and 0 or uncheckedCount

	expect.snapshot.uncheckedKeys = array.from(uncheckedKeys)
end

return jestAdapter