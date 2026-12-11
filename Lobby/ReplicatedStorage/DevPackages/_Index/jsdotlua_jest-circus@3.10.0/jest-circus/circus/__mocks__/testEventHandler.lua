local luaupolyfill = require(script.Parent.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local console = luaupolyfill.console

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-types"))

local function testEventHandler(_, data, p)
	if data.name == "start_describe_definition" or data.name == "finish_describe_definition" then
		console.log(data.name .. ":", data.blockName)
	elseif data.name == "run_describe_start" or data.name == "run_describe_finish" then
		console.log(data.name .. ":", data.describeBlock.name)
	elseif data.name == "test_start" or data.name == "test_retry" or data.name == "test_done" then
		console.log(data.name .. ":", data.test.name)
	elseif data.name == "add_test" then
		console.log(data.name .. ":", data.testName)
	elseif data.name == "test_fn_start" or data.name == "test_fn_success" or data.name == "test_fn_failure" then
		console.log(data.name .. ":", data.test.name)
	elseif data.name == "add_hook" then
		console.log(data.name .. ":", data.hookType)
	elseif data.name == "hook_start" or data.name == "hook_success" or data.name == "hook_failure" then
		console.log(data.name .. ":", data.hook.type)
	else
		console.log(data.name)
	end

	if data.name == "run_finish" then
		console.log("")
		console.log(("unhandledErrors: %d"):format(#p.unhandledErrors))
	end
end

return { default = testEventHandler }