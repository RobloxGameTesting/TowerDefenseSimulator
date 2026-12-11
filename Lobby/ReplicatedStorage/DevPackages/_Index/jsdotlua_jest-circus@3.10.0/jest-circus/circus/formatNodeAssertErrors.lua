local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local instanceof = luaupolyfill.instanceof

local jestrobloxshared = require(script.Parent.Parent.Parent:WaitForChild("jest-roblox-shared"))
local escapePatternCharacters = jestrobloxshared.escapePatternCharacters
local normalizePromiseError = jestrobloxshared.normalizePromiseError
local err = luaupolyfill.Error
local cleanLoadStringStack = jestrobloxshared.cleanLoadStringStack

local assertionError = luaupolyfill.AssertionError

local chalk = require(script.Parent.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local jestmatcherutils = require(script.Parent.Parent.Parent:WaitForChild("jest-matcher-utils"))

local diff = jestmatcherutils.diff
local printExpected = jestmatcherutils.printExpected
local printReceived = jestmatcherutils.printReceived
local prettyformat = require(script.Parent.Parent.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local assertionErrorMessage
local isAssertionError
local buildHintString

local v = {
	["!="] = "notEqual",
	["!=="] = "notStrictEqual",
	["=="] = "equal",
	["==="] = "strictEqual"
}

local v2 = {
	deepEqual = "to deeply equal",
	deepStrictEqual = "to deeply and strictly equal",
	equal = "to be equal",
	notDeepEqual = "not to deeply equal",
	notDeepStrictEqual = "not to deeply and strictly equal",
	notEqual = "to not be equal",
	notStrictEqual = "not be strictly equal",
	strictEqual = "to strictly be equal"
}

local function formatNodeAssertErrors(_, p, p2)
	if p.name == "test_done" then
		p.test.errors = array.map(p.test.errors, function(list)
			local v3

			if array.isArray(list) then
				local v4
				v4, v3 = table.unpack(list, 1, 2)

				if v4 ~= nil then
					if v4.kind == "ExecutionError" then
						v3 = normalizePromiseError(v4)
					elseif boolean.toJSBoolean(v4.stack) then
						v3 = v4
					else
						local message

						if boolean.toJSBoolean(v4.message) then
							message = v4.message
						else
							message = ("thrown: %s"):format(format(v4, { maxDepth = 3 }))
						end

						v3.message = message

						err.__recalculateStacktrace(v3)
					end
				end
			else
				v3 = list
			end

			if isAssertionError(v3) then
				return {
					message = assertionErrorMessage(v3, { expand = p2.expand })
				}
			end

			return list
		end)
	end
end

local function getOperatorName(value: string?, value2: string)
	if typeof(value) == "string" then
		if boolean.toJSBoolean(v[value]) then
			return v[value]
		end

		return value
	end

	if value2:match("%.doesNotThrow") ~= nil then
		return "doesNotThrow"
	end

	if value2:match("%.throws") ~= nil then
		return "throws"
	end

	return if value2:match("%.fail") == nil then "" else "fail"
end

local function operatorMessage(operator: string?)
	local v3 = getOperatorName(operator, "")
	local v4 = v2[v3]

	if typeof(operator) ~= "string" then
		return ""
	end

	if boolean.toJSBoolean(v4) then
		v3 = v4
	end

	return (("%s to:\n"):format(v3))
end

local function assertThrowingMatcherHint(operatorName: string)
	if boolean.toJSBoolean(operatorName) then
		return chalk.dim("assert") .. chalk.dim("." .. operatorName .. "(") .. chalk.red("function") .. chalk.dim(")")
	end

	return ""
end

local function assertMatcherHint(operator: string?, operatorName: string, expected)
	local v3 = ""

	if operator == "==" and expected == true then
		return chalk.dim("assert") .. chalk.dim("(") .. chalk.red("received") .. chalk.dim(")")
	end

	if boolean.toJSBoolean(operatorName) then
		return chalk.dim("assert") .. chalk.dim("." .. operatorName .. "(") .. chalk.red("received") .. chalk.dim(", ") .. chalk.green("expected") .. chalk.dim(")")
	end

	return v3
end

assertionErrorMessage = function(data, p)
	local expected = data.expected
	local actual = data.actual
	local generatedMessage = data.generatedMessage
	local message = data.message
	local operator = data.operator
	local stack = data.stack
	local diff2 = diff(expected, actual, p)
	local v3 = not boolean.toJSBoolean(generatedMessage)
	local operatorName = getOperatorName(operator, stack)

	local v4 = stack:gsub(escapePatternCharacters(message), "", 1):gsub("^AssertionError([^\n]*)", ""):gsub(
		"^Error([^\n]*)",
		""
	)

	if operatorName == "doesNotThrow" then
		return buildHintString(assertThrowingMatcherHint("doesNotThrow")) .. chalk.reset("Expected the function not to throw an error.\n") .. chalk.reset("Instead, it threw:\n") .. ("  %s"):format(printReceived(actual)) .. chalk.reset(not boolean.toJSBoolean(v3) and "" or "\n\nMessage:\n  " .. tostring(message)) .. v4
	elseif operatorName == "throws" then
		return buildHintString(assertThrowingMatcherHint("throws")) .. chalk.reset("Expected the function to throw an error.\n") .. chalk.reset("But it didn't throw anything.") .. chalk.reset(not v3 and "" or "\n\nMessage:\n  " .. message) .. v4
	elseif operatorName == "fail" then
		return buildHintString(assertMatcherHint(operator, "fail", expected)) .. chalk.reset(not v3 and "" or "Message:\n  " .. tostring(message)) .. v4
	end

	return buildHintString(assertMatcherHint(operator, operatorName, expected)) .. chalk.reset(("Expected value %s"):format(operatorMessage(operator))) .. ("  %s\n"):format(printExpected(expected)) .. chalk.reset("Received:\n") .. ("  %s"):format(printReceived(actual)) .. chalk.reset(not v3 and "" or "\n\nMessage:\n  " .. tostring(message)) .. ((not boolean.toJSBoolean(diff2) or diff2 == nil) and "" or ("\n\nDifference:\n\n%s"):format(diff2)) .. v4
end

isAssertionError = function(p)
	return p and (instanceof(p, assertionError) or p.name == assertionError.name or p.code == "ERR_ASSERTION")
end

buildHintString = function(p: string)
	if boolean.toJSBoolean(p) then
		return tostring(p) .. "\n\n"
	end

	return ""
end

return { default = formatNodeAssertErrors }