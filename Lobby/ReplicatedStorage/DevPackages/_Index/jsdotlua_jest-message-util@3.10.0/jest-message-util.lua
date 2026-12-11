local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local str = luaupolyfill.String

local luauregexp = require(script.Parent:WaitForChild("luau-regexp"))

local JestMessageUtil = {}

local chalk = require(script.Parent:WaitForChild("chalk"))
require(script.Parent:WaitForChild("jest-types"))

local prettyformat = require(script.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local jestrobloxshared = require(script.Parent:WaitForChild("jest-roblox-shared"))
local normalizePromiseError = jestrobloxshared.normalizePromiseError
local cleanLoadStringStack = jestrobloxshared.cleanLoadStringStack

local formatStackTrace
local separateMessageFromStack

local bold = chalk.bold("● ")
local dim = chalk.dim

function JestMessageUtil.indentAllLines(value: string, value2: string?)
	local v = string.split(value, "\n")

	for k, v2 in v do
		v[k] = (value2 or "") .. v2
	end

	return table.concat(v, "\n")
end

local function trim(value: string) -- 1 equivalent call inferred from this helper
	return str.trim(value or "")
end

local function trimPaths(value: string) -- 1 equivalent call inferred from this helper
	if value:find("%s*at.*%(?:%d*:%d*%)?") or value:find("%s*at.*%(?native%)?") then
		return trim(value)
	end

	return value
end

local v = {
	test = function(self, value: string): boolean
		return string.match(value, "%S") == nil
	end
}

local function checkForCommonEnvironmentErrors(p)
	return p
end

function JestMessageUtil.formatExecError(value, p, p2, p3: string?, flag: boolean?)
	if not boolean.toJSBoolean(value) or typeof(value) == "number" then
		value = err.new(("Expected an Error, but \"%s\" was thrown"):format((tostring(value))))
		value.stack = ""
	end

	local v2, v3

	if typeof(value) == "string" or not boolean.toJSBoolean(value) or value == nil then
		value = not boolean.toJSBoolean(value) and "EMPTY ERROR" or value
		v2 = value
		v3 = ""
	else
		if value.kind == "ExecutionError" then
			value = normalizePromiseError(value)
		end

		v3 = value.message

		if typeof(value.stack) == "string" then
			v2 = value.stack
		else
			v2 = ("thrown: %s"):format(format(value, { maxDepth = 3 }))
		end
	end

	local v4 = separateMessageFromStack(boolean.toJSBoolean(v2) and v2 or "")
	local stack = v4.stack

	if string.find(v4.message, trim(v3), 1, true) ~= nil then -- inferred equivalent call
		v3 = v4.message
	end

	local v5 = string.split(v3, "\n")

	for k, v6 in v5 do
		v5[k] = "    " .. v6
	end

	local v6 = table.concat(v5, "\n")

	local v7 = (not boolean.toJSBoolean(stack) or p2.noStackTrace) and "" or "\n" .. formatStackTrace(stack, p, p2, p3)

	if typeof(v7) ~= "string" or v:test(v6) and v:test(v7) then
		v6 = ("thrown: %s"):format((tostring(format(value, { maxDepth = 3 }))))
	end

	local v8

	if flag then
		v8 = (" %s"):format(str.trim(v6))
	else
		v8 = ("%s\n\n%s"):format("Test suite failed to run", v6)
	end

	return "  " .. bold .. v8 .. v7 .. "\n"
end

local function removeInternalStackEntries(p, p2)
	local count = 0

	return array.filter(p, function(value): boolean
		if
			value:find("^%s+at <anonymous>.*$")
			or (value:find("^%s+at Promise %(<anonymous>%).*$") or value:find("^%s+at new Promise %(<anonymous>%).*$"))
			or value:find("^%s+at Generator.next %(<anonymous>%).*$")
		then
			return false
		end

		if value:find("^%s+at next %(native%).*$") then
			return false
		end

		if not (value:find("%s*at.*%(?:%d*:%d*%)?") and value:find("%s*at.*%(?native%)?")) then
			return true
		end

		if value:find("%s+at(.jasmine%-)") or value:find("%s+at(%s+jasmine%.buildExpectationResult)") then
			return false
		end

		count += 1
		return count == 1 or not p2.noStackTrace
	end)
end

local function formatPaths(_, _, p: string)
	return cleanLoadStringStack(p)
end

local function getStackTraceLines(value: string, p)
	local v2 = p == nil and { noCodeFrame = false, noStackTrace = false } or p

	return removeInternalStackEntries(string.split(value, "\n"), v2)
end

JestMessageUtil.getStackTraceLines = getStackTraceLines

formatStackTrace = function(stack: string, p, p2, p3)
	local stackTraceLines = getStackTraceLines(stack, p2)
	local _ = p3 and "unsupported" or nil
	local joined = table.concat(array.map(array.filter(stackTraceLines, boolean.toJSBoolean), function(p4)
		p4 = trimPaths(p4) -- inferred equivalent call
		return "      " .. cleanLoadStringStack(p4)
	end), "\n")

	return string.format("\n%s", joined)
end

JestMessageUtil.formatStackTrace = formatStackTrace

function JestMessageUtil.formatResultsErrors(p, p2, p3, p4)
	local reduced = array.reduce(p, function(list, p5)
		array.forEach(p5.failureMessages, function(content)
			table.insert(list, { content = content, result = p5 })
		end)
		return list
	end, {})

	if #reduced > 0 then
		return array.join(array.map(reduced, function(p5)
			local result = p5.result
			local content = p5.content
			local v2 = separateMessageFromStack(content)
			local message = v2.message
			local stack = v2.stack
			local v3 = p3.noStackTrace and "" or dim(formatStackTrace(stack, p2, p3, p4)) .. "\n"
			local v4 = string.split(message, "\n")

			for k, v5 in v4 do
				v4[k] = "    " .. v5
			end

			local joined = table.concat(v4, "\n")

			return (chalk.bold(chalk.red("  " .. bold .. array.join(result.ancestorTitles, " › ") .. (#result.ancestorTitles > 0 and " › " or "") .. result.title)) .. "\n") .. "\n" .. joined .. "\n" .. v3
		end), "\n")
	end

	return nil
end

local function removeBlankErrorLine(p: string)
	return str.trimRight(table.concat(array.filter(str.split(p, "\n"), function(value): boolean
		return not value:find("^Error:?%s*$")
	end), "\n"))
end

separateMessageFromStack = function(p: string)
	if not p then
		return { message = "", stack = "" }
	end

	local v2 = luauregexp("^(?:Error: )?([\\s\\S]*?(?=\\n\\s*.*:\\d*)|\\s*.*)([\\s\\S]*)$"):exec(p)

	if not v2 then
		error("If you hit this error, the regex above is buggy.")
	end

	return { message = removeBlankErrorLine(v2[2]), stack = removeBlankErrorLine(v2[3]) }
end

JestMessageUtil.separateMessageFromStack = separateMessageFromStack

return JestMessageUtil