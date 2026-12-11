local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error

require(script.Parent.Parent:WaitForChild("jest-environment"))

require(script.Parent.Parent:WaitForChild("expect"))

require(script.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent.Parent:WaitForChild("expect"))

error(err.new("Do not import `JestGlobals` outside of the Jest 3 test environment.\nTip: Jest 2 uses a different pattern - check your Jest version."))

return {}