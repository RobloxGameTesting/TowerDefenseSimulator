local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local str = luaupolyfill.String

local Utils = {}

local constants = require(script.Parent:WaitForChild("constants"))

local REGEX_SPECIAL_CHARS = constants.REGEX_SPECIAL_CHARS

local REGEX_SPECIAL_CHARS_GLOBAL = constants.REGEX_SPECIAL_CHARS_GLOBAL

function Utils.isObject(p): boolean
	return p ~= nil and typeof(p) == "table" and not array.isArray(p)
end

function Utils.hasRegexChars(value): boolean
	return string.match(value, REGEX_SPECIAL_CHARS) ~= nil
end

function Utils.isRegexChar(list: string)
	return #list == 1 and Utils.hasRegexChars(list)
end

local stringUtils = require(script.Parent:WaitForChild("stringUtils"))
local stringReplace = stringUtils.stringReplace

function Utils.escapeRegex(p)
	return stringReplace(p, REGEX_SPECIAL_CHARS_GLOBAL, function(p2)
		return "\\" .. p2
	end)
end

function Utils.toPosixSlashes(_)
	error("toPosixSlashes not implemented")
end

function Utils.removeBackslashes(_)
	error("removeBackslashes not implemented")
end

function Utils.supportsLookbehinds(): boolean
	return false
end

function Utils.isWindows(p)
	return typeof(p) == "table" and typeof(p.windows) == "boolean" and p.windows
end

function Utils.escapeLast(value: string, p: string, p2: number?)
	local lastIndex = str.lastIndexOf(value, p, p2)

	if lastIndex == -1 then
		return value
	end

	if value:sub(lastIndex - 1, lastIndex - 1) == "\\" then
		return Utils.escapeLast(value, p, lastIndex - 1)
	end

	return ("%s%s"):format(str.slice(value, 1, lastIndex), str.slice(value, lastIndex))
end

function Utils.removePrefix(p: string, options)
	local v = options or {}

	if str.startsWith(p, "./") then
		p = str.slice(p, 3)
		v.prefix = "./"
	end

	return p
end

function Utils.wrapOutput(p, options, options2)
	local v = options2 or {}

	local output = ("%s(?:%s)%s"):format(
		boolean.toJSBoolean(v.contains) and "" or "^",
		p,
		boolean.toJSBoolean(v.contains) and "" or "$"
	)

	if (options or {}).negated == true then
		output = ("(?:^(?!%s).*$)"):format(output)
	end

	return output
end

return Utils