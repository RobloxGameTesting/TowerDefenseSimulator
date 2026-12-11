local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error
local instanceof = luaupolyfill.instanceof
local v = nil
local set = luaupolyfill.Set
local map = luaupolyfill.Map

local function isRobloxBuiltin(value): boolean -- 2 equivalent calls inferred from this helper
	return type(value) ~= typeof(value)
end

local JestGetType = {}

function JestGetType.getType(value)
	if value == nil then
		return "nil"
	end

	if typeof(value) == "boolean" then
		return "boolean"
	end

	if typeof(value) == "function" then
		return "function"
	end

	if typeof(value) == "number" then
		return "number"
	end

	if typeof(value) == "string" then
		return "string"
	end

	if typeof(value) == "DateTime" then
		return "DateTime"
	end

	if typeof(value) == "userdata" and tostring(value):match("Symbol%(.*%)") then
		return "symbol"
	end

	if typeof(value) == "table" then
		local success, result = pcall(function(): boolean
			return typeof(value.test) == "function" and typeof(value.exec) == "function"
		end)

		if success and result then
			local luauregexp = require(script.Parent:WaitForChild("luau-regexp"))
			v = luauregexp

			if instanceof(value, v) then
				return "regexp"
			end
		end
	end

	if instanceof(value, err) then
		return "error"
	end

	if instanceof(value, map) then
		return "map"
	end

	if instanceof(value, set) then
		return "set"
	end

	if typeof(value) == "table" then
		return "table"
	end

	if isRobloxBuiltin(value) then -- inferred equivalent call
		return (typeof(value))
	end

	if type(value) == "userdata" then
		return "userdata"
	end

	if typeof(value) == "thread" then
		return "thread"
	end

	error(string.format("value of unknown type: %s (%s)", typeof(value), (tostring(value))))
end

function JestGetType.isPrimitive(value): boolean
	return typeof(value) ~= "table" and typeof(value) ~= "function" and not isRobloxBuiltin(value) -- inferred equivalent call
end

JestGetType.isRobloxBuiltin = isRobloxBuiltin
return JestGetType