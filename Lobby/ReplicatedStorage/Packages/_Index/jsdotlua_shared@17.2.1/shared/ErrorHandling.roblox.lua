local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local err = luaupolyfill.Error
local inspect = luaupolyfill.util.inspect
local Roblox = {}

function Roblox.describeError(value)
	if typeof(value) ~= "string" then
		return value
	end

	local _, v = string.find(value, ":[%d]+: ")

	if v then
		value = string.sub(value, v + 1)
	end

	local err2 = luaupolyfill.Error.new(value)
	err2.stack = debug.traceback(nil, 2)
	return err2
end

function Roblox.errorToString(p)
	if typeof(p) ~= "table" then
		return (inspect(p))
	end

	if p.message and p.stack then
		return "\n------ Error caught by React ------\n" .. p.message .. "\n------ Error caught by React ------\n" .. tostring(p.stack)
	end

	return (inspect(p))
end

function Roblox.parseReactError(value: string)
	local v = string.split(value, "\n------ Error caught by React ------\n")

	if #v == 3 then
		local v2, v3, stack = table.unpack(v)

		local v4 = err.new(v3)
		v4.stack = stack

		return v4, v2
	else
		local v2 = err.new(value)
		v2.stack = nil

		return v2, ""
	end
end

Roblox.__ERROR_DIVIDER = "\n------ Error caught by React ------\n"
return Roblox