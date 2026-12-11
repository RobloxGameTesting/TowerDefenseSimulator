local formatTestResults = require(script:WaitForChild("formatTestResults"))
local JestTestResult = {}

JestTestResult.formatTestResults = formatTestResults.default

local helpers = require(script:WaitForChild("helpers"))
JestTestResult.addResult = helpers.addResult
JestTestResult.buildFailureTestResult = helpers.buildFailureTestResult
JestTestResult.createEmptyTestResult = helpers.createEmptyTestResult
JestTestResult.makeEmptyAggregatedTestResult = helpers.makeEmptyAggregatedTestResult

require(script:WaitForChild("types"))

return JestTestResult