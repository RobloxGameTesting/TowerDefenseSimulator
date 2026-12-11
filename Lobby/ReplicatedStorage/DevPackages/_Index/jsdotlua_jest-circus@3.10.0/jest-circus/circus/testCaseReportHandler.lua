require(script.Parent.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local utils = require(script.Parent:WaitForChild("utils"))
local makeSingleTestResult = utils.makeSingleTestResult
local parseSingleTestResult = utils.parseSingleTestResult

local function testCaseReportHandler(p: string, callback)
	return function(_, p2)
		if p2.name == "test_done" then
			callback("test-case-result", { p, (parseSingleTestResult((makeSingleTestResult(p2.test)))) })
		end
	end
end

return { default = testCaseReportHandler }