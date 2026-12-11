local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))

local TestPathPatternToRegExp = {}

require(script.Parent.Parent:WaitForChild("jest-types"))

function TestPathPatternToRegExp.default(p)
	return luauregexp(p, "i")
end

return TestPathPatternToRegExp