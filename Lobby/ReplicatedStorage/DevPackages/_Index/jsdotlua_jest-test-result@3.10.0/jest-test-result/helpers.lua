local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean

require(script.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent:WaitForChild("types"))
local Helpers = {}

function Helpers.makeEmptyAggregatedTestResult()
	return {
		numFailedTestSuites = 0,
		numFailedTests = 0,
		numPassedTestSuites = 0,
		numPassedTests = 0,
		numPendingTestSuites = 0,
		numPendingTests = 0,
		numRuntimeErrorTestSuites = 0,
		numTodoTests = 0,
		numTotalTestSuites = 0,
		numTotalTests = 0,
		openHandles = {},
		snapshot = {
			added = 0,
			didUpdate = false,
			failure = false,
			filesAdded = 0,
			filesRemoved = 0,
			filesRemovedList = {},
			filesUnmatched = 0,
			filesUpdated = 0,
			matched = 0,
			total = 0,
			unchecked = 0,
			uncheckedKeysByFile = {},
			unmatched = 0,
			updated = 0
		},
		startTime = 0,
		success = true,
		testResults = {},
		wasInterrupted = false
	}
end

function Helpers.buildFailureTestResult(testFilePath, testExecError)
	return {
		console = nil,
		displayName = nil,
		failureMessage = nil,
		leaks = false,
		numFailingTests = 0,
		numPassingTests = 0,
		numPendingTests = 0,
		numTodoTests = 0,
		openHandles = {},
		perfStats = { ["end"] = 0, runtime = 0, slow = false, start = 0 },
		skipped = false,
		snapshot = {
			added = 0,
			fileDeleted = false,
			matched = 0,
			unchecked = 0,
			uncheckedKeys = {},
			unmatched = 0,
			updated = 0
		},
		testExecError = testExecError,
		testFilePath = testFilePath,
		testResults = {}
	}
end

function Helpers.addResult(state, state2)
	if not boolean.toJSBoolean(state2.numTodoTests) then
		state2.numTodoTests = 0
	end

	table.insert(state.testResults, state2)
	state.numTotalTests += state2.numPassingTests + state2.numFailingTests + state2.numPendingTests + state2.numTodoTests
	state.numFailedTests += state2.numFailingTests
	state.numPassedTests += state2.numPassingTests
	state.numPendingTests += state2.numPendingTests
	state.numTodoTests += state2.numTodoTests

	if boolean.toJSBoolean(state2.testExecError) then
		state.numRuntimeErrorTestSuites += 1
	end

	if boolean.toJSBoolean(state2.skipped) then
		state.numPendingTestSuites += 1
	elseif boolean.toJSBoolean(state2.numFailingTests > 0 or state2.testExecError) then
		state.numFailedTestSuites += 1
	else
		state.numPassedTestSuites += 1
	end

	if boolean.toJSBoolean(state2.snapshot.added) then
		state.snapshot.filesAdded += 1
	end

	if boolean.toJSBoolean(state2.snapshot.fileDeleted) then
		state.snapshot.filesRemoved += 1
	end

	if boolean.toJSBoolean(state2.snapshot.unmatched) then
		state.snapshot.filesUnmatched += 1
	end

	if boolean.toJSBoolean(state2.snapshot.updated) then
		state.snapshot.filesUpdated += 1
	end

	state.snapshot.added += state2.snapshot.added
	state.snapshot.matched += state2.snapshot.matched
	state.snapshot.unchecked += state2.snapshot.unchecked

	local toJSBoolean = boolean.toJSBoolean
	local v

	if boolean.toJSBoolean(state2.snapshot.uncheckedKeys) then
		v = #state2.snapshot.uncheckedKeys > 0
	else
		v = state2.snapshot.uncheckedKeys
	end

	if toJSBoolean(v) then
		table.insert(state.snapshot.uncheckedKeysByFile, {
			filePath = state2.testFilePath,
			keys = state2.snapshot.uncheckedKeys
		})
	end

	state.snapshot.unmatched += state2.snapshot.unmatched
	state.snapshot.updated += state2.snapshot.updated
	state.snapshot.total += state2.snapshot.added + state2.snapshot.matched + state2.snapshot.unmatched + state2.snapshot.updated
end

function Helpers.createEmptyTestResult()
	return {
		leaks = false,
		numFailingTests = 0,
		numPassingTests = 0,
		numPendingTests = 0,
		numTodoTests = 0,
		openHandles = {},
		perfStats = { ["end"] = 0, runtime = 0, slow = false, start = 0 },
		skipped = false,
		snapshot = {
			added = 0,
			fileDeleted = false,
			matched = 0,
			unchecked = 0,
			uncheckedKeys = {},
			unmatched = 0,
			updated = 0
		},
		testFilePath = "",
		testResults = {}
	}
end

return Helpers