local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean

local function getPromiseErrorStack(p)
	while not boolean.toJSBoolean(p.trace) and p.parent do
		p = p.parent
	end

	return p.trace or ""
end

local function getPromiseErrorMessage(data)
	local err = data.error

	while not boolean.toJSBoolean(data.trace) and data.parent do
		data = data.parent
		err = data.error or err
	end

	return data.message or err
end

return function(p)
	p.message = getPromiseErrorMessage(p)
	p.stack = getPromiseErrorStack(p)
	return p
end