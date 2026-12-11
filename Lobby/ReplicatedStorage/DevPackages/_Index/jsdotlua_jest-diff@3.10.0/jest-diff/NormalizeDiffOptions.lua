local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local number = luaupolyfill.Number
local object = luaupolyfill.Object

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent:WaitForChild("types"))

local function noColor(p)
	return p
end

local v = {
	aAnnotation = "Expected",
	aColor = chalk.green,
	aIndicator = "-",
	bAnnotation = "Received",
	bColor = chalk.red,
	bIndicator = "+",
	changeColor = chalk.inverse,
	changeLineTrailingSpaceColor = noColor,
	commonColor = chalk.dim,
	commonIndicator = " ",
	commonLineTrailingSpaceColor = noColor,
	compareKeys = object.None,
	contextLines = 5,
	emptyFirstOrLastLinePlaceholder = "",
	expand = true,
	includeChangeCounts = false,
	omitAnnotationLines = false,
	patchColor = chalk.yellow
}

local function getCompareKeys(compareKeys) -- 1 equivalent call inferred from this helper
	if compareKeys and typeof(compareKeys) == "function" then
		return compareKeys
	end

	return v.compareKeys
end

local function getContextLines(contextLines: number?) -- 1 equivalent call inferred from this helper
	if typeof(contextLines) == "number" and number.isSafeInteger(contextLines) and contextLines >= 0 then
		return contextLines
	end

	return 5
end

return {
	noColor = noColor,
	normalizeDiffOptions = function(options)
		local v2 = options or {}
		return (object.assign({}, v, v2, {
			compareKeys = getCompareKeys(v2.compareKeys), -- inferred equivalent call
			contextLines = getContextLines(v2.contextLines) -- inferred equivalent call
		}))
	end
}