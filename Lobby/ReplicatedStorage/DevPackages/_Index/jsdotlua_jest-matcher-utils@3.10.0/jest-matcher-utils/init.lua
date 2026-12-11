local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array

local err = luaupolyfill.Error
local number = luaupolyfill.Number
local symbol = luaupolyfill.Symbol

local chalk = require(script.Parent:WaitForChild("chalk"))

local jestdiff = require(script.Parent:WaitForChild("jest-diff"))
local DIFF_DELETE = jestdiff.DIFF_DELETE
local DIFF_EQUAL = jestdiff.DIFF_EQUAL
local DIFF_INSERT = jestdiff.DIFF_INSERT

local diff = jestdiff.diff
local diffStringsRaw = jestdiff.diffStringsRaw
local diffStringsUnified = jestdiff.diffStringsUnified

local jestgettype = require(script.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local isPrimitive = jestgettype.isPrimitive

local prettyformat = require(script.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local Replaceable = require(script:WaitForChild("Replaceable"))
local deepCyclicCopyReplaceable = require(script:WaitForChild("deepCyclicCopyReplaceable"))

local plugins = prettyformat.plugins
local plugins2 = { plugins.AsymmetricMatcher, plugins.RobloxInstance }

local green = chalk.green
local red = chalk.red
local inverse = chalk.inverse
local bold = chalk.bold
local dim = chalk.dim

local v = utf8.char(183)

local v2 = {
	"zero",
	"one",
	"two",
	"three",
	"four",
	"five",
	"six",
	"seven",
	"eight",
	"nine",
	"ten",
	"eleven",
	"twelve",
	"thirteen"
}

local replaceMatchedToAsymmetricMatcher
local isAsymmetricMatcher
local matcherErrorMessage
local matcherHint
local function stringify(p, p2: number?, p3: number?)
	if p == symbol.for_("$$nil") then
		p = nil
	end

	local maxDepth = p2 == nil and 10 or p2
	local maxWidth = p3 == nil and 10 or p3

	local formatted = nil

	if not pcall(function()
		formatted = format(p, {
			maxDepth = maxDepth,
			maxWidth = maxWidth,
			min = true,
			plugins = plugins2
		})
	end) then
		formatted = format(p, {
			callToJSON = false,
			maxDepth = maxDepth,
			maxWidth = maxWidth,
			min = true,
			plugins = plugins2
		})
	end

	if #formatted >= 10000 and maxDepth > 1 then
		return stringify(p, math.floor(maxDepth / 2), maxWidth)
	end

	if #formatted >= 10000 and maxWidth > 1 then
		return stringify(p, maxDepth, (math.floor(maxWidth / 2)))
	end

	return formatted
end

local function replaceTrailingSpaces(value: string)
	return value:gsub("%s+$", function(list)
		return string.rep(v, #list)
	end)
end

local function printReceived(p) -- 2 equivalent calls inferred from this helper
	return red(replaceTrailingSpaces(stringify(p)))
end

local function printExpected(p) -- 2 equivalent calls inferred from this helper
	return green(replaceTrailingSpaces(stringify(p)))
end

local function printWithType(p: string, p2, callback)
	local kind = getType(p2)

	return (kind == "nil" and "" or string.format("%s has type:  %s\n", p, kind)) .. string.format("%s has value: %s", p, callback(p2))
end

local function ensureNoExpected(p, p2: string, p3)
	if typeof(p) ~= "nil" then
		if not p3 then
			p2 = "[.never]" .. p2
		end

		error(err(matcherErrorMessage(
			matcherHint(p2, nil, "", p3),
			"this matcher must not have an expected argument",
			printWithType("Expected", p, printExpected)
		)))
	end
end

local function ensureActualIsNumber(value, p: string, p2)
	if typeof(value) ~= "number" then
		if not p2 then
			p = "[.never]" .. p
		end

		error(err(matcherErrorMessage(
			matcherHint(p, nil, nil, p2),
			red("received") .. " value must be a number",
			printWithType("Received", value, printReceived)
		)))
	end
end

local function ensureExpectedIsNumber(value, p: string, p2)
	if typeof(value) ~= "number" then
		if not p2 then
			p = "[.never]" .. p
		end

		error(err(matcherErrorMessage(
			matcherHint(p, nil, nil, p2),
			green("expected") .. " value must be a number",
			printWithType("Expected", value, printExpected)
		)))
	end
end

local function ensureExpectedIsNonNegativeInteger(value, p: string, p2)
	if typeof(value) ~= "number" or not number.isSafeInteger(value) or value < 0 then
		if not p2 then
			p = "[.never]" .. p
		end

		error(err(matcherErrorMessage(
			matcherHint(p, nil, nil, p2),
			green("expected") .. " value must be a non-negative integer",
			printWithType("Expected", value, printExpected)
		)))
	end
end

local function getCommonAndChangedSubstrings(p, p2: number, some: boolean)
	return array.reduce(p, function(p3: string, list)
		if list[1] == DIFF_EQUAL then
			return p3 .. list[2]
		end

		if list[1] ~= p2 then
			return p3
		end

		if some then
			return p3 .. inverse(list[2])
		end

		return p3 .. list[2]
	end, "")
end

local function isLineDiffable(value, value2)
	local kind = getType(value)
	local kind2 = getType(value2)

	if kind ~= kind2 then
		return false
	end

	if isPrimitive(value) then
		if typeof(value) == "string" and typeof(value2) == "string" and #value ~= 0 and #value2 ~= 0 then
			return (string.find(value, "\n") or string.find(value2, "\n")) and true or false
		end

		return false
	end

	if kind == "DateTime" or kind == "function" or kind == "table" and typeof(value.asymmetricMatch) == "function" then
		return false
	end

	return kind2 ~= "table" or typeof(value2.asymmetricMatch) ~= "function"
end

function printDiffOrStringify(value, value2, aAnnotation: string, bAnnotation: string, expand: boolean)
	if
		typeof(value) == "string"
		and typeof(value2) == "string"
		and #value ~= 0
		and #value2 ~= 0
		and #value <= 20000
		and #value2 <= 20000
		and value ~= value2
	then
		if string.find(value, "\n") or string.find(value2, "\n") then
			return diffStringsUnified(value, value2, {
				aAnnotation = aAnnotation,
				bAnnotation = bAnnotation,
				changeLineTrailingSpaceColor = chalk.bgYellow,
				commonLineTrailingSpaceColor = chalk.bgYellow,
				emptyFirstOrLastLinePlaceholder = utf8.char(8629),
				expand = expand,
				includeChangeCounts = true
			})
		end

		local v3 = diffStringsRaw(value, value2, true)
		local some = array.some(v3, function(list): boolean
			return list[1] == DIFF_EQUAL
		end)

		local labelPrinter = getLabelPrinter(aAnnotation, bAnnotation)
		return (labelPrinter(aAnnotation) .. printExpected(getCommonAndChangedSubstrings(v3, DIFF_DELETE, some))) .. "\n" .. labelPrinter(bAnnotation) .. printReceived(getCommonAndChangedSubstrings(v3, DIFF_INSERT, some)) -- inferred equivalent call
	else
		if isLineDiffable(value, value2) then
			local v3 = replaceMatchedToAsymmetricMatcher(
				deepCyclicCopyReplaceable(value),
				deepCyclicCopyReplaceable(value2),
				{},
				{}
			)

			local diff2 = diff(v3.replacedExpected, v3.replacedReceived, {
				aAnnotation = aAnnotation,
				bAnnotation = bAnnotation,
				expand = expand,
				includeChangeCounts = true
			})

			if
				typeof(diff2) == "string"
				and string.find(diff2, "%- " .. aAnnotation)
				and string.find(diff2, "%+ " .. bAnnotation)
			then
				return diff2
			end
		end

		local labelPrinter = getLabelPrinter(aAnnotation, bAnnotation)
		local v3 = labelPrinter(aAnnotation) .. printExpected(value) -- inferred equivalent call
		local v4

		if stringify(value) == stringify(value2) then
			v4 = labelPrinter(bAnnotation) .. "serializes to the same string"
		else
			v4 = labelPrinter(bAnnotation) .. printReceived(value2) -- inferred equivalent call
		end

		return v3 .. "\n" .. v4
	end
end

local function shouldPrintDiff(value, value2): boolean
	if typeof(value) == "number" and typeof(value2) == "number" then
		return false
	end

	return typeof(value) ~= "boolean" or typeof(value2) ~= "boolean"
end

replaceMatchedToAsymmetricMatcher = function(replacedExpected, replacedReceived, list, list2)
	if
		not Replaceable.isReplaceable(replacedExpected, replacedReceived)
		or (array.indexOf(list, replacedExpected) ~= -1 or array.indexOf(list2, replacedReceived) ~= -1)
	then
		return { replacedExpected = replacedExpected, replacedReceived = replacedReceived }
	end

	table.insert(list, replacedExpected)
	table.insert(list2, replacedReceived)

	local v3 = Replaceable.new(replacedExpected)
	local v4 = Replaceable.new(replacedReceived)

	v3:forEach(function(object, p)
		local v5 = v4:get(p)

		if isAsymmetricMatcher(object) then
			if object:asymmetricMatch(v5) then
				v4:set(p, object)
			end
		elseif isAsymmetricMatcher(v5) then
			if v5:asymmetricMatch(object) then
				v3:set(p, v5)
			end
		elseif Replaceable.isReplaceable(object, v5) then
			local v6 = replaceMatchedToAsymmetricMatcher(object, v5, list, list2)
			v3:set(p, v6.replacedExpected)
			v4:set(p, v6.replacedReceived)
		end
	end)

	return { replacedExpected = v3.object, replacedReceived = v4.object }
end

isAsymmetricMatcher = function(p): boolean
	return getType(p) == "table" and typeof(p.asymmetricMatch) == "function"
end

function pluralize(p: string, p2: number)
	if p2 == 1 then
		return (v2[1 + 1] or 1) .. " " .. p
	end

	return (v2[p2 + 1] or p2) .. " " .. p .. "s"
end

function getLabelPrinter(...)
	local reduced = array.reduce({ ... }, function(p, list)
		return (math.max(#list, p))
	end, 0)

	return function(list: string)
		if reduced < #list then
			error("Cannot print label for string with length larger than the max allowed of " .. reduced)
		end

		return string.format("%s: %s", list, string.rep(" ", reduced - #list))
	end
end

matcherErrorMessage = function(p: string, p2: string, value: string?)
	if typeof(value) == "string" then
		return string.format("%s\n\n%s: %s%s", p, bold("Matcher error"), p2, "\n\n" .. value)
	end

	return string.format("%s\n\n%s: %s%s", p, bold("Matcher error"), p2, "")
end

matcherHint = function(value: string, value2: string?, value3: string?, options)
	value2 = value2 or "received"
	value3 = value3 or "expected"
	local v3 = options or {}
	local comment, expectedColor, isDirectExpectCall, isNot, promise, receivedColor, secondArgument, secondArgumentColor

	if v3 then
		comment = v3.comment or ""
		expectedColor = v3.expectedColor or green
		isDirectExpectCall = v3.isDirectExpectCall or false
		isNot = v3.isNot or false
		promise = v3.promise or ""
		receivedColor = v3.receivedColor or red
		secondArgument = v3.secondArgument or ""
		secondArgumentColor = v3.secondArgumentColor or green
	end

	local v4 = ""
	local v5 = "expect"

	if not isDirectExpectCall and value2 ~= "" then
		v4 ..= dim(v5 .. "(") .. receivedColor(value2)
		v5 = ")"
	end

	if promise ~= "" then
		v4 ..= dim(v5 .. ".") .. promise
		v5 = ""
	end

	if isNot then
		v4 ..= dim(v5 .. ".") .. "never"
		v5 = ""
	end

	local v6

	if string.find(value, "%.") then
		v6 = v5 .. value
	else
		v4 ..= dim(v5 .. ".") .. value
		v6 = ""
	end

	local v7

	if value3 == "" then
		v7 = v6 .. "()"
	else
		v4 ..= dim(v6 .. "(") .. expectedColor(value3)

		if secondArgument ~= "" then
			v4 ..= dim(", ") .. secondArgumentColor(secondArgument)
		end

		v7 = ")"
	end

	if comment ~= "" then
		v7 ..= " -- " .. comment
	end

	if v7 ~= "" then
		return v4 .. dim(v7)
	end

	return v4
end

local JestMatcherUtils = {}
JestMatcherUtils.EXPECTED_COLOR = green
JestMatcherUtils.RECEIVED_COLOR = red
JestMatcherUtils.INVERTED_COLOR = inverse
JestMatcherUtils.BOLD_WEIGHT = bold
JestMatcherUtils.DIM_COLOR = dim
JestMatcherUtils.SUGGEST_TO_CONTAIN_EQUAL = "Looks like you wanted to test for object/array equality with the stricter `toContain` matcher. You probably need to use `toContainEqual` instead."
JestMatcherUtils.stringify = stringify

function JestMatcherUtils.highlightTrailingWhitespace(value: string)
	return value:gsub("%s+$", function(p)
		return inverse(p)
	end)
end

JestMatcherUtils.printReceived = printReceived
JestMatcherUtils.printExpected = printExpected
JestMatcherUtils.printWithType = printWithType
JestMatcherUtils.ensureNoExpected = ensureNoExpected
JestMatcherUtils.ensureActualIsNumber = ensureActualIsNumber
JestMatcherUtils.ensureExpectedIsNumber = ensureExpectedIsNumber

function JestMatcherUtils.ensureNumbers(p, p2, p3: string, p4)
	ensureActualIsNumber(p, p3, p4)
	ensureExpectedIsNumber(p2, p3, p4)
end

JestMatcherUtils.ensureExpectedIsNonNegativeInteger = ensureExpectedIsNonNegativeInteger
JestMatcherUtils.printDiffOrStringify = printDiffOrStringify

function JestMatcherUtils.diff(p, p2, p3)
	return shouldPrintDiff(p, p2) and diff(p, p2, p3) or nil
end

JestMatcherUtils.pluralize = pluralize
JestMatcherUtils.getLabelPrinter = getLabelPrinter
JestMatcherUtils.matcherErrorMessage = matcherErrorMessage
JestMatcherUtils.matcherHint = matcherHint
return JestMatcherUtils