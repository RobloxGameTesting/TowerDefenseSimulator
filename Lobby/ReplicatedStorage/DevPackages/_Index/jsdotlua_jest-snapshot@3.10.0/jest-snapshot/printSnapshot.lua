local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local instanceof = luaupolyfill.instanceof
local str = luaupolyfill.String

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local getObjectSubset = jestrobloxshared.expect.getObjectSubset

local jestdiff = require(script.Parent.Parent:WaitForChild("jest-diff"))
local DIFF_DELETE = jestdiff.DIFF_DELETE
local DIFF_EQUAL = jestdiff.DIFF_EQUAL
local DIFF_INSERT = jestdiff.DIFF_INSERT

local diffLinesUnified = jestdiff.diffLinesUnified
local diffLinesUnified2 = jestdiff.diffLinesUnified2
local diffStringsRaw = jestdiff.diffStringsRaw
local diffStringsUnified = jestdiff.diffStringsUnified

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local isPrimitive = jestgettype.isPrimitive

local jestmatcherutils = require(script.Parent.Parent:WaitForChild("jest-matcher-utils"))
local BOLD_WEIGHT = jestmatcherutils.BOLD_WEIGHT
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR
local INVERTED_COLOR = jestmatcherutils.INVERTED_COLOR

local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local getLabelPrinter = jestmatcherutils.getLabelPrinter
local matcherHint = jestmatcherutils.matcherHint

local prettyformat = require(script.Parent.Parent:WaitForChild("pretty-format"))
local format = prettyformat.format

local colors = require(script.Parent:WaitForChild("colors"))
local aBackground2 = colors.aBackground2
local aBackground3 = colors.aBackground3
local aForeground2 = colors.aForeground2
local aForeground3 = colors.aForeground3
local bBackground2 = colors.bBackground2
local bBackground3 = colors.bBackground3
local bForeground2 = colors.bForeground2
local bForeground3 = colors.bForeground3

local dedentLines = require(script.Parent:WaitForChild("dedentLines"))
require(script.Parent:WaitForChild("types"))

local utils = require(script.Parent:WaitForChild("utils"))
local deserializeString = utils.deserializeString
local minify = utils.minify
local serialize = utils.serialize

local function getSnapshotColorForChalkInstance(chalk2)
	local level = chalk2.level

	if level == 3 then
		return chalk2.rgb(aForeground3[1], aForeground3[2], aForeground3[3]) .. chalk2.bgRgb(
			aBackground3[1],
			aBackground3[2],
			aBackground3[3]
		)
	elseif level == 2 then
		return chalk2.ansi256(aForeground2) .. chalk2.bgAnsi256(aBackground2)
	end

	return chalk2.magenta .. chalk.bgYellowBright
end

local function getReceivedColorForChalkInstance(chalk2)
	local level = chalk2.level

	if level == 3 then
		return chalk2.rgb(bForeground3[1], bForeground3[2], bForeground3[3]) .. chalk2.bgRgb(
			bBackground3[1],
			bBackground3[2],
			bBackground3[3]
		)
	elseif level == 2 then
		return chalk2.ansi256(bForeground2) .. chalk2.bgAnsi256(bBackground2)
	end

	return chalk2.cyan .. chalk.bgWhiteBright
end

local snapshotColorForChalkInstance = getSnapshotColorForChalkInstance(chalk)
local receivedColorForChalkInstance = getReceivedColorForChalkInstance(chalk)

local function noColor(p: string)
	return p
end

local function joinDiffs(p, p2: number, some: boolean) -- 2 equivalent calls inferred from this helper
	return array.reduce(p, function(p3: string, list)
		if list[1] == DIFF_EQUAL then
			return p3 .. list[2]
		end

		if list[1] ~= p2 then
			return p3
		end

		if some then
			return p3 .. INVERTED_COLOR(list[2])
		end

		p3 ..= list[2]

		return p3
	end, "")
end

local function isLineDiffable(value): boolean
	local kind = getType(value)

	if isPrimitive(value) then
		return typeof(value) == "string"
	end

	if kind == "DateTime" or kind == "function" or kind == "regexp" then
		return false
	end

	return not instanceof(value, err) and (kind ~= "table" or typeof(value.asymmetricMatch) ~= "function")
end

local PrintSnapshot = {}
PrintSnapshot.getSnapshotColorForChalkInstance = getSnapshotColorForChalkInstance
PrintSnapshot.getReceivedColorForChalkInstance = getReceivedColorForChalkInstance
PrintSnapshot.aSnapshotColor = snapshotColorForChalkInstance
PrintSnapshot.bReceivedColor = receivedColorForChalkInstance
PrintSnapshot.noColor = noColor
PrintSnapshot.HINT_ARG = "hint"
PrintSnapshot.SNAPSHOT_ARG = "snapshot"
PrintSnapshot.PROPERTIES_ARG = "properties"

