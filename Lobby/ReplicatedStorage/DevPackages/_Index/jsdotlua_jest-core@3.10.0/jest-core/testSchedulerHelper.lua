require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local TestSchedulerHelper = {}
require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

function TestSchedulerHelper.shouldRunInBand(_, _, _): boolean
	return true
end
return TestSchedulerHelper