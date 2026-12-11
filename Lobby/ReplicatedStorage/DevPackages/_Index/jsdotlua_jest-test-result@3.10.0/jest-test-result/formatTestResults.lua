local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local object = luaupolyfill.Object

require(script.Parent:WaitForChild("types"))

local formatTestAssertion

local function formatTestResult(data, callback, p)
	local mapped = array.map(data.testResults, formatTestAssertion)

	if data.testExecError == nil then
		local v = data.numFailingTests == 0
		local coverage

		if callback == nil then
			coverage = data.coverage
		else
			coverage = callback(data.coverage, p)
		end

		return {
			assertionResults = mapped,
			coverage = coverage,
			endTime = data.perfStats["end"],
			message = data.failureMessage == nil and "" or data.failureMessage,
			name = data.testFilePath,
			startTime = data.perfStats.start,
			status = boolean.toJSBoolean(v) and "passed" or "failed",
			summary = ""
		}
	else
		local unixTimestampMillis = DateTime.now().UnixTimestampMillis
		local message

		if data.failureMessage == nil then
			message = data.testExecError.message
		else
			message = data.failureMessage
		end

		return {
			assertionResults = mapped,
			coverage = {},
			endTime = unixTimestampMillis,
			message = message,
			name = data.testFilePath,
			startTime = unixTimestampMillis,
			status = "failed",
			summary = ""
		}
	end
end

formatTestAssertion = function(data)
	local v = {
		ancestorTitles = data.ancestorTitles,
		duration = data.duration,
		failureMessages = nil,
		fullName = data.fullName,
		location = data.location,
		status = data.status,
		title = data.title
	}

	if data.failureMessages then
		v.failureMessages = data.failureMessages
	end

	return v
end

local function formatTestResults(p, p2, p3)
	local mapped = array.map(p.testResults, function(p4)
		return formatTestResult(p4, p2, p3)
	end)

	return object.assign({}, p, { testResults = mapped })
end

return { default = formatTestResults }