function PrintSnapshot.matcherHintFromConfig(data, flag: boolean)
	local context = data.context
	local hint = data.hint
	local inlineSnapshot = data.inlineSnapshot
	local matcherName = data.matcherName
	local properties = data.properties

	local v = { isNot = context.isNot, promise = context.promise }

	if flag then
		v.receivedColor = receivedColorForChalkInstance
	end

	local v2 = ""

	if typeof(properties) == "table" then
		v2 = "properties"

		if flag then
			v.expectedColor = noColor
		end

		if typeof(hint) == "string" and #hint ~= 0 then
			v.secondArgument = "hint"
			v.secondArgumentColor = BOLD_WEIGHT
		elseif typeof(inlineSnapshot) == "string" then
			v.secondArgument = "snapshot"

			if flag then
				v.secondArgumentColor = snapshotColorForChalkInstance
			else
				v.secondArgumentColor = noColor
			end
		end
	elseif typeof(hint) == "string" and #hint ~= 0 then
		v.expectedColor = BOLD_WEIGHT
		v2 = "hint"
	elseif typeof(inlineSnapshot) == "string" then
		v2 = "snapshot"

		if flag then
			v.expectedColor = snapshotColorForChalkInstance
		end
	end

	return matcherHint(matcherName, nil, v2, v)
end

function PrintSnapshot.printExpected(p)
	return EXPECTED_COLOR(minify(p))
end

function PrintSnapshot.printReceived(p)
	return RECEIVED_COLOR(minify(p))
end

function PrintSnapshot.printPropertiesAndReceived(p, p2, expand: boolean)
	if isLineDiffable(p) and isLineDiffable(p2) then
		return diffLinesUnified(serialize(p):split("\n"), serialize(getObjectSubset(p2, p)):split("\n"), {
			aAnnotation = "Expected properties",
			aColor = EXPECTED_COLOR,
			bAnnotation = "Received value",
			bColor = RECEIVED_COLOR,
			changeLineTrailingSpaceColor = chalk.bgYellow,
			commonLineTrailingSpaceColor = chalk.bgYellow,
			emptyFirstOrLastLinePlaceholder = utf8.char(8629),
			expand = expand,
			includeChangeCounts = true
		})
	end

	local labelPrinter = getLabelPrinter("Expected properties", "Received value")
	return labelPrinter("Expected properties") .. EXPECTED_COLOR(minify(p)) .. "\n" .. labelPrinter("Received value") .. RECEIVED_COLOR(minify(p2))
end

function PrintSnapshot.printSnapshotAndReceived(value: string, value2: string, value3, expand: boolean)
	local aColor = snapshotColorForChalkInstance
	local bColor = receivedColorForChalkInstance
	local v = {
		aAnnotation = "Snapshot",
		aColor = aColor,
		bAnnotation = "Received",
		bColor = bColor,
		changeLineTrailingSpaceColor = noColor,
		commonLineTrailingSpaceColor = chalk.bgYellow,
		emptyFirstOrLastLinePlaceholder = utf8.char(8629),
		expand = expand,
		includeChangeCounts = true
	}

	if typeof(value3) == "string" then
		if #value >= 2 and str.startsWith(value, "\"") and str.endsWith(value, "\"") and value2 == format(value3) then
			if value:find("\n") or value2:find("\n") then
				value = deserializeString(value)
				value2 = value3
			else
				if #value - 2 <= 20000 and #value2 - 2 <= 20000 then
					local v2 = diffStringsRaw(string.sub(value, 2, -2), string.sub(value2, 2, -2), true)
					local some = array.some(v2, function(list): boolean
						return list[1] == DIFF_EQUAL
					end)

					value = "\"" .. joinDiffs(v2, DIFF_DELETE, some) .. "\"" -- inferred equivalent call
					value2 = "\"" .. joinDiffs(v2, DIFF_INSERT, some) .. "\"" -- inferred equivalent call
				end

				local labelPrinter = getLabelPrinter("Snapshot", "Received")
				return labelPrinter("Snapshot") .. aColor(value) .. "\n" .. labelPrinter("Received") .. bColor(value2)
			end
		end

		if #value <= 20000 and #value2 <= 20000 then
			return diffStringsUnified(value, value2, v)
		end

		return diffLinesUnified(value:split("\n"), value2:split("\n"), v)
	else
		if not isLineDiffable(value3) then
			local labelPrinter = getLabelPrinter("Snapshot", "Received")
			return labelPrinter("Snapshot") .. aColor(value) .. "\n" .. labelPrinter("Received") .. bColor(value2)
		end

		local parts = value:split("\n")
		local parts2 = value2:split("\n")

		local serialized = serialize(value3, 0)

		if serialized == value2 then
			return diffLinesUnified(parts, parts2, v)
		end

		local v2 = dedentLines(parts)

		if v2 == nil then
			return diffLinesUnified(parts, parts2, v)
		end

		return diffLinesUnified2(parts, parts2, v2, serialized:split("\n"), v)
	end
end

return PrintSnapshot