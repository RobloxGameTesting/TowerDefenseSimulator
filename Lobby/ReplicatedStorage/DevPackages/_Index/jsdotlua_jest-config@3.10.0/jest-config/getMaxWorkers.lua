require(script.Parent.Parent:WaitForChild("luau-polyfill"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local function getMaxWorkers(_, _): number
	return 1
end

return { default = getMaxWorkers }