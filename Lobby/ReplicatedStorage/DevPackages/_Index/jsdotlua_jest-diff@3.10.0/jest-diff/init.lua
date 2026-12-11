local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object
local str = luaupolyfill.String
local symbol = luaupolyfill.Symbol

local prettyformat = require(script.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format
require(script:WaitForChild("PrettyFormat"))

local chalk = require(script.Parent:WaitForChild("chalk"))

local jestgettype = require(script.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local CleanupSemantic = require(script:WaitForChild("CleanupSemantic"))
local DIFF_DELETE = CleanupSemantic.DIFF_DELETE
local DIFF_EQUAL = CleanupSemantic.DIFF_EQUAL
local DIFF_INSERT = CleanupSemantic.DIFF_INSERT
local Diff = CleanupSemantic.Diff

local NormalizeDiffOptions = require(script:WaitForChild("NormalizeDiffOptions"))
local normalizeDiffOptions = NormalizeDiffOptions.normalizeDiffOptions

local DiffLines = require(script:WaitForChild("DiffLines"))
local diffLinesRaw = DiffLines.diffLinesRaw
local DiffLines2 = require(script:WaitForChild("DiffLines"))
local diffLinesUnified = DiffLines2.diffLinesUnified
local DiffLines3 = require(script:WaitForChild("DiffLines"))
local diffLinesUnified2 = DiffLines3.diffLinesUnified2

local PrintDiffs = require(script:WaitForChild("PrintDiffs"))
local diffStringsRaw = PrintDiffs.diffStringsRaw
local PrintDiffs2 = require(script:WaitForChild("PrintDiffs"))
local diffStringsUnified = PrintDiffs2.diffStringsUnified

require(script:WaitForChild("types"))

local Constants = require(script:WaitForChild("Constants"))
local NO_DIFF_MESSAGE = Constants.NO_DIFF_MESSAGE
local Constants2 = require(script:WaitForChild("Constants"))
local SIMILAR_MESSAGE = Constants2.SIMILAR_MESSAGE

local comparePrimitive
local compareObjects
local getFormatOptions
local getObjectsDifference

local function getCommonMessage(NO_DIFF_MESSAGE2: string, p) -- 2 equivalent calls inferred from this helper
	return normalizeDiffOptions(p).commonColor(NO_DIFF_MESSAGE2)
end

local plugins = prettyformat.plugins
local plugins2 = { plugins.AsymmetricMatcher, plugins.RobloxInstance }

local v = { plugins = plugins2 }

local v2 = { callToJSON = false, maxDepth = 10, plugins = plugins2 }

local function diff(value, value2, p)
	if object.is(value, value2) then
		return getCommonMessage(NO_DIFF_MESSAGE, p)
	end

	local kind = getType(value)
	local v3, flag

	if kind == "table" and getType(value.asymmetricMatch) == "function" then
		if not (value["$$typeof"] == symbol.for_("jest.asymmetricMatcher") and typeof(value.getExpectedType) == "function") then
			return nil
		end

		v3 = value:getExpectedType()

		flag = v3 == "string"
	else
		v3 = kind
		flag = false
	end

	if v3 ~= getType(value2) then
		return string.format(
			"  Comparing two different types of values. Expected %s but received %s.",
			chalk.green(v3),
			chalk.red(getType(value2))
		)
	end

	if flag then
		return nil
	end

	if kind == "string" then
		return diffLinesUnified(string.split(value, "\n"), string.split(value2, "\n"), p)
	end

	if kind == "boolean" or kind == "number" then
		return comparePrimitive(value, value2, p)
	end

	return compareObjects(value, value2, p)
end

comparePrimitive = function(value, value2, p)
	local formatted = format(value, v)
	local formatted2 = format(value2, v)

	if formatted == formatted2 then
		return getCommonMessage(NO_DIFF_MESSAGE, p)
	end

	return diffLinesUnified(string.split(formatted, "\n"), string.split(formatted2, "\n"), p)
end

compareObjects = function(value, value2, p)
	local v3 = nil

	local success, _ = pcall(function()
		local v4 = getFormatOptions(v, p)
		v3 = getObjectsDifference(value, value2, v4, p)
	end)
	local commonMessage = getCommonMessage(NO_DIFF_MESSAGE, p) -- inferred equivalent call

	if v3 ~= nil and v3 ~= commonMessage then
		return v3
	end

	local v4 = getFormatOptions(v2, p)
	v3 = getObjectsDifference(value, value2, v4, p)

	if v3 ~= commonMessage and success then
		v3 = getCommonMessage(SIMILAR_MESSAGE, p) .. "\n\n" .. v3 -- inferred equivalent call
	end

	return v3
end

getFormatOptions = function(p, p2)
	local compareKeys = normalizeDiffOptions(p2).compareKeys
	return object.assign({}, p, { compareKeys = compareKeys })
end

getObjectsDifference = function(p, p2, p3, p4)
	local v3 = object.assign({}, p3, { indent = 0 })
	local formatted = format(p, v3)
	local formatted2 = format(p2, v3)

	if formatted == formatted2 then
		return getCommonMessage(NO_DIFF_MESSAGE, p4)
	end

	local formatted3 = format(p, p3)
	local formatted4 = format(p2, p3)
	return diffLinesUnified2(
		str.split(formatted3, "\n"),
		str.split(formatted4, "\n"),
		str.split(formatted, "\n"),
		str.split(formatted2, "\n"),
		p4
	)
end

return {
	diffLinesRaw = diffLinesRaw,
	diffLinesUnified = diffLinesUnified,
	diffLinesUnified2 = diffLinesUnified2,
	diffStringsRaw = diffStringsRaw,
	diffStringsUnified = diffStringsUnified,
	DIFF_DELETE = DIFF_DELETE,
	DIFF_EQUAL = DIFF_EQUAL,
	DIFF_INSERT = DIFF_INSERT,
	Diff = Diff,
	diff = diff
